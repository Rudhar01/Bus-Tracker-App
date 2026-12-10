import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bustrack/core/network/api_client.dart';
import 'package:bustrack/core/widgets/status_views.dart';
import 'package:bustrack/features/admin/presentation/admin_providers.dart';
import 'package:bustrack/features/shared/domain/transit_models.dart';

class AdminSchedulesView extends ConsumerWidget {
  const AdminSchedulesView({super.key});

  static const _dayLabels = {
    1: 'Mon',
    2: 'Tue',
    3: 'Wed',
    4: 'Thu',
    5: 'Fri',
    6: 'Sat',
    7: 'Sun',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final schedulesAsync = ref.watch(schedulesStreamProvider);
    final routes = ref.watch(routesStreamProvider).value ?? const <RouteItem>[];
    final buses = ref.watch(busesStreamProvider).value ?? const <BusItem>[];
    final drivers =
        ref.watch(driversStreamProvider).value ?? const <DriverItem>[];

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openScheduleDialog(
          context,
          ref,
          routes: routes,
          buses: buses,
          drivers: drivers,
        ),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Schedule'),
      ),
      body: schedulesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => AppErrorState(message: extractApiError(e)),
        data: (schedules) {
          if (schedules.isEmpty) {
            return const AppEmptyState(
              icon: Icons.schedule_rounded,
              title: 'No schedules configured',
              subtitle:
                  'Assign a route, bus, driver, and recurring days of week.',
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
            itemCount: schedules.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, idx) {
              final sc = schedules[idx];
              final routeLabel =
                  routes
                      .where((r) => r.id == sc.routeId)
                      .map((r) => 'Route ${r.code} · ${r.name}')
                      .firstOrNull ??
                  sc.routeId;
              final busLabel =
                  buses
                      .where((b) => b.id == sc.busId)
                      .map((b) => 'Bus ${b.busCode}')
                      .firstOrNull ??
                  sc.busId;
              final driverLabel =
                  drivers
                      .where((d) => d.userId == sc.driverId)
                      .map((d) => d.name)
                      .firstOrNull ??
                  sc.driverId;
              final days = sc.daysOfWeek
                  .map((d) => _dayLabels[d] ?? d.toString())
                  .join(', ');

              return Card(
                child: ListTile(
                  leading: const CircleAvatar(
                    child: Icon(Icons.schedule_rounded),
                  ),
                  title: Text(
                    '$routeLabel · ${sc.startTime}–${sc.endTime}',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text('$busLabel · $driverLabel\nDays: $days'),
                  isThreeLine: true,
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline_rounded),
                    onPressed: () async {
                      await ref
                          .read(transitRepositoryProvider)
                          .deleteSchedule(sc.id);
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _openScheduleDialog(
    BuildContext context,
    WidgetRef ref, {
    required List<RouteItem> routes,
    required List<BusItem> buses,
    required List<DriverItem> drivers,
  }) async {
    if (routes.isEmpty || buses.isEmpty || drivers.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Create at least one route, bus, and driver first.'),
        ),
      );
      return;
    }

    String routeId = routes.first.id;
    String busId = buses.first.id;
    String driverId = drivers.first.userId;
    final startCtrl = TextEditingController(text: '08:00');
    final endCtrl = TextEditingController(text: '10:30');
    final days = <int>{1, 2, 3, 4, 5};
    bool saving = false;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('Create Schedule'),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<String>(
                    initialValue: routeId,
                    decoration: const InputDecoration(labelText: 'Route'),
                    items: routes
                        .map(
                          (r) => DropdownMenuItem(
                            value: r.id,
                            child: Text('Route ${r.code} · ${r.name}'),
                          ),
                        )
                        .toList(),
                    onChanged: (v) => setLocal(() => routeId = v ?? routeId),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: busId,
                    decoration: const InputDecoration(labelText: 'Bus'),
                    items: buses
                        .map(
                          (b) => DropdownMenuItem(
                            value: b.id,
                            child: Text('Bus ${b.busCode}'),
                          ),
                        )
                        .toList(),
                    onChanged: (v) => setLocal(() => busId = v ?? busId),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: driverId,
                    decoration: const InputDecoration(labelText: 'Driver'),
                    items: drivers
                        .map(
                          (d) => DropdownMenuItem(
                            value: d.userId,
                            child: Text(d.name),
                          ),
                        )
                        .toList(),
                    onChanged: (v) => setLocal(() => driverId = v ?? driverId),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: startCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Start (HH:MM)',
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: endCtrl,
                          decoration: const InputDecoration(
                            labelText: 'End (HH:MM)',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 6,
                    children: _dayLabels.entries
                        .map(
                          (e) => FilterChip(
                            label: Text(e.value),
                            selected: days.contains(e.key),
                            onSelected: (on) => setLocal(() {
                              if (on) {
                                days.add(e.key);
                              } else if (days.length > 1) {
                                days.remove(e.key);
                              }
                            }),
                          ),
                        )
                        .toList(),
                  ),
                ],
              ),
            ),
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
                        await ref
                            .read(transitRepositoryProvider)
                            .createSchedule({
                              'route_id': routeId,
                              'bus_id': busId,
                              'driver_id': driverId,
                              'days_of_week': (days.toList()..sort()),
                              'start_time': startCtrl.text.trim(),
                              'end_time': endCtrl.text.trim(),
                              'is_active': true,
                            });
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
              child: Text(saving ? 'Saving...' : 'Create'),
            ),
          ],
        ),
      ),
    );
  }
}
