import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bustrack/core/widgets/floating_nav_bar.dart';
import 'package:bustrack/core/widgets/status_views.dart';
import 'package:bustrack/features/admin/presentation/admin_analytics_replay_screen.dart';
import 'package:bustrack/features/admin/presentation/admin_dashboard_screen.dart';
import 'package:bustrack/features/admin/presentation/buses_drivers_screens.dart';
import 'package:bustrack/features/admin/presentation/schedules_screen.dart';
import 'package:bustrack/features/admin/presentation/stops_routes_screens.dart';
import 'package:bustrack/features/auth/presentation/auth_providers.dart';

class AdminShellScreen extends ConsumerStatefulWidget {
  const AdminShellScreen({super.key});

  @override
  ConsumerState<AdminShellScreen> createState() => _AdminShellScreenState();
}

class _AdminShellScreenState extends ConsumerState<AdminShellScreen> {
  int _index = 0;

  static const _destinations = [
    (icon: Icons.dashboard_rounded, label: 'Fleet'),
    (icon: Icons.directions_bus_rounded, label: 'CRUD'),
    (icon: Icons.alt_route_rounded, label: 'Routes'),
    (icon: Icons.schedule_rounded, label: 'Schedule'),
    (icon: Icons.analytics_rounded, label: 'Stats'),
  ];

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 840;

    final bodyView = switch (_index) {
      1 => const AdminBusesAndDriversView(),
      2 => const AdminRoutesAndStopsView(),
      3 => const AdminSchedulesView(),
      4 => const AdminAnalyticsAndReplayView(),
      _ => const AdminDashboardView(),
    };

    return Scaffold(
      extendBody: !isWide,
      appBar: AppBar(
        title: const Text(
          'BusTrack Admin',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
        actions: [
          const Padding(
            padding: EdgeInsets.only(right: 6),
            child: LivePulsePill(label: 'Fleet Live'),
          ),
          IconButton(
            tooltip: 'Sign out',
            onPressed: () => ref.read(authRepositoryProvider).signOut(),
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      body: Row(
        children: [
          if (isWide)
            NavigationRail(
              selectedIndex: _index,
              onDestinationSelected: (i) => setState(() => _index = i),
              labelType: NavigationRailLabelType.all,
              destinations: _destinations
                  .map(
                    (d) => NavigationRailDestination(
                      icon: Icon(d.icon),
                      label: Text(d.label),
                    ),
                  )
                  .toList(),
            ),
          Expanded(child: bodyView),
        ],
      ),
      bottomNavigationBar: isWide
          ? null
          : FloatingTransitNavBar(
              selectedIndex: _index,
              onDestinationSelected: (i) => setState(() => _index = i),
              destinations: _destinations
                  .map(
                    (d) => FloatingNavDestination(
                      icon: d.icon,
                      selectedIcon: d.icon,
                      label: d.label,
                    ),
                  )
                  .toList(),
            ),
    );
  }
}
