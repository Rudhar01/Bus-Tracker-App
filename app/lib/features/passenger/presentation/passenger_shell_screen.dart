import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bustrack/core/theme/app_theme.dart';
import 'package:bustrack/core/widgets/status_views.dart';
import 'package:bustrack/features/auth/presentation/auth_providers.dart';
import 'package:bustrack/features/passenger/presentation/passenger_alerts_screen.dart';
import 'package:bustrack/features/passenger/presentation/passenger_home_screen.dart';
import 'package:bustrack/features/passenger/presentation/passenger_providers.dart';
import 'package:bustrack/features/passenger/presentation/passenger_routes_screen.dart';
import 'package:bustrack/features/passenger/presentation/passenger_settings_screen.dart';
import 'package:bustrack/l10n/app_localizations.dart';

class PassengerShellScreen extends ConsumerStatefulWidget {
  const PassengerShellScreen({super.key});

  @override
  ConsumerState<PassengerShellScreen> createState() =>
      _PassengerShellScreenState();
}

class _PassengerShellScreenState extends ConsumerState<PassengerShellScreen> {
  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    final isOffline = ref.watch(isOfflineProvider).value ?? false;
    final l10n = AppLocalizations.of(context);
    final now = TimeOfDay.now().format(context);

    final body = switch (_tabIndex) {
      1 => const PassengerRoutesAndNearbyView(),
      2 => const PassengerAlertsAndHistoryView(),
      3 => const PassengerSettingsAndFeedbackView(),
      _ => const PassengerHomeView(),
    };

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: AppColors.busAmber,
                borderRadius: BorderRadius.circular(9),
              ),
              child: const Icon(
                Icons.directions_bus_rounded,
                size: 20,
                color: Color(0xFF0F172A),
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n?.appTitle ?? 'BusTrack',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 17,
                  ),
                ),
                Text(
                  l10n?.appSubtitle ?? 'Find a bus or ride along',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: LivePulsePill(
              label: isOffline
                  ? (l10n?.offline ?? 'Offline')
                  : '${l10n?.liveStatus ?? 'Live'} · $now',
              isOffline: isOffline,
            ),
          ),
          IconButton(
            tooltip: l10n?.signOut ?? 'Sign out',
            onPressed: () => ref.read(authRepositoryProvider).signOut(),
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      body: body,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (i) => setState(() => _tabIndex = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.map_outlined),
            selectedIcon: Icon(Icons.map_rounded),
            label: 'Live Map',
          ),
          NavigationDestination(
            icon: Icon(Icons.route_outlined),
            selectedIcon: Icon(Icons.route_rounded),
            label: 'Routes',
          ),
          NavigationDestination(
            icon: Icon(Icons.notifications_outlined),
            selectedIcon: Icon(Icons.notifications_rounded),
            label: 'Alerts',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
