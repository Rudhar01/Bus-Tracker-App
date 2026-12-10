import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bustrack/core/map/transit_map_factory.dart';
import 'package:bustrack/core/map/transit_map_view.dart';
import 'package:bustrack/core/network/api_client.dart';
import 'package:bustrack/core/utils/polyline_codec.dart';
import 'package:bustrack/core/widgets/status_views.dart';
import 'package:bustrack/features/admin/presentation/admin_providers.dart';
import 'package:bustrack/features/shared/domain/transit_models.dart';

class AdminRoutesAndStopsView extends ConsumerStatefulWidget {
  const AdminRoutesAndStopsView({super.key});

  @override
  ConsumerState<AdminRoutesAndStopsView> createState() =>
      _AdminRoutesAndStopsViewState();
}

class _AdminRoutesAndStopsViewState
    extends ConsumerState<AdminRoutesAndStopsView>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Material(
          color: Theme.of(context).colorScheme.surface,
          child: TabBar(
            controller: _tabs,
            tabs: const [
              Tab(icon: Icon(Icons.route_rounded), text: 'Route Builder'),
              Tab(icon: Icon(Icons.location_on_rounded), text: 'Stops Map'),
            ],
          ),
        ),
        Expanded(
          child: TabBarView(
            controller: _tabs,
            children: const [_RouteBuilderTab(), _StopsMapTab()],
          ),
        ),
      ],
    );
  }
}

class _StopsMapTab extends ConsumerWidget {
  const _StopsMapTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ref.watch(appConfigProvider);
    final stopsAsync = ref.watch(stopsStreamProvider);

    return stopsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => AppErrorState(message: extractApiError(e)),
      data: (stops) {
        final center = stops.isNotEmpty
            ? GeoPoint(stops.first.lat, stops.first.lng)
            : const GeoPoint(30.7333, 76.7794);

        return Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              color: Theme.of(context).colorScheme.primaryContainer
                  .withValues(alpha: 0.35),
              child: const Text(
                'Tap anywhere on the map to place a new bus stop and configure its geofence radius.',
                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
              ),
            ),
            SizedBox(
              height: 290,
              child: TransitMapFactory.build(
                provider: config.mapProvider,
                center: center,
                zoom: 13.0,
                stops: stops
                    .map(
                      (s) => MapStopMarker(
                        stopId: s.id,
                        name: s.name,
                        subtitle: '${s.radiusMeters.round()}m',
                        position: GeoPoint(s.lat, s.lng),
                        onTap: () => _openStopDialog(
                          context,
                          ref,
                          point: GeoPoint(s.lat, s.lng),
                          existing: s,
                        ),
                      ),
                    )
                    .toList(),
                onMapTap: (point) =>
                    _openStopDialog(context, ref, point: point),
              ),
            ),
            Expanded(
              child: stops.isEmpty
                  ? const AppEmptyState(
                      icon: Icons.pin_drop_outlined,
                      title: 'No stops yet',
                      subtitle: 'Tap the map above to drop your first stop.',
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: stops.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, idx) {
                        final stop = stops[idx];
                        return Card(
                          child: ListTile(
                            leading: const Icon(Icons.place_rounded),
                            title: Text(
                              stop.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            subtitle: Text(
                              '${stop.lat.toStringAsFixed(5)}, ${stop.lng.toStringAsFixed(5)} · '
                              'Geofence ${stop.radiusMeters.round()} m',
                            ),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete_outline_rounded),
                              onPressed: () async {
                                await ref
                                    .read(transitRepositoryProvider)
                                    .deleteStop(stop.id);
                              },
                            ),
                            onTap: () => _openStopDialog(
                              context,
                              ref,
                              point: GeoPoint(stop.lat, stop.lng),
                              existing: stop,
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _openStopDialog(
    BuildContext context,
    WidgetRef ref, {
    required GeoPoint point,
    StopItem? existing,
  }) async {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    double radius = existing?.radiusMeters ?? 50.0;
    bool saving = false;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text(existing == null ? 'New Stop' : 'Edit Stop'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Stop Name'),
              ),
              const SizedBox(height: 12),
              Text(
                'Coordinates: ${point.lat.toStringAsFixed(5)}, ${point.lng.toStringAsFixed(5)}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  const Text('Geofence:'),
                  Expanded(
                    child: Slider(
                      value: radius,
                      min: 20,
                      max: 200,
                      divisions: 18,
                      label: '${radius.round()} m',
                      onChanged: (v) => setLocal(() => radius = v),
                    ),
                  ),
                  Text('${radius.round()} m'),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: saving ? null : () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: saving
                  ? null
                  : () async {
                      setLocal(() => saving = true);
                      try {
                        final repo = ref.read(transitRepositoryProvider);
                        final payload = {
                          'name': nameCtrl.text.trim(),
                          'lat': point.lat,
                          'lng': point.lng,
                          'radius_meters': radius,
                        };
                        if (existing == null) {
                          await repo.createStop(payload);
                        } else {
                          await repo.updateStop(existing.id, payload);
                        }
                        if (ctx.mounted) Navigator.pop(ctx);
                      } catch (e) {
                        setLocal(() => saving = false);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(extractApiError(e))),
                          );
                        }
                      }
                    },
              child: Text(saving ? 'Saving...' : 'Save'),
            ),
          ],
        ),
      ),
    );
  }
}

