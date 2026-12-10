import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bustrack/core/map/transit_map_factory.dart';
import 'package:bustrack/core/map/transit_map_view.dart';
import 'package:bustrack/core/network/api_client.dart';
import 'package:bustrack/core/theme/app_theme.dart';
import 'package:bustrack/core/utils/polyline_codec.dart';
import 'package:bustrack/core/widgets/status_views.dart';
import 'package:bustrack/features/admin/presentation/admin_providers.dart';
import 'package:bustrack/features/passenger/presentation/bus_detail_sheet.dart';
import 'package:bustrack/features/passenger/presentation/passenger_providers.dart';
import 'package:bustrack/features/shared/domain/transit_models.dart';
import 'package:latlong2/latlong.dart';

/// Passenger Home screen directly inspired by the Transit Live reference UI:
/// 1) "Where is my bus?" quick search + bus cards grid
/// 2) "Live position" interactive map with Follow bus + Expand
/// 3) Live telemetry & dynamic "Route stops" timeline
class PassengerHomeView extends ConsumerStatefulWidget {
  const PassengerHomeView({super.key});

  @override
  ConsumerState<PassengerHomeView> createState() => _PassengerHomeViewState();
}

class _PassengerHomeViewState extends ConsumerState<PassengerHomeView> {
  final _searchCtrl = TextEditingController();
  final _mapController = MapController();
  String _searchQuery = '';
  BusLiveStatus? _statusFilter;
  String? _selectedBusId;
  bool _followBus = false;
  bool _mapExpanded = false;

