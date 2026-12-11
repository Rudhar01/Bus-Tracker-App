import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import 'package:bustrack/core/map/transit_map_factory.dart';
import 'package:bustrack/core/map/transit_map_view.dart';
import 'package:bustrack/core/network/api_client.dart';
import 'package:bustrack/core/theme/app_theme.dart';
import 'package:bustrack/core/utils/polyline_codec.dart';
import 'package:bustrack/core/widgets/floating_nav_bar.dart';
import 'package:bustrack/core/widgets/status_views.dart';
import 'package:bustrack/features/admin/presentation/admin_providers.dart';
import 'package:bustrack/features/auth/presentation/auth_providers.dart';
import 'package:bustrack/features/passenger/presentation/passenger_providers.dart';
import 'package:bustrack/features/shared/domain/transit_models.dart';

class PassengerRoutesAndNearbyView extends ConsumerStatefulWidget {
  const PassengerRoutesAndNearbyView({super.key});

  @override
  ConsumerState<PassengerRoutesAndNearbyView> createState() =>
      _PassengerRoutesAndNearbyViewState();
}

class _PassengerRoutesAndNearbyViewState
    extends ConsumerState<PassengerRoutesAndNearbyView> {
  int _segmentIndex = 0;
  final _queryCtrl = TextEditingController();
  String _query = '';
  List<String> _recent = const [];

  @override
  void initState() {
    super.initState();
    _loadRecent();
  }

  Future<void> _loadRecent() async {
    final items = await ref
        .read(passengerRepositoryProvider)
        .loadRecentSearches();
    if (mounted) setState(() => _recent = items);
  }

  @override
  void dispose() {
    _queryCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 108),
      children: [
        Text(
          'Routes',
          style: Theme.of(context).textTheme.headlineMedium
              ?.copyWith(fontWeight: FontWeight.w900, letterSpacing: -0.5),
        ),
        const SizedBox(height: 14),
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
            controller: _queryCtrl,
            decoration: InputDecoration(
              hintText: 'Search route number or stop',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _query.isNotEmpty
                  ? IconButton(
                      onPressed: () {
                        _queryCtrl.clear();
                        setState(() => _query = '');
                      },
                      icon: const Icon(Icons.close_rounded),
                    )
                  : null,
            ),
            onChanged: (v) => setState(() => _query = v),
            onSubmitted: (v) async {
              await ref.read(passengerRepositoryProvider).saveRecentSearch(v);
              await _loadRecent();
            },
          ),
        ),
        if (_recent.isNotEmpty && _segmentIndex == 0) ...[
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            children: _recent
                .map(
                  (q) => ActionChip(
                    label: Text(q),
                    onPressed: () {
                      _queryCtrl.text = q;
                      setState(() => _query = q);
                    },
                  ),
                )
                .toList(),
          ),
        ],
        const SizedBox(height: 14),
        PillSegmentedControl(
          labels: const ['All', 'Nearby', 'Saved'],
          selectedIndex: _segmentIndex,
          onChanged: (i) => setState(() => _segmentIndex = i),
        ),
        const SizedBox(height: 16),
        if (_segmentIndex == 0)
          _AllRoutesList(query: _query)
        else if (_segmentIndex == 1)
          _NearbyStopsList(query: _query)
        else
          const _SavedTabList(),
      ],
    );
  }
}

class _AllRoutesList extends ConsumerWidget {
  const _AllRoutesList({required this.query});

  final String query;

