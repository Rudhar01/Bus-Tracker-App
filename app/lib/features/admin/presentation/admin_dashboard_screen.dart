import 'package:cloud_firestore/cloud_firestore.dart' hide GeoPoint;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bustrack/core/map/transit_map_factory.dart';
import 'package:bustrack/core/map/transit_map_view.dart';
import 'package:bustrack/core/network/api_client.dart';
import 'package:bustrack/core/theme/app_theme.dart';
import 'package:bustrack/core/utils/polyline_codec.dart';
import 'package:bustrack/core/widgets/status_views.dart';
import 'package:bustrack/features/admin/presentation/admin_providers.dart';
import 'package:bustrack/features/passenger/presentation/passenger_providers.dart';
import 'package:bustrack/features/shared/domain/transit_models.dart';

final adminAnalyticsProvider = FutureProvider<Map<String, dynamic>>((
  ref,
) async {
  final dio = ref.watch(dioProvider);
  final res = await dio.get<Map<String, dynamic>>('/analytics/summary');
  return res.data ?? const {};
});

final adminFeedbackStreamProvider = StreamProvider<List<Map<String, dynamic>>>((
  ref,
) {
  return FirebaseFirestore.instance
      .collection('feedback')
      .orderBy('createdAt', descending: true)
      .limit(20)
      .snapshots()
      .map((snap) => snap.docs.map((d) => {'id': d.id, ...d.data()}).toList());
});

class AdminDashboardView extends ConsumerStatefulWidget {
  const AdminDashboardView({super.key});

  @override
  ConsumerState<AdminDashboardView> createState() => _AdminDashboardViewState();
}

class _AdminDashboardViewState extends ConsumerState<AdminDashboardView> {
  final _titleCtrl = TextEditingController();
  final _msgCtrl = TextEditingController();
  String? _targetRouteId;
  bool _sendingBroadcast = false;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _msgCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final config = ref.watch(appConfigProvider);
    final buses = ref.watch(busesStreamProvider).value ?? const <BusItem>[];
    final routes = ref.watch(routesStreamProvider).value ?? const <RouteItem>[];
    final liveMap = ref.watch(liveBusLocationsProvider).value ?? const {};
    final alerts = ref.watch(recentAlertsProvider).value ?? const <AlertItem>[];
    final analytics = ref.watch(adminAnalyticsProvider).value;
    final feedbacks = ref.watch(adminFeedbackStreamProvider).value ?? const [];

    final activeCount = buses.where((b) {
      final st = deriveBusLiveStatus(liveMap[b.id], b.status);
      return st == BusLiveStatus.running || st == BusLiveStatus.delayed;
    }).length;
    final delayedCount = buses
        .where(
          (b) =>
              deriveBusLiveStatus(liveMap[b.id], b.status) ==
              BusLiveStatus.delayed,
        )
        .length;
    final offlineCount = buses
        .where(
          (b) =>
              deriveBusLiveStatus(liveMap[b.id], b.status) ==
              BusLiveStatus.offline,
        )
        .length;

    final markers = buses
        .map((b) {
          final live = liveMap[b.id];
          if (live == null) return null;
          final st = deriveBusLiveStatus(live, b.status);
          return MapBusMarker(
            busId: b.id,
            label: 'Bus ${b.busCode}',
            position: GeoPoint(live.lat, live.lng),
            headingDegrees: live.heading,
            isDelayed: st == BusLiveStatus.delayed,
            isOffline: st == BusLiveStatus.offline,
          );
        })
        .whereType<MapBusMarker>()
        .toList();

    final polylines = routes
        .where((r) => r.polyline.isNotEmpty)
        .map(
          (r) => MapRoutePolyline(
            routeId: r.id,
            points: decodePolyline(r.polyline),
            color: AppColors.primaryLight.withValues(alpha: 0.7),
            strokeWidth: 4.0,
          ),
        )
        .toList();

    final center = markers.isNotEmpty
        ? markers.first.position
        : const GeoPoint(30.7385, 76.7858);

