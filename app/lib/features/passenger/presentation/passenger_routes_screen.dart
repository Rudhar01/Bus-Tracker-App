import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import 'package:bustrack/core/map/transit_map_factory.dart';
import 'package:bustrack/core/map/transit_map_view.dart';
import 'package:bustrack/core/network/api_client.dart';
import 'package:bustrack/core/theme/app_theme.dart';
import 'package:bustrack/core/utils/polyline_codec.dart';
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
    extends ConsumerState<PassengerRoutesAndNearbyView>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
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
              Tab(text: 'All Routes'),
              Tab(text: 'Nearby Stops'),
              Tab(text: 'Favorites'),
            ],
          ),
        ),
        Expanded(
          child: TabBarView(
            controller: _tabs,
            children: const [
              _AllRoutesTab(),
              _NearbyStopsTab(),
              _FavoritesTab(),
            ],
          ),
        ),
      ],
    );
  }
}

class _AllRoutesTab extends ConsumerStatefulWidget {
  const _AllRoutesTab();

  @override
  ConsumerState<_AllRoutesTab> createState() => _AllRoutesTabState();
}

class _AllRoutesTabState extends ConsumerState<_AllRoutesTab> {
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
    final config = ref.watch(appConfigProvider);
    final routes = ref.watch(routesStreamProvider).value ?? const <RouteItem>[];
    final stops = ref.watch(stopsStreamProvider).value ?? const <StopItem>[];
    final user = ref.watch(currentUserProvider).value;
    final stopMap = {for (final s in stops) s.id: s};

    final filtered = routes.where((r) {
      if (_query.isEmpty) return true;
      final q = _query.toLowerCase();
      final stopNames = r.stopIds
          .map((id) => stopMap[id]?.name.toLowerCase() ?? '')
          .join(' ');
      return r.name.toLowerCase().contains(q) ||
          r.code.toLowerCase().contains(q) ||
          stopNames.contains(q);
    }).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        TextField(
          controller: _queryCtrl,
          decoration: const InputDecoration(
            hintText: 'Search route number, name, or stop...',
            prefixIcon: Icon(Icons.search_rounded),
          ),
          onChanged: (v) => setState(() => _query = v),
          onSubmitted: (v) async {
            await ref.read(passengerRepositoryProvider).saveRecentSearch(v);
            await _loadRecent();
          },
        ),
        if (_recent.isNotEmpty) ...[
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
        if (filtered.isEmpty)
          const AppEmptyState(
            icon: Icons.route_outlined,
            title: 'No routes found',
            subtitle: 'Try searching another stop or route number.',
          )
        else
          ...filtered.map((route) {
            final orderedStops = route.stopIds
                .map((id) => stopMap[id])
                .whereType<StopItem>()
                .toList();
            final isFav = user?.favorites.routes.contains(route.id) ?? false;

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Card(
                child: ExpansionTile(
                  leading: CircleAvatar(
                    backgroundColor: _hex(route.color).withValues(alpha: 0.16),
                    child: Text(
                      route.code,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: _hex(route.color),
                      ),
                    ),
                  ),
                  title: Text(
                    route.name,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    '${orderedStops.length} stops · ${formatDistance(route.distanceMeters)}',
                  ),
                  trailing: IconButton(
                    icon: Icon(
                      isFav ? Icons.star_rounded : Icons.star_border_rounded,
                      color: isFav ? AppColors.busAmber : null,
                    ),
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
                  ),
                  children: [
                    if (orderedStops.isNotEmpty)
                      SizedBox(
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
                              color: _hex(route.color),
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
                    for (var i = 0; i < orderedStops.length; i++)
                      ListTile(
                        dense: true,
                        leading: Text('${i + 1}'),
                        title: Text(orderedStops[i].name),
                      ),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }

  Color _hex(String hex) {
    final clean = hex.replaceFirst('#', '');
    return Color(int.parse('FF$clean', radix: 16));
  }
}

class _NearbyStopsTab extends ConsumerStatefulWidget {
  const _NearbyStopsTab();

  @override
  ConsumerState<_NearbyStopsTab> createState() => _NearbyStopsTabState();
}

class _NearbyStopsTabState extends ConsumerState<_NearbyStopsTab> {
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

    return RefreshIndicator(
      onRefresh: _locate,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: sorted.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, idx) {
          final item = sorted[idx];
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

          return Card(
            child: ListTile(
              leading: const CircleAvatar(child: Icon(Icons.hail_rounded)),
              title: Text(
                stop.name,
                style: const TextStyle(fontWeight: FontWeight.w700),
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
          );
        },
      ),
    );
  }
}

class _FavoritesTab extends ConsumerWidget {
  const _FavoritesTab();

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
        title: 'No favorites saved yet',
        subtitle: 'Tap the star icon on any route or stop to save it here.',
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (favRoutes.isNotEmpty) ...[
          Text(
            'Favorite Routes',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          ...favRoutes.map(
            (r) => Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: const Icon(Icons.route_rounded),
                title: Text('Route ${r.code} · ${r.name}'),
                subtitle: Text('${r.stopIds.length} stops'),
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
        if (favStops.isNotEmpty) ...[
          Text(
            'Favorite Stops',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          ...favStops.map(
            (s) => Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: const Icon(Icons.place_rounded),
                title: Text(s.name),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