  static const _badgePalette = [
    AppColors.badgeGold,
    AppColors.badgeSky,
    AppColors.badgeMint,
    AppColors.badgeLavender,
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ref.watch(appConfigProvider);
    final routes = ref.watch(routesStreamProvider).value ?? const <RouteItem>[];
    final stops = ref.watch(stopsStreamProvider).value ?? const <StopItem>[];
    final buses = ref.watch(busesStreamProvider).value ?? const <BusItem>[];
    final liveMap = ref.watch(liveBusLocationsProvider).value ?? const {};
    final user = ref.watch(currentUserProvider).value;
    final useMiles = ref.watch(useMilesProvider);
    final stopMap = {for (final s in stops) s.id: s};

    final filtered = routes.where((r) {
      if (query.isEmpty) return true;
      final q = query.toLowerCase();
      final stopNames = r.stopIds
          .map((id) => stopMap[id]?.name.toLowerCase() ?? '')
          .join(' ');
      return r.name.toLowerCase().contains(q) ||
          r.code.toLowerCase().contains(q) ||
          stopNames.contains(q);
    }).toList();

    if (filtered.isEmpty) {
      return const AppEmptyState(
        icon: Icons.route_outlined,
        title: 'No routes found',
        subtitle: 'Try searching another stop or route number.',
      );
    }

    return Column(
      children: List.generate(filtered.length, (idx) {
        final route = filtered[idx];
        final orderedStops = route.stopIds
            .map((id) => stopMap[id])
            .whereType<StopItem>()
            .toList();
        final isFav = user?.favorites.routes.contains(route.id) ?? false;
        final badgeColor = _badgePalette[idx % _badgePalette.length];

        final liveCount = buses.where((b) {
          final live = liveMap[b.id];
          final rId = live?.routeId ?? b.currentRouteId;
          if (rId != route.id) return false;
          final st = deriveBusLiveStatus(live, b.status);
          return st == BusLiveStatus.running || st == BusLiveStatus.delayed;
        }).length;

        return Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.035),
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Material(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(24),
              clipBehavior: Clip.antiAlias,
              child: Theme(
                data: Theme.of(context)
                    .copyWith(dividerColor: Colors.transparent),
                child: ExpansionTile(
                  tilePadding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                  childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  leading: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: badgeColor,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      route.code,
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 17,
                        color: AppColors.primaryLight,
                      ),
                    ),
                  ),
                  title: Row(
                    children: [
                      Expanded(
                        child: Text(
                          route.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: liveCount > 0
                              ? AppColors.livePillBg
                              : const Color(0xFFE2E8F0),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          liveCount == 0
                              ? 'Idle'
                              : (liveCount == 1
                                    ? '1 bus live'
                                    : '$liveCount buses live'),
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: liveCount > 0
                                ? AppColors.livePillFg
                                : const Color(0xFF475569),
                          ),
                        ),
                      ),
                    ],
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 2),
                      Text(
                        '${orderedStops.length} stops · ${formatDistance(route.distanceMeters, useMiles: useMiles)}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 14),
                      _HorizontalStopTrack(
                        nodeCount: orderedStops.length.clamp(2, 5),
                      ),
                    ],
                  ),
                  trailing: const SizedBox.shrink(),
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton.icon(
                          onPressed: () async {
                            final favs = user?.favorites;
                            if (favs == null) return;
                            final list = List<String>.from(favs.routes);
                            isFav ? list.remove(route.id) : list.add(route.id);
                            await ref
                                .read(authRepositoryProvider)
                                .updateProfile(
                                  favorites: favs.copyWith(routes: list),
                                );
                            ref.invalidate(currentUserProvider);
                          },
                          icon: Icon(
                            isFav
                                ? Icons.star_rounded
                                : Icons.star_border_rounded,
                            color: isFav ? AppColors.busAmber : null,
                          ),
                          label: Text(isFav ? 'Saved' : 'Save Route'),
                        ),
                      ],
                    ),
                    if (orderedStops.isNotEmpty)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: SizedBox(
                          height: 170,
                          child: TransitMapFactory.build(
                            provider: config.mapProvider,
                            center: GeoPoint(
                              orderedStops.first.lat,
                              orderedStops.first.lng,
                            ),
                            zoom: 12.8,
                            polylines: [
                              MapRoutePolyline(
                                routeId: route.id,
                                points: route.polyline.isNotEmpty
                                    ? decodePolyline(route.polyline)
                                    : orderedStops
                                          .map((s) => GeoPoint(s.lat, s.lng))
                                          .toList(),
                                color: AppColors.primaryLight,
                              ),
                            ],
                            stops: orderedStops
                                .map(
                                  (s) => MapStopMarker(
                                    stopId: s.id,
                                    name: s.name,
                                    position: GeoPoint(s.lat, s.lng),
                                  ),
                                )
                                .toList(),
                          ),
                        ),
                      ),
                    const SizedBox(height: 8),
                    for (var i = 0; i < orderedStops.length; i++)
                      ListTile(
                        dense: true,
                        leading: CircleAvatar(
                          radius: 12,
                          backgroundColor: Theme.of(context).colorScheme.primary
                              .withValues(alpha: 0.1),
                          child: Text(
                            '${i + 1}',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        title: Text(orderedStops[i].name),
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}

/// Clean horizontal stop-line diagram (○───○───○───○) inspired by reference UI.
class _HorizontalStopTrack extends StatelessWidget {
  const _HorizontalStopTrack({required this.nodeCount});

  final int nodeCount;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final lineColor = isDark ? Colors.white70 : AppColors.primaryLight;
    final fillColor = Theme.of(context).colorScheme.surface;

    return SizedBox(
      height: 18,
      child: Row(
        children: List.generate(nodeCount * 2 - 1, (i) {
          if (i.isEven) {
            return Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: fillColor,
                border: Border.all(color: lineColor, width: 2.5),
              ),
            );
          }
          return Expanded(child: Container(height: 2.5, color: lineColor));
        }),
      ),
    );
  }
}

class _NearbyStopsList extends ConsumerStatefulWidget {
  const _NearbyStopsList({required this.query});

