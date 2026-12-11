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
        final runningCount = buses
            .where(
              (b) =>
                  deriveBusLiveStatus(liveMap[b.id], b.status) ==
                  BusLiveStatus.running,
            )
            .length;
        final delayedCount = buses
            .where(
              (b) =>
                  deriveBusLiveStatus(liveMap[b.id], b.status) ==
                  BusLiveStatus.delayed,
            )
            .length;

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
            padding: const EdgeInsets.all(16),
            children: [
              if (isOffline) ...[
                const OfflineBanner(),
                const SizedBox(height: 12),
              ],
              // 0) Sleek Transit Hero Banner
              Container(
                decoration: BoxDecoration(
                  gradient: AppColors.heroGradient,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.heroCobalt.withValues(alpha: 0.22),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  children: [
                    Positioned(
                      right: 0,
                      top: 0,
                      bottom: 0,
                      width: 155,
                      child: Opacity(
                        opacity: 0.38,
                        child: Image.asset(
                          'assets/images/transit_hero.jpg',
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => const SizedBox.shrink(),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Live Fleet Radar',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '$runningCount running · $delayedCount delayed · ${buses.length} total buses',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.88),
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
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
                                            .withValues(alpha: 0.4)
                                      : Theme.of(context)
                                            .colorScheme
                                            .surfaceContainerLowest,
                                  border: Border.all(
                                    color: isSelected
                                        ? Theme.of(context).colorScheme.primary
                                        : Theme.of(context)
                                              .colorScheme
                                              .outlineVariant,
                                    width: isSelected ? 1.8 : 1.0,
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Row(
                                          children: [
                                            Container(
                                              width: 28,
                                              height: 28,
                                              decoration: BoxDecoration(
                                                color: AppColors.busAmber
                                                    .withValues(alpha: 0.2),
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                              ),
                                              child: const Icon(
                                                Icons.directions_bus_rounded,
                                                size: 16,
                                                color: Color(0xFFB45309),
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Text(
                                              'Bus ${b.busCode}',
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w800,
                                                fontSize: 16,
                                              ),
                                            ),
                                          ],
                                        ),
                                        if (route != null)
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 3,
                                            ),
                                            decoration: BoxDecoration(
                                              color: Theme.of(context)
                                                  .colorScheme
                                                  .primary
                                                  .withValues(alpha: 0.1),
                                              borderRadius:
                                                  BorderRadius.circular(999),
                                            ),
                                            child: Text(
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
                                          ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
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
              // 2) "Live position" Interactive Zoomable Map Card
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
                                      ? 'Approaching $nextStopName · Pinch or +/- to zoom'
                                      : 'Live fleet telemetry · Pinch or +/- to zoom',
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