  @override
  void dispose() {
    _searchCtrl.dispose();
    _mapController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final config = ref.watch(appConfigProvider);
    final busesAsync = ref.watch(busesStreamProvider);
    final routes = ref.watch(routesStreamProvider).value ?? const <RouteItem>[];
    final stops = ref.watch(stopsStreamProvider).value ?? const <StopItem>[];
    final drivers =
        ref.watch(driversStreamProvider).value ?? const <DriverItem>[];
    final liveMap = ref.watch(liveBusLocationsProvider).value ?? const {};
    final isOffline = ref.watch(isOfflineProvider).value ?? false;

    final routeMap = {for (final r in routes) r.id: r};
    final stopMap = {for (final s in stops) s.id: s};
    final driverMap = {for (final d in drivers) d.userId: d};

    return busesAsync.when(
      loading: () => ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          AppSkeletonBox(height: 180),
          SizedBox(height: 16),
          AppSkeletonBox(height: 300),
        ],
      ),
      error: (e, _) => AppErrorState(message: extractApiError(e)),
      data: (buses) {
        final filtered = buses.where((b) {
          final route = routeMap[b.currentRouteId];
          final st = deriveBusLiveStatus(liveMap[b.id], b.status);
          if (_statusFilter != null && st != _statusFilter) return false;
          if (_searchQuery.isNotEmpty) {
            final q = _searchQuery.toLowerCase();
            final matchBus =
                b.busCode.toLowerCase().contains(q) ||
                b.plateNumber.toLowerCase().contains(q);
            final matchRoute =
                route != null &&
                (route.code.toLowerCase().contains(q) ||
                    route.name.toLowerCase().contains(q));
            if (!matchBus && !matchRoute) return false;
          }
          return true;
        }).toList();

        final selectedBus =
            buses.where((b) => b.id == _selectedBusId).firstOrNull ??
            filtered.firstOrNull;
        final selectedLive = selectedBus != null
            ? liveMap[selectedBus.id]
            : null;
        final selectedRoute = selectedBus != null
            ? routeMap[selectedBus.currentRouteId ?? selectedLive?.routeId]
            : null;
        final orderedStops = (selectedRoute?.stopIds ?? const <String>[])
            .map((id) => stopMap[id])
            .whereType<StopItem>()
            .toList();

        final busMarkers = buses
            .map((b) {
              final live = liveMap[b.id];
              if (live == null) return null;
              final st = deriveBusLiveStatus(live, b.status);
              return MapBusMarker(
                busId: b.id,
                label: 'Bus ${b.busCode}',
                position: GeoPoint(live.lat, live.lng),
                headingDegrees: live.heading,
                isSelected: selectedBus?.id == b.id,
                isDelayed: st == BusLiveStatus.delayed,
                isOffline: st == BusLiveStatus.offline,
                onTap: () => setState(() => _selectedBusId = b.id),
              );
            })
            .whereType<MapBusMarker>()
            .toList();

        final mapCenter = selectedLive != null
            ? GeoPoint(selectedLive.lat, selectedLive.lng)
            : (orderedStops.isNotEmpty
                  ? GeoPoint(orderedStops.first.lat, orderedStops.first.lng)
                  : const GeoPoint(30.7333, 76.7794));

        if (_followBus && selectedLive != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            try {
              _mapController.move(
                LatLng(selectedLive.lat, selectedLive.lng),
                14.5,
              );
            } catch (_) {}
          });
        }

        final polyPoints =
            (selectedRoute != null && selectedRoute.polyline.isNotEmpty)
            ? decodePolyline(selectedRoute.polyline)
            : orderedStops.map((s) => GeoPoint(s.lat, s.lng)).toList();

        final nextStopName =
            orderedStops
                .where((s) => s.id == selectedLive?.nextStopId)
                .map((s) => s.name)
                .firstOrNull ??
            orderedStops.firstOrNull?.name;

        final isWide = MediaQuery.sizeOf(context).width >= 760;

        return RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(busesStreamProvider);
            ref.invalidate(liveBusLocationsProvider);
          },
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (isOffline) const OfflineBanner(),
              // 1) "Where is my bus?" Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Where is my bus?',
                        style: Theme.of(context).textTheme.titleLarge
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Type the number painted on the front of the bus, or the route number.',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _searchCtrl,
                        decoration: InputDecoration(
                          hintText: 'Bus number or route, e.g. 1207',
                          prefixIcon: const Icon(Icons.search_rounded),
                          suffixIcon: _searchQuery.isNotEmpty
                              ? IconButton(
                                  onPressed: () {
                                    _searchCtrl.clear();
                                    setState(() => _searchQuery = '');
                                  },
                                  icon: const Icon(Icons.close_rounded),
                                )
                              : null,
                        ),
                        onChanged: (val) => setState(() => _searchQuery = val),
                        onSubmitted: (val) => ref
                            .read(passengerRepositoryProvider)
                            .saveRecentSearch(val),
                      ),
                      const SizedBox(height: 12),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            ChoiceChip(
                              label: const Text('All'),
                              selected: _statusFilter == null,
                              onSelected: (_) =>
                                  setState(() => _statusFilter = null),
                            ),
                            const SizedBox(width: 8),
                            for (final s in BusLiveStatus.values) ...[
                              ChoiceChip(
                                label: Text(_statusLabel(s)),
                                selected: _statusFilter == s,
                                onSelected: (_) => setState(
                                  () => _statusFilter = _statusFilter == s
                                      ? null
                                      : s,
                                ),
                              ),
                              const SizedBox(width: 8),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      if (filtered.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 16),
                          child: Center(
                            child: Text('No buses match your search.'),
                          ),
                        )
                      else
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: filtered.length,
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: isWide ? 2 : 1,
                                mainAxisSpacing: 10,
                                crossAxisSpacing: 10,
                                mainAxisExtent: 112,
                              ),
                          itemBuilder: (context, idx) {
                            final b = filtered[idx];
                            final route = routeMap[b.currentRouteId];
                            final live = liveMap[b.id];
                            final st = deriveBusLiveStatus(live, b.status);
                            final isSelected = selectedBus?.id == b.id;
                            final nextS = stopMap[live?.nextStopId]?.name;
                            final endStopId =
                                route != null && route.stopIds.isNotEmpty
                                ? route.stopIds.last
                                : null;
                            final endS = stopMap[endStopId]?.name;

                            return InkWell(
                              borderRadius: BorderRadius.circular(14),
                              onTap: () =>
                                  setState(() => _selectedBusId = b.id),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(14),
                                  color: isSelected
                                      ? Theme.of(context)
                                            .colorScheme
                                            .primaryContainer
                                            .withValues(alpha: 0.35)
                                      : Theme.of(context)
                                            .colorScheme
                                            .surfaceContainerLowest,
                                  border: Border.all(
                                    color: isSelected
                                        ? Theme.of(context).colorScheme.primary
                                        : Theme.of(context)
                                              .colorScheme
                                              .outlineVariant,
                                    width: isSelected ? 1.6 : 1.0,
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'Bus ${b.busCode}',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w800,
                                            fontSize: 16,
                                          ),
                                        ),
                                        if (route != null)
                                          Text(
                                            'Route ${route.code}',
                                            style: Theme.of(context)
                                                .textTheme
                                                .labelMedium
                                                ?.copyWith(
                                                  fontWeight: FontWeight.w700,
                                                  color: Theme.of(context)
                                                      .colorScheme
                                                      .primary,
                                                ),
                                          ),
                                      ],
                                    ),
                                    Text(
                                      route?.name ?? 'Unassigned',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall,
                                    ),
                                    const Spacer(),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            st == BusLiveStatus.notStarted
                                                ? 'Not in service'
                                                : 'Next: ${nextS ?? 'En route'} → ${endS ?? ''}',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                        BusStatusChip(status: st),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // 2) "Live position" Map Card
              Card(
                clipBehavior: Clip.antiAlias,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(18, 16, 14, 12),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Live position',
                                  style: Theme.of(context).textTheme.titleMedium
                                      ?.copyWith(fontWeight: FontWeight.w800),
                                ),
                                Text(
                                  nextStopName != null
                                      ? 'Approaching $nextStopName'
                                      : 'Live fleet telemetry',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          FilterChip(
                            avatar: const Icon(
                              Icons.my_location_rounded,
                              size: 16,
                            ),
                            label: const Text('Follow bus'),
                            selected: _followBus,
                            onSelected: (v) => setState(() => _followBus = v),
                          ),
                          const SizedBox(width: 6),
                          IconButton.outlined(
                            tooltip: _mapExpanded
                                ? 'Collapse map'
                                : 'Expand map',
                            onPressed: () =>
                                setState(() => _mapExpanded = !_mapExpanded),
                            icon: Icon(
                              _mapExpanded
                                  ? Icons.fullscreen_exit_rounded
                                  : Icons.fullscreen_rounded,
                            ),
                          ),
                        ],
                      ),
                    ),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 240),
                      height: _mapExpanded ? 460 : 280,
                      child: TransitMapFactory.build(
                        provider: config.mapProvider,
                        center: mapCenter,
                        zoom: 13.8,
                        osmController: _mapController,
                        polylines: [
                          if (polyPoints.length >= 2)
                            MapRoutePolyline(
                              routeId: selectedRoute?.id ?? 'active',
                              points: polyPoints,
                              color: AppColors.primaryLight,
                            ),
                        ],
                        stops: orderedStops
                            .map(
                              (s) => MapStopMarker(
                                stopId: s.id,
                                name: s.name,
                                subtitle: selectedLive != null
                                    ? formatDistance(
                                        haversineMeters(
                                          selectedLive.lat,
                                          selectedLive.lng,
                                          s.lat,
                                          s.lng,
                                        ),
                                      )
                                    : null,
                                position: GeoPoint(s.lat, s.lng),
                                isNextStop: s.id == selectedLive?.nextStopId,
                              ),
                            )
                            .toList(),
                        buses: busMarkers,
                      ),
                    ),
                  ],
                ),
              ),
              // 3) Selected Bus Telemetry & Route Stops Timeline
              if (selectedBus != null) ...[
                const SizedBox(height: 16),
                BusDetailPanel(
                  bus: selectedBus,
                  route: selectedRoute,
                  orderedStops: orderedStops,
                  live: selectedLive,
                  driver: driverMap[selectedBus.assignedDriverId],
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  String _statusLabel(BusLiveStatus s) {
    return switch (s) {
      BusLiveStatus.running => 'Running',
      BusLiveStatus.delayed => 'Delayed',
      BusLiveStatus.notStarted => 'Not Started',
      BusLiveStatus.offline => 'Offline',
    };
  }
}
