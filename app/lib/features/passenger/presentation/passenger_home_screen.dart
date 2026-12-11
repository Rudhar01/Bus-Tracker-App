import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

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

  static const _badgePalette = [
    AppColors.badgeGold,
    AppColors.badgeSky,
    AppColors.badgeMint,
    AppColors.badgeLavender,
  ];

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
        padding: const EdgeInsets.all(18),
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
                15.0,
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
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 108),
            children: [
              if (isOffline) ...[
                const OfflineBanner(),
                const SizedBox(height: 12),
              ],
              Text(
                'Where is my bus?',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(999),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: TextField(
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
              ),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _FilterPillChip(
                      label: 'All',
                      selected: _statusFilter == null,
                      onTap: () => setState(() => _statusFilter = null),
                    ),
                    const SizedBox(width: 8),
                    for (final s in BusLiveStatus.values) ...[
                      _FilterPillChip(
                        label: _statusLabel(s),
                        selected: _statusFilter == s,
                        onTap: () => setState(
                          () => _statusFilter = _statusFilter == s ? null : s,
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 14),
              if (filtered.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: Text('No buses match your search.')),
                  ),
                )
              else
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: filtered.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: isWide ? 2 : 1,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    mainAxisExtent: 112,
                  ),
                  itemBuilder: (context, idx) {
                    final b = filtered[idx];
                    final route = routeMap[b.currentRouteId];
                    final live = liveMap[b.id];
                    final st = deriveBusLiveStatus(live, b.status);
                    final isSelected = selectedBus?.id == b.id;
                    final nextS = stopMap[live?.nextStopId]?.name;
                    final endStopId = route != null && route.stopIds.isNotEmpty
                        ? route.stopIds.last
                        : null;
                    final endS = stopMap[endStopId]?.name;
                    final badgeColor =
                        _badgePalette[idx % _badgePalette.length];

                    return InkWell(
                      borderRadius: BorderRadius.circular(22),
                      onTap: () => setState(() => _selectedBusId = b.id),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(22),
                          color: Theme.of(context).colorScheme.surface,
                          border: Border.all(
                            color: isSelected
                                ? AppColors.primaryLight
                                : Colors.transparent,
                            width: 2.0,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.04),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: badgeColor,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    route?.code ?? b.busCode,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w900,
                                      fontSize: 14,
                                      color: AppColors.primaryLight,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Bus ${b.busCode}',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 15.5,
                                        ),
                                      ),
                                      Text(
                                        route?.name ?? 'Unassigned',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                                BusStatusChip(status: st),
                              ],
                            ),
                            const Spacer(),
                            Text(
                              st == BusLiveStatus.notStarted
                                  ? 'Not in service'
                                  : 'Next: ${nextS ?? 'En route'} → ${endS ?? ''}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              const SizedBox(height: 16),
              // Map Card — map implementation untouched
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
                            tooltip: 'Full-screen interactive map',
                            onPressed: () =>
                                _openFullScreenMap(context, selectedBus?.id),
                            icon: const Icon(Icons.open_in_full_rounded),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      height: 320,
                      child: TransitMapFactory.build(
                        provider: config.mapProvider,
                        center: mapCenter,
                        zoom: 14.2,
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

  void _openFullScreenMap(BuildContext context, String? initialBusId) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => _FullScreenLiveMapPage(initialBusId: initialBusId),
      ),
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

class _FilterPillChip extends StatelessWidget {
  const _FilterPillChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? (isDark ? AppColors.busAmberDark : AppColors.primaryLight)
              : Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: selected
                ? (isDark ? AppColors.primaryLight : Colors.white)
                : Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

class _FullScreenLiveMapPage extends ConsumerStatefulWidget {
  const _FullScreenLiveMapPage({this.initialBusId});

  final String? initialBusId;

  @override
  ConsumerState<_FullScreenLiveMapPage> createState() =>
      _FullScreenLiveMapPageState();
}

class _FullScreenLiveMapPageState
    extends ConsumerState<_FullScreenLiveMapPage> {
  String? _selectedBusId;

  @override
  void initState() {
    super.initState();
    _selectedBusId = widget.initialBusId;
  }

  @override
  Widget build(BuildContext context) {
    final config = ref.watch(appConfigProvider);
    final buses = ref.watch(busesStreamProvider).value ?? const <BusItem>[];
    final routes = ref.watch(routesStreamProvider).value ?? const <RouteItem>[];
    final stops = ref.watch(stopsStreamProvider).value ?? const <StopItem>[];
    final liveMap = ref.watch(liveBusLocationsProvider).value ?? const {};

    final routeMap = {for (final r in routes) r.id: r};
    final stopMap = {for (final s in stops) s.id: s};
    final selectedBus =
        buses.where((b) => b.id == _selectedBusId).firstOrNull ??
        buses.firstOrNull;
    final selectedLive = selectedBus != null ? liveMap[selectedBus.id] : null;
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

    final center = selectedLive != null
        ? GeoPoint(selectedLive.lat, selectedLive.lng)
        : const GeoPoint(30.7333, 76.7794);
    final polyPoints =
        (selectedRoute != null && selectedRoute.polyline.isNotEmpty)
        ? decodePolyline(selectedRoute.polyline)
        : orderedStops.map((s) => GeoPoint(s.lat, s.lng)).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          selectedRoute != null
              ? 'Route ${selectedRoute.code} · ${selectedRoute.name}'
              : 'Live Fleet Map',
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 12),
            child: LivePulsePill(label: 'Live'),
          ),
        ],
      ),
      body: TransitMapFactory.build(
        provider: config.mapProvider,
        center: center,
        zoom: 15.2,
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
                position: GeoPoint(s.lat, s.lng),
                isNextStop: s.id == selectedLive?.nextStopId,
              ),
            )
            .toList(),
        buses: busMarkers,
      ),
    );
  }
}