  final String query;

  @override
  ConsumerState<_NearbyStopsList> createState() => _NearbyStopsListState();
}

class _NearbyStopsListState extends ConsumerState<_NearbyStopsList> {
  GeoPoint _myPos = const GeoPoint(30.7385, 76.7858);

  @override
  void initState() {
    super.initState();
    _locate();
  }

  Future<void> _locate() async {
    try {
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          timeLimit: Duration(seconds: 4),
        ),
      );
      if (mounted) {
        setState(() => _myPos = GeoPoint(pos.latitude, pos.longitude));
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final useMiles = ref.watch(useMilesProvider);
    final stops = ref.watch(stopsStreamProvider).value ?? const <StopItem>[];
    final routes = ref.watch(routesStreamProvider).value ?? const <RouteItem>[];
    final buses = ref.watch(busesStreamProvider).value ?? const <BusItem>[];
    final liveMap = ref.watch(liveBusLocationsProvider).value ?? const {};
    final user = ref.watch(currentUserProvider).value;

    final sorted =
        stops
            .where(
              (s) =>
                  widget.query.isEmpty ||
                  s.name.toLowerCase().contains(widget.query.toLowerCase()),
            )
            .map(
              (s) => (
                stop: s,
                dist: haversineMeters(_myPos.lat, _myPos.lng, s.lat, s.lng),
              ),
            )
            .toList()
          ..sort((a, b) => a.dist.compareTo(b.dist));

    if (sorted.isEmpty) {
      return const AppEmptyState(
        icon: Icons.near_me_outlined,
        title: 'No nearby stops',
        subtitle:
            'Stops configured by Fleet Admin will appear sorted by distance.',
      );
    }

    return Column(
      children: sorted.map((item) {
        final stop = item.stop;
        final isFav = user?.favorites.stops.contains(stop.id) ?? false;

        final arriving = <String>[];
        for (final b in buses) {
          final live = liveMap[b.id];
          if (live == null) continue;
          final route = routes.where((r) => r.id == live.routeId).firstOrNull;
          if (route == null || !route.stopIds.contains(stop.id)) continue;
          final d = haversineMeters(live.lat, live.lng, stop.lat, stop.lng);
          final spd = live.speed > 1.5 ? live.speed : 7.8;
          final mins = (d / spd / 60.0).ceil().clamp(1, 99);
          arriving.add('Bus ${b.busCode} ($mins min)');
        }

        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Card(
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 8,
              ),
              leading: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.badgeSky,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.hail_rounded,
                  color: AppColors.primaryLight,
                ),
              ),
              title: Text(
                stop.name,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              subtitle: Text(
                '${formatDistance(item.dist, useMiles: useMiles)} away\n'
                '${arriving.isEmpty ? 'No live buses en route right now' : arriving.join(' · ')}',
              ),
              isThreeLine: true,
              trailing: IconButton(
                icon: Icon(
                  isFav ? Icons.star_rounded : Icons.star_border_rounded,
                  color: isFav ? AppColors.busAmber : null,
                ),
                onPressed: () async {
                  final favs = user?.favorites;
                  if (favs == null) return;
                  final list = List<String>.from(favs.stops);
                  isFav ? list.remove(stop.id) : list.add(stop.id);
                  await ref
                      .read(authRepositoryProvider)
                      .updateProfile(favorites: favs.copyWith(stops: list));
                  ref.invalidate(currentUserProvider);
                },
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _SavedTabList extends ConsumerWidget {
  const _SavedTabList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider).value;
    final routes = ref.watch(routesStreamProvider).value ?? const <RouteItem>[];
    final stops = ref.watch(stopsStreamProvider).value ?? const <StopItem>[];

    final favRoutes = routes
        .where((r) => user?.favorites.routes.contains(r.id) ?? false)
        .toList();
    final favStops = stops
        .where((s) => user?.favorites.stops.contains(s.id) ?? false)
        .toList();

    if (favRoutes.isEmpty && favStops.isEmpty) {
      return const AppEmptyState(
        icon: Icons.star_border_rounded,
        title: 'No saved routes or stops',
        subtitle:
            'Tap Save on any route or star a stop to quick-access it here.',
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (favRoutes.isNotEmpty) ...[
          Text(
            'Saved Routes',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          ...favRoutes.map(
            (r) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: ListTile(
                  leading: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.badgeGold,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      r.code,
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        color: AppColors.primaryLight,
                      ),
                    ),
                  ),
                  title: Text(
                    r.name,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text('${r.stopIds.length} stops'),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
        if (favStops.isNotEmpty) ...[
          Text(
            'Saved Stops',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          ...favStops.map(
            (s) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: ListTile(
                  leading: const Icon(Icons.place_rounded),
                  title: Text(
                    s.name,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
