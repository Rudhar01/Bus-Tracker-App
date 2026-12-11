import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bustrack/core/widgets/floating_nav_bar.dart';
import 'package:bustrack/core/widgets/status_views.dart';
import 'package:bustrack/features/auth/presentation/auth_providers.dart';
import 'package:bustrack/features/driver/presentation/driver_issues_sos_screen.dart';
import 'package:bustrack/features/driver/presentation/driver_live_trip_screen.dart';
import 'package:bustrack/features/driver/presentation/driver_providers.dart';
import 'package:bustrack/features/driver/presentation/driver_today_screen.dart';

class DriverShellScreen extends ConsumerStatefulWidget {
  const DriverShellScreen({super.key});

  @override
  ConsumerState<DriverShellScreen> createState() => _DriverShellScreenState();
}

class _DriverShellScreenState extends ConsumerState<DriverShellScreen> {
  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    final activeTrip = ref.watch(driverActiveTripProvider).value;

    final body = switch (_tabIndex) {
      1 => const DriverLiveTripView(),
      2 => const DriverIssuesAndSosView(),
      _ => DriverTodayView(onTripStarted: () => setState(() => _tabIndex = 1)),
    };

    return Scaffold(
      extendBody: true,
      appBar: AppBar(
        title: const Text(
          'BusTrack Driver',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 6),
            child: LivePulsePill(
              label: activeTrip != null ? 'Broadcasting' : 'Standby',
              isOffline: activeTrip == null,
            ),
          ),
          IconButton(
            tooltip: 'Sign out',
            onPressed: () => ref.read(authRepositoryProvider).signOut(),
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      body: body,
      bottomNavigationBar: FloatingTransitNavBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (i) => setState(() => _tabIndex = i),
        destinations: const [
          FloatingNavDestination(
            icon: Icons.today_outlined,
            selectedIcon: Icons.today_rounded,
            label: 'Today',
          ),
          FloatingNavDestination(
            icon: Icons.navigation_outlined,
            selectedIcon: Icons.navigation_rounded,
            label: 'Live Trip',
          ),
          FloatingNavDestination(
            icon: Icons.warning_amber_outlined,
            selectedIcon: Icons.warning_amber_rounded,
            label: 'SOS',
          ),
        ],
      ),
    );
  }
}
