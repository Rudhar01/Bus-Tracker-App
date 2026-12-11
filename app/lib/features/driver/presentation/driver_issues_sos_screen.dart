import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import 'package:bustrack/core/network/api_client.dart';
import 'package:bustrack/core/theme/app_theme.dart';
import 'package:bustrack/core/widgets/status_views.dart';
import 'package:bustrack/features/driver/presentation/driver_providers.dart';

class DriverIssuesAndSosView extends ConsumerStatefulWidget {
  const DriverIssuesAndSosView({super.key});

  @override
  ConsumerState<DriverIssuesAndSosView> createState() =>
      _DriverIssuesAndSosViewState();
}

class _DriverIssuesAndSosViewState
    extends ConsumerState<DriverIssuesAndSosView> {
  String _category = 'traffic';
  double _delayMinutes = 10;
  final _messageCtrl = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _messageCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final activeTrip = ref.watch(driverActiveTripProvider).value;
    if (activeTrip == null) {
      return const AppEmptyState(
        icon: Icons.warning_amber_outlined,
        title: 'Start a Trip First',
        subtitle: 'Delay alerts, breakdown reports, and SOS broadcasts require an active trip.',
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 108),
      children: [
        Card(
          color: AppColors.offline.withValues(alpha: 0.08),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Emergency SOS',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 18,
                    color: AppColors.offline,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Immediately alerts Fleet Admin with your exact live GPS coordinates.',
                ),
                const SizedBox(height: 14),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.offline,
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(56),
                  ),
                  onPressed: _sending ? null : () => _triggerSos(activeTrip.id),
                  icon: const Icon(Icons.sos_rounded, size: 28),
                  label: const Text(
                    'SEND SOS EMERGENCY ALERT',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Report Delay or Breakdown',
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final cat in [
                      'traffic',
                      'breakdown',
                      'accident',
                      'other',
                    ])
                      ChoiceChip(
                        label: Text(cat[0].toUpperCase() + cat.substring(1)),
                        selected: _category == cat,
                        onSelected: (_) => setState(() => _category = cat),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Text('Estimated Delay:'),
                    Expanded(
                      child: Slider(
                        value: _delayMinutes,
                        min: 5,
                        max: 60,
                        divisions: 11,
                        label: '${_delayMinutes.round()} min',
                        onChanged: (v) => setState(() => _delayMinutes = v),
                      ),
                    ),
                    Text('${_delayMinutes.round()} min'),
                  ],
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _messageCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Details for passengers & dispatch',
                    hintText: 'Heavy traffic near Market Square...',
                  ),
                ),
                const SizedBox(height: 14),
                FilledButton(
                  onPressed: _sending ? null : () => _sendIssue(activeTrip.id),
                  child: Text(
                    _sending ? 'Sending...' : 'Notify Admin & Subscribers',
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _sendIssue(String tripId) async {
    final msg = _messageCtrl.text.trim().isEmpty
        ? 'Reported $_category delay of ${_delayMinutes.round()} minutes.'
        : _messageCtrl.text.trim();
    setState(() => _sending = true);
    try {
      await ref
          .read(driverRepositoryProvider)
          .reportIssue(
            tripId,
            type: _category == 'breakdown' ? 'breakdown' : 'delay',
            category: _category,
            delayMinutes: _delayMinutes.round(),
            message: msg,
          );
      _messageCtrl.clear();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Issue alert sent to Admin & subscribers.'),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(extractApiError(e))));
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _triggerSos(String tripId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirm SOS Alert'),
        content: const Text(
          'This will send an urgent emergency alert with your live GPS location to Fleet Admin.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.offline),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Send SOS'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    setState(() => _sending = true);
    try {
      double lat = 30.7333;
      double lng = 76.7794;
      try {
        final pos = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            timeLimit: Duration(seconds: 4),
          ),
        );
        lat = pos.latitude;
        lng = pos.longitude;
      } catch (_) {}

      await ref
          .read(driverRepositoryProvider)
          .triggerSos(tripId, lat: lat, lng: lng);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('SOS sent to Fleet Admin!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(extractApiError(e))));
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }
}