    return RefreshIndicator(
      onRefresh: () async => ref.invalidate(adminAnalyticsProvider),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 108),
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _KpiCard(
                title: 'Active Buses',
                value: '${analytics?['active_buses'] ?? activeCount}',
                color: AppColors.running,
                icon: Icons.directions_bus_rounded,
              ),
              _KpiCard(
                title: 'Delayed',
                value: '${analytics?['delayed_buses'] ?? delayedCount}',
                color: AppColors.delayed,
                icon: Icons.schedule_rounded,
              ),
              _KpiCard(
                title: 'Offline',
                value: '${analytics?['offline_buses'] ?? offlineCount}',
                color: AppColors.offline,
                icon: Icons.wifi_off_rounded,
              ),
              _KpiCard(
                title: 'Trips Today',
                value: '${analytics?['trips_today'] ?? 0}',
                color: AppColors.primaryLight,
                icon: Icons.route_rounded,
              ),
              _KpiCard(
                title: 'On-Time SLA',
                value: '${analytics?['on_time_percent'] ?? 100}%',
                color: AppColors.secondaryLight,
                icon: Icons.verified_rounded,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'Live Fleet Map',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                  ),
                ),
                SizedBox(
                  height: 290,
                  child: TransitMapFactory.build(
                    provider: config.mapProvider,
                    center: center,
                    zoom: 12.8,
                    buses: markers,
                    polylines: polylines,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Send Broadcast Announcement',
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _titleCtrl,
                    decoration: const InputDecoration(labelText: 'Title'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _msgCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Announcement Message',
                    ),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String?>(
                    initialValue: _targetRouteId,
                    decoration: const InputDecoration(labelText: 'Audience'),
                    items: [
                      const DropdownMenuItem<String?>(
                        value: null,
                        child: Text('All Users'),
                      ),
                      ...routes.map(
                        (r) => DropdownMenuItem<String?>(
                          value: r.id,
                          child: Text('Route ${r.code} Subscribers'),
                        ),
                      ),
                    ],
                    onChanged: (v) => setState(() => _targetRouteId = v),
                  ),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: _sendingBroadcast ? null : _sendAnnouncement,
                    icon: const Icon(Icons.campaign_rounded),
                    label: Text(
                      _sendingBroadcast
                          ? 'Broadcasting...'
                          : 'Send Announcement',
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'SOS, Delay & Service Alerts',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          if (alerts.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text('No alerts recorded.'),
              ),
            )
          else
            ...alerts.take(12).map((a) {
              final color = a.type == 'sos' || a.type == 'offline'
                  ? AppColors.offline
                  : AppColors.delayed;
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: color.withValues(alpha: 0.15),
                    child: Icon(Icons.warning_rounded, color: color),
                  ),
                  title: Text(
                    '${a.type.toUpperCase()} · ${a.busId ?? a.routeId ?? 'Fleet'}',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(a.message),
                  trailing: a.resolved
                      ? const Chip(label: Text('Resolved'))
                      : OutlinedButton(
                          onPressed: () async {
                            await ref
                                .read(dioProvider)
                                .post<void>('/alerts/${a.id}/resolve');
                          },
                          child: const Text('Resolve'),
                        ),
                ),
              );
            }),
          const SizedBox(height: 16),
          Text(
            'Passenger Feedback',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          ...feedbacks.take(8).map((fb) {
            final resolved = fb['resolved'] == true;
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                title: Text(fb['message']?.toString() ?? ''),
                subtitle: Text('Category: ${fb['category'] ?? 'general'}'),
                trailing: resolved
                    ? const Chip(label: Text('Resolved'))
                    : TextButton(
                        onPressed: () async {
                          await ref
                              .read(dioProvider)
                              .post<void>('/feedback/${fb['id']}/resolve');
                        },
                        child: const Text('Resolve'),
                      ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Future<void> _sendAnnouncement() async {
    if (_titleCtrl.text.trim().length < 2 || _msgCtrl.text.trim().length < 3) {
      return;
    }
    setState(() => _sendingBroadcast = true);
    try {
      await ref
          .read(dioProvider)
          .post<void>(
            '/announcements',
            data: {
              'title': _titleCtrl.text.trim(),
              'message': _msgCtrl.text.trim(),
              'route_id': _targetRouteId,
            },
          );
      _titleCtrl.clear();
      _msgCtrl.clear();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Broadcast announcement dispatched.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(extractApiError(e))));
      }
    } finally {
      if (mounted) setState(() => _sendingBroadcast = false);
    }
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.title,
    required this.value,
    required this.color,
    required this.icon,
  });

  final String title;
  final String value;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 158,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: color, size: 22),
              const SizedBox(height: 8),
              Text(
                value,
                style: Theme.of(context).textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w900),
              ),
              Text(title, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}
