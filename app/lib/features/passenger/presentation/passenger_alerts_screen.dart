import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bustrack/core/network/api_client.dart';
import 'package:bustrack/core/theme/app_theme.dart';
import 'package:bustrack/core/widgets/status_views.dart';
import 'package:bustrack/features/admin/presentation/admin_providers.dart';
import 'package:bustrack/features/passenger/presentation/passenger_providers.dart';
import 'package:bustrack/features/shared/domain/transit_models.dart';

class PassengerAlertsAndHistoryView extends ConsumerWidget {
  const PassengerAlertsAndHistoryView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subsAsync = ref.watch(subscriptionsProvider);
    final alertsAsync = ref.watch(recentAlertsProvider);
    final historyAsync = ref.watch(tripHistoryProvider);
    final routes = ref.watch(routesStreamProvider).value ?? const <RouteItem>[];
    final stops = ref.watch(stopsStreamProvider).value ?? const <StopItem>[];

    final routeMap = {for (final r in routes) r.id: r};
    final stopMap = {for (final s in stops) s.id: s};

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(subscriptionsProvider);
        ref.invalidate(tripHistoryProvider);
      },
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 108),
        children: [
          Text(
            'Alerts',
            style: Theme.of(context).textTheme.headlineMedium
                ?.copyWith(fontWeight: FontWeight.w900, letterSpacing: -0.5),
          ),
          const SizedBox(height: 14),
          Text(
            'My Stop Subscriptions',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          subsAsync.when(
            loading: () => const AppSkeletonBox(height: 80),
            error: (e, _) => AppErrorState(message: extractApiError(e)),
            data: (subs) {
              if (subs.isEmpty) {
                return const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text(
                      'No active stop alerts. Open any bus on Live Map and tap "Subscribe to Stop Alert".',
                    ),
                  ),
                );
              }
              return Column(
                children: subs.map((s) {
                  final r = routeMap[s.routeId];
                  final st = stopMap[s.stopId];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: const CircleAvatar(
                        child: Icon(Icons.notifications_active_rounded),
                      ),
                      title: Text(
                        '${r != null ? 'Route ${r.code}' : s.routeId} → ${st?.name ?? s.stopId}',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(
                        'Alert ${s.minutesBefore} minutes before arrival',
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline_rounded),
                        onPressed: () async {
                          await ref
                              .read(passengerRepositoryProvider)
                              .deleteSubscription(s.id);
                          ref.invalidate(subscriptionsProvider);
                        },
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),
          const SizedBox(height: 20),
          Text(
            'Live Transit Alerts & Announcements',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          alertsAsync.when(
            loading: () => const AppSkeletonBox(height: 80),
            error: (e, _) => AppErrorState(message: extractApiError(e)),
            data: (alerts) {
              if (alerts.isEmpty) {
                return const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text(
                      'All services running normally. No active alerts.',
                    ),
                  ),
                );
              }
              return Column(
                children: alerts.map((a) {
                  final color = switch (a.type) {
                    'sos' || 'offline' => AppColors.offline,
                    'delay' || 'breakdown' => AppColors.delayed,
                    _ => AppColors.primaryLight,
                  };
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: color.withValues(alpha: 0.16),
                        child: Icon(Icons.campaign_rounded, color: color),
                      ),
                      title: Text(
                        a.type.toUpperCase(),
                        style: TextStyle(
                          color: color,
                          fontWeight: FontWeight.w800,
                          fontSize: 12,
                        ),
                      ),
                      subtitle: Text(a.message),
                    ),
                  );
                }).toList(),
              );
            },
          ),
          const SizedBox(height: 20),
          Text(
            'Recent Trips',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          historyAsync.when(
            loading: () => const AppSkeletonBox(height: 80),
            error: (e, _) => AppErrorState(message: extractApiError(e)),
            data: (trips) {
              if (trips.isEmpty) {
                return const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('No trip history recorded yet.'),
                  ),
                );
              }
              return Column(
                children: trips.take(10).map((t) {
                  final r = routeMap[t.routeId];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: const Icon(Icons.history_rounded),
                      title: Text(
                        r != null ? 'Route ${r.code} · ${r.name}' : t.routeId,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(
                        'Status: ${t.status} · Delay: ${t.delayMinutes} min',
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}
