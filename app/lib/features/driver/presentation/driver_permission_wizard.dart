import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';

import 'package:bustrack/core/theme/app_theme.dart';

/// Step-by-step Driver permission & battery optimization guidance dialog/sheet.
class DriverPermissionWizard extends StatefulWidget {
  const DriverPermissionWizard({super.key});

  @override
  State<DriverPermissionWizard> createState() => _DriverPermissionWizardState();
}

class _DriverPermissionWizardState extends State<DriverPermissionWizard> {
  bool _gpsOn = false;
  bool _alwaysLocation = false;
  bool _batteryExempt = false;
  bool _notifications = false;
  bool _checking = true;

  @override
  void initState() {
    super.initState();
    _refreshStatuses();
  }

  Future<void> _refreshStatuses() async {
    setState(() => _checking = true);
    if (kIsWeb) {
      final perm = await Geolocator.checkPermission();
      if (!mounted) return;
      setState(() {
        _gpsOn = true;
        _alwaysLocation =
            perm == LocationPermission.always ||
            perm == LocationPermission.whileInUse;
        _batteryExempt = true;
        _notifications = true;
        _checking = false;
      });
      return;
    }

    final gps = await Geolocator.isLocationServiceEnabled();
    final locAlways = await Permission.locationAlways.isGranted;
    final battery = await Permission.ignoreBatteryOptimizations.isGranted;
    final notif = await Permission.notification.isGranted;
    if (!mounted) return;
    setState(() {
      _gpsOn = gps;
      _alwaysLocation = locAlways;
      _batteryExempt = battery;
      _notifications = notif;
      _checking = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Driver GPS & Battery Setup')),
      body: RefreshIndicator(
        onRefresh: _refreshStatuses,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Complete all 4 steps so BusTrack keeps broadcasting accurate bus GPS when your screen is locked or the app is in the background.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (_checking)
              const LinearProgressIndicator()
            else ...[
              _StepTile(
                step: 1,
                title: 'Enable Device GPS / Location',
                subtitle:
                    'High-accuracy location services must be switched on.',
                done: _gpsOn,
                buttonLabel: 'Open Location Settings',
                onPressed: () async {
                  await Geolocator.openLocationSettings();
                  await _refreshStatuses();
                },
              ),
              const SizedBox(height: 12),
              _StepTile(
                step: 2,
                title: 'Allow Location "All the Time"',
                subtitle: 'Required so passengers see your bus while you navigate or lock the phone.',
                done: _alwaysLocation,
                buttonLabel: 'Grant Always Access',
                onPressed: () async {
                  await Permission.locationWhenInUse.request();
                  await Permission.locationAlways.request();
                  await _refreshStatuses();
                },
              ),
              const SizedBox(height: 12),
              _StepTile(
                step: 3,
                title: 'Disable Battery Optimization',
                subtitle: 'Prevents Android from pausing background GPS updates mid-route.',
                done: _batteryExempt,
                buttonLabel: 'Exempt BusTrack',
                onPressed: () async {
                  await Permission.ignoreBatteryOptimizations.request();
                  await _refreshStatuses();
                },
              ),
              const SizedBox(height: 12),
              _StepTile(
                step: 4,
                title: 'Allow Persistent Foreground Notification',
                subtitle: 'Shows the active trip broadcast status in your status bar.',
                done: _notifications,
                buttonLabel: 'Enable Notifications',
                onPressed: () async {
                  await Permission.notification.request();
                  await _refreshStatuses();
                },
              ),
            ],
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: openAppSettings,
              icon: const Icon(Icons.settings_outlined),
              label: const Text('Open App System Settings'),
            ),
          ],
        ),
      ),
    );
  }
}

class _StepTile extends StatelessWidget {
  const _StepTile({
    required this.step,
    required this.title,
    required this.subtitle,
    required this.done,
    required this.buttonLabel,
    required this.onPressed,
  });

  final int step;
  final String title;
  final String subtitle;
  final bool done;
  final String buttonLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 14,
                  backgroundColor: done
                      ? AppColors.running
                      : Theme.of(context).colorScheme.primary,
                  child: done
                      ? const Icon(Icons.check, size: 16, color: Colors.white)
                      : Text(
                          '$step',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                          ),
                        ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(subtitle),
            if (!done) ...[
              const SizedBox(height: 12),
              FilledButton.tonal(
                onPressed: onPressed,
                child: Text(buttonLabel),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
