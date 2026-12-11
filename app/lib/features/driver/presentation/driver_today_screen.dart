import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bustrack/core/network/api_client.dart';
import 'package:bustrack/core/theme/app_theme.dart';
import 'package:bustrack/core/widgets/status_views.dart';
import 'package:bustrack/features/admin/presentation/admin_providers.dart';
import 'package:bustrack/features/auth/presentation/auth_providers.dart';
import 'package:bustrack/features/driver/presentation/driver_permission_wizard.dart';
import 'package:bustrack/features/driver/presentation/driver_providers.dart';
import 'package:bustrack/features/shared/domain/transit_models.dart';

class DriverTodayView extends ConsumerStatefulWidget {
  const DriverTodayView({super.key, this.onTripStarted});

  final VoidCallback? onTripStarted;

  @override
  ConsumerState<DriverTodayView> createState() => _DriverTodayViewState();
}

class _DriverTodayViewState extends ConsumerState<DriverTodayView> {
  bool _starting = false;

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider).value;
    final buses = ref.watch(busesStreamProvider).value ?? const <BusItem>[];
    final routes = ref.watch(routesStreamProvider).value ?? const <RouteItem>[];
    final schedules =
        ref.watch(schedulesStreamProvider).value ?? const <ScheduleItem>[];
    final activeTrip = ref.watch(driverActiveTripProvider).value;

    final assignedBus =
        buses.where((b) => b.assignedDriverId == user?.uid).firstOrNull ??
        buses.firstOrNull;
    final assignedRoute =
        routes.where((r) => r.id == assignedBus?.currentRouteId).firstOrNull ??
        routes.firstOrNull;
    final mySchedules = schedules
        .where((s) => s.driverId == user?.uid || s.busId == assignedBus?.id)
        .toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 108),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.asset(
                            'assets/images/bus_3d_card.jpg',
                            width: 48,
                            height: 48,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => const SizedBox.shrink(),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          assignedBus != null
                              ? 'Bus ${assignedBus.busCode}'
                              : 'No Bus Assigned',
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                      ],
                    ),
                    BusStatusChip(
                      status: activeTrip != null
                          ? BusLiveStatus.running
                          : BusLiveStatus.notStarted,
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                if (assignedBus != null)
                  Text(
                    '${assignedBus.plateNumber} · ${assignedBus.model} · ${assignedBus.capacity} seats',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                const Divider(height: 24),
                Row(
                  children: [
                    const Icon(
                      Icons.route_rounded,
                      color: AppColors.primaryLight,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        assignedRoute != null
                            ? 'Route ${assignedRoute.code} · ${assignedRoute.name}'
                            : 'No route assigned today',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (activeTrip == null)
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.running,
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(58),
                    ),
                    onPressed:
                        (_starting ||
                            assignedBus == null ||
                            assignedRoute == null)
                        ? null
                        : () => _handleStartTrip(
                            bus: assignedBus,
                            route: assignedRoute,
                            scheduleId: mySchedules.firstOrNull?.id,
                          ),
                    icon: const Icon(Icons.play_arrow_rounded, size: 28),
                    label: Text(
                      _starting ? 'Starting Trip...' : 'START TRIP',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  )
                else
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      FilledButton.icon(
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(54),
                        ),
                        onPressed: widget.onTripStarted,
                        icon: const Icon(Icons.navigation_rounded),
                        label: const Text('OPEN LIVE TRIP SCREEN'),
                      ),
                      const SizedBox(height: 10),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.offline,
                          minimumSize: const Size.fromHeight(48),
                        ),
                        onPressed: () => _handleEndTrip(activeTrip.id),
                        icon: const Icon(Icons.stop_circle_outlined),
                        label: const Text('END TRIP'),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: ListTile(
            leading: const Icon(Icons.battery_saver_rounded),
            title: const Text(
              'GPS & Battery Optimization Check',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: const Text(
              'Ensure "Always" location and background execution are enabled.',
            ),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const DriverPermissionWizard(),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          "Today's Scheduled Trips",
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        if (mySchedules.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text('No recurring schedules assigned for today.'),
            ),
          )
        else
          ...mySchedules.map(
            (sc) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Card(
                child: ListTile(
                  leading: const Icon(Icons.schedule_rounded),
                  title: Text('${sc.startTime} – ${sc.endTime}'),
                  subtitle: Text(
                    routes
                            .where((r) => r.id == sc.routeId)
                            .map((r) => 'Route ${r.code} · ${r.name}')
                            .firstOrNull ??
                        sc.routeId,
                  ),
                  trailing: Chip(
                    label: Text(sc.isActive ? 'Scheduled' : 'Paused'),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Future<void> _handleStartTrip({
    required BusItem bus,
    required RouteItem route,
    String? scheduleId,
  }) async {
    setState(() => _starting = true);
    try {
      final pt = await ref.read(currentGeoPointFetcherProvider)();

      await ref
          .read(driverRepositoryProvider)
          .startTrip(
            scheduleId: scheduleId,
            busId: bus.id,
            routeId: route.id,
            lat: pt?.lat,
            lng: pt?.lng,
          );
      widget.onTripStarted?.call();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(extractApiError(e))));
      }
    } finally {
      if (mounted) setState(() => _starting = false);
    }
  }

  Future<void> _handleEndTrip(String tripId) async {
    await ref.read(driverLocationControllerProvider).stopBroadcasting();
    await ref.read(driverRepositoryProvider).endTrip(tripId);
  }
}
