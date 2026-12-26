import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bustrack/core/theme/app_theme.dart';
import 'package:bustrack/core/widgets/floating_nav_bar.dart';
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
      extendBody: true,
      appBar: AppBar(
        title: Row(
          children: [
            ClipOval(
              child: Image.asset(
                'assets/images/bussync_icon_full.png',
                width: 38,
                height: 38,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: AppColors.busAmber,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.directions_bus_rounded,
                    size: 19,
                    color: AppColors.primaryLight,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n?.appTitle ?? 'BusSync',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 17,
                  ),
                ),
                Text(
                  l10n?.appSubtitle ?? 'Find a bus or ride along',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 6),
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
      bottomNavigationBar: FloatingTransitNavBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (i) => setState(() => _tabIndex = i),
        destinations: const [
          FloatingNavDestination(
            icon: Icons.location_on_outlined,
            selectedIcon: Icons.location_on_rounded,
            label: 'Map',
          ),
          FloatingNavDestination(
            icon: Icons.alt_route_rounded,
            selectedIcon: Icons.alt_route_rounded,
            label: 'Routes',
          ),
          FloatingNavDestination(
            icon: Icons.notifications_outlined,
            selectedIcon: Icons.notifications_rounded,
            label: 'Alerts',
          ),
          FloatingNavDestination(
            icon: Icons.person_outline_rounded,
            selectedIcon: Icons.person_rounded,
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