class _RouteBuilderTab extends ConsumerStatefulWidget {
  const _RouteBuilderTab();

  @override
  ConsumerState<_RouteBuilderTab> createState() => _RouteBuilderTabState();
}

class _RouteBuilderTabState extends ConsumerState<_RouteBuilderTab> {
  String? _selectedRouteId;
  bool _buildingPolyline = false;

  @override
  Widget build(BuildContext context) {
    final config = ref.watch(appConfigProvider);
    final routesAsync = ref.watch(routesStreamProvider);
    final stops = ref.watch(stopsStreamProvider).value ?? const <StopItem>[];
    final stopMap = {for (final s in stops) s.id: s};

    return routesAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => AppErrorState(message: extractApiError(e)),
      data: (routes) {
        final selected =
            routes.where((r) => r.id == _selectedRouteId).firstOrNull ??
            routes.firstOrNull;
        final orderedStops = (selected?.stopIds ?? const <String>[])
            .map((id) => stopMap[id])
            .whereType<StopItem>()
            .toList();

        final polyPoints = selected != null && selected.polyline.isNotEmpty
            ? decodePolyline(selected.polyline)
            : orderedStops.map((s) => GeoPoint(s.lat, s.lng)).toList();

        final center = polyPoints.isNotEmpty
            ? polyPoints.first
            : const GeoPoint(30.7333, 76.7794);

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: selected?.id,
                      decoration: const InputDecoration(
                        labelText: 'Select Route',
                      ),
                      items: routes
                          .map(
                            (r) => DropdownMenuItem(
                              value: r.id,
                              child: Text('Route ${r.code} · ${r.name}'),
                            ),
                          )
                          .toList(),
                      onChanged: (id) => setState(() => _selectedRouteId = id),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton.tonalIcon(
                    onPressed: () => _openCreateRouteDialog(context),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('New'),
                  ),
                ],
              ),
            ),
            if (selected != null) ...[
              SizedBox(
                height: 210,
                child: TransitMapFactory.build(
                  provider: config.mapProvider,
                  center: center,
                  zoom: 12.8,
                  polylines: [
                    if (polyPoints.length >= 2)
                      MapRoutePolyline(
                        routeId: selected.id,
                        points: polyPoints,
                        color: _hexColor(selected.color),
                      ),
                  ],
                  stops: orderedStops
                      .asMap()
                      .entries
                      .map(
                        (entry) => MapStopMarker(
                          stopId: entry.value.id,
                          name: '${entry.key + 1}. ${entry.value.name}',
                          position: GeoPoint(entry.value.lat, entry.value.lng),
                        ),
                      )
                      .toList(),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () =>
                            _pickStopToAdd(context, selected, stops),
                        icon: const Icon(Icons.add_location_alt_outlined),
                        label: const Text('Add Stop'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: _buildingPolyline
                            ? null
                            : () => _buildOsrmPolyline(selected.id),
                        icon: const Icon(Icons.alt_route_rounded),
                        label: Text(
                          _buildingPolyline
                              ? 'Building...'
                              : 'Build OSRM Polyline',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Ordered Stops (${orderedStops.length}) · Drag to reorder',
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                    Text(
                      formatDistance(selected.distanceMeters),
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ReorderableListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: orderedStops.length,
                  onReorderItem: (oldIndex, newIndex) async {
                    final updated = List<String>.from(selected.stopIds);
                    final item = updated.removeAt(oldIndex);
                    updated.insert(newIndex, item);
                    await ref.read(transitRepositoryProvider).updateRoute(
                      selected.id,
                      {'stop_ids': updated},
                    );
                  },
                  itemBuilder: (context, idx) {
                    final s = orderedStops[idx];
                    return Card(
                      key: ValueKey('${selected.id}_${s.id}_$idx'),
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: CircleAvatar(
                          radius: 14,
                          child: Text('${idx + 1}'),
                        ),
                        title: Text(s.name),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.remove_circle_outline),
                              onPressed: () async {
                                final updated = List<String>.from(
                                  selected.stopIds,
                                )..removeAt(idx);
                                await ref
                                    .read(transitRepositoryProvider)
                                    .updateRoute(selected.id, {
                                      'stop_ids': updated,
                                    });
                              },
                            ),
                            const Icon(Icons.drag_handle_rounded),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  Future<void> _buildOsrmPolyline(String routeId) async {
    setState(() => _buildingPolyline = true);
    try {
      final result = await ref
          .read(transitRepositoryProvider)
          .buildRoutePolyline(routeId);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Polyline updated via ${result['source']} (${((result['distance_meters'] as num) / 1000).toStringAsFixed(2)} km)',
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(extractApiError(e))));
      }
    } finally {
      if (mounted) setState(() => _buildingPolyline = false);
    }
  }

  Future<void> _pickStopToAdd(
    BuildContext context,
    RouteItem route,
    List<StopItem> allStops,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Tap a stop to append to Route ${route.code}',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          ...allStops.map(
            (s) => ListTile(
              leading: const Icon(Icons.add_location_rounded),
              title: Text(s.name),
              onTap: () async {
                final updated = [...route.stopIds, s.id];
                await ref.read(transitRepositoryProvider).updateRoute(
                  route.id,
                  {'stop_ids': updated},
                );
                if (ctx.mounted) Navigator.pop(ctx);
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openCreateRouteDialog(BuildContext context) async {
    final nameCtrl = TextEditingController();
    final codeCtrl = TextEditingController();
    String color = '#1D4ED8';
    const colors = ['#1D4ED8', '#0D9488', '#F59E0B', '#7C3AED', '#DC2626'];

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('New Route'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: codeCtrl,
                decoration: const InputDecoration(
                  labelText: 'Route Number (e.g. 12)',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Route Name'),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: colors
                    .map(
                      (hex) => ChoiceChip(
                        label: Text(hex),
                        selected: color == hex,
                        selectedColor: _hexColor(hex).withValues(alpha: 0.25),
                        onSelected: (_) => setLocal(() => color = hex),
                      ),
                    )
                    .toList(),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                final created = await ref
                    .read(transitRepositoryProvider)
                    .createRoute({
                      'name': nameCtrl.text.trim(),
                      'code': codeCtrl.text.trim(),
                      'color': color,
                    });
                setState(() => _selectedRouteId = created.id);
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Create'),
            ),
          ],
        ),
      ),
    );
  }

  Color _hexColor(String hex) {
    final clean = hex.replaceFirst('#', '');
    return Color(int.parse('FF$clean', radix: 16));
  }
}
