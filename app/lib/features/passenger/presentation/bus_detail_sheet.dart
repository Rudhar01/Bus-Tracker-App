import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:bustrack/core/network/api_client.dart';
import 'package:bustrack/core/theme/app_theme.dart';
import 'package:bustrack/core/utils/polyline_codec.dart';
import 'package:bustrack/core/widgets/status_views.dart';
import 'package:bustrack/features/auth/presentation/auth_providers.dart';
import 'package:bustrack/features/passenger/presentation/passenger_providers.dart';
import 'package:bustrack/features/shared/domain/transit_models.dart';

/// Detailed bus telemetry card + dynamic "Route stops" timeline adapted from
/// the Transit Live reference UI.
class BusDetailPanel extends ConsumerStatefulWidget {
  const BusDetailPanel({
    super.key,
    required this.bus,
    required this.route,
    required this.orderedStops,
    required this.live,
    this.driver,
  });

  final BusItem bus;
  final RouteItem? route;
  final List<StopItem> orderedStops;
  final LiveBusLocation? live;
  final DriverItem? driver;

  @override
  ConsumerState<BusDetailPanel> createState() => _BusDetailPanelState();
}

class _BusDetailPanelState extends ConsumerState<BusDetailPanel> {
  String? _selectedStopId;
  int? _backendEtaMinutes;
  bool _subscribing = false;

  @override
  void didUpdateWidget(covariant BusDetailPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.bus.id != widget.bus.id) {
      _selectedStopId =
          widget.live?.nextStopId ?? widget.orderedStops.firstOrNull?.id;
      _backendEtaMinutes = null;
      _refreshBackendEta();
    }
  }

  Future<void> _refreshBackendEta() async {
    final targetStopId = _selectedStopId ?? widget.live?.nextStopId;
    if (targetStopId == null || widget.live == null) return;
    try {
      final res = await ref
          .read(passengerRepositoryProvider)
          .fetchEta(busId: widget.bus.id, stopId: targetStopId);
      if (mounted) {
        setState(() {
          _backendEtaMinutes = (res['minutes'] as num?)?.toInt();
        });
      }
    } catch (_) {
      // Local fallback already renders smoothly.
    }
  }

  @override
  Widget build(BuildContext context) {
    final useMiles = ref.watch(useMilesProvider);
    final user = ref.watch(currentUserProvider).value;
    final live = widget.live;
    final status = deriveBusLiveStatus(live, widget.bus.status);
    final stops = widget.orderedStops;

    // Determine next stop index in route order
    int nextIndex = stops.indexWhere((s) => s.id == live?.nextStopId);
    if (nextIndex < 0 && live != null && stops.isNotEmpty) {
      // Fallback: closest stop ahead
      var bestIdx = 0;
      var bestDist = double.infinity;
      for (var i = 0; i < stops.length; i++) {
        final d = haversineMeters(
          live.lat,
          live.lng,
          stops[i].lat,
          stops[i].lng,
        );
        if (d < bestDist) {
          bestDist = d;
          bestIdx = i;
        }
      }
      nextIndex = bestIdx;
    }
    if (nextIndex < 0) nextIndex = 0;

    final nextStop = stops.isNotEmpty ? stops[nextIndex] : null;
    final prevStop = nextIndex > 0 ? stops[nextIndex - 1] : null;
    final destinationStop = stops.isNotEmpty ? stops.last : null;

    final distToNext = (live != null && nextStop != null)
        ? haversineMeters(live.lat, live.lng, nextStop.lat, nextStop.lng)
        : 0.0;
    final distFromPrev = (live != null && prevStop != null)
        ? haversineMeters(live.lat, live.lng, prevStop.lat, prevStop.lng)
        : 0.0;

    final speedMps = (live != null && live.speed > 1.5) ? live.speed : 7.8;
    final localEtaMin = nextStop != null
        ? (distToNext / speedMps / 60.0).ceil().clamp(1, 99)
        : 0;
    final displayEtaMin = _backendEtaMinutes ?? localEtaMin;

    final isFavRoute =
        widget.route != null &&
        (user?.favorites.routes.contains(widget.route!.id) ?? false);

    final lastUpdatedText = (live != null && live.ts > 0)
        ? TimeOfDay.fromDateTime(DateTime.fromMillisecondsSinceEpoch(live.ts))
              .format(context)
        : '--:--';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.route != null
                                ? 'Route ${widget.route!.code} · ${widget.route!.name}'
                                : 'Unassigned Route',
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Bus ${widget.bus.busCode}',
                            style: Theme.of(context).textTheme.headlineMedium
                                ?.copyWith(fontWeight: FontWeight.w900),
                          ),
                        ],
                      ),
                    ),
                    if (widget.route != null)
                      IconButton(
                        tooltip: 'Favorite route',
                        onPressed: () async {
                          final favs = user?.favorites;
                          if (favs == null) return;
                          final updated = List<String>.from(favs.routes);
                          if (isFavRoute) {
                            updated.remove(widget.route!.id);
                          } else {
                            updated.add(widget.route!.id);
                          }
                          await ref
                              .read(authRepositoryProvider)
                              .updateProfile(
                                favorites: favs.copyWith(routes: updated),
                              );
                          ref.invalidate(currentUserProvider);
                        },
                        icon: Icon(
                          isFavRoute
                              ? Icons.star_rounded
                              : Icons.star_border_rounded,
                          color: isFavRoute ? AppColors.busAmber : null,
                        ),
                      ),
                    BusStatusChip(status: status),
                  ],
                ),
                const SizedBox(height: 14),
                _TelemetryGrid(
                  items: [
                    (
                      'Status',
                      status == BusLiveStatus.running ? 'Moving' : status.name,
                    ),
                    (
                      'Speed',
                      live != null
                          ? '${(live.speed * 3.6).toStringAsFixed(0)} km/h'
                          : '0 km/h',
                    ),
                    (
                      'Next stop',
                      nextStop != null
                          ? '${nextStop.name} · $displayEtaMin min'
                          : 'N/A',
                    ),
                    (
                      'To next stop',
                      nextStop != null
                          ? formatDistance(distToNext, useMiles: useMiles)
                          : '—',
                    ),
                    (
                      'From previous stop',
                      prevStop != null
                          ? formatDistance(distFromPrev, useMiles: useMiles)
                          : 'Origin',
                    ),
                    ('Heading to', destinationStop?.name ?? 'Terminal'),
                    ('Occupancy', _occupancyLabel(live?.occupancy ?? 'low')),
                    ('Position as of', lastUpdatedText),
                  ],
                ),
                if (widget.driver != null) ...[
                  const Divider(height: 22),
                  Row(
                    children: [
                      const CircleAvatar(
                        radius: 16,
                        child: Icon(Icons.person_rounded, size: 18),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Driver: ${widget.driver!.name}',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                      if (widget.driver!.phone != null &&
                          widget.driver!.phone!.isNotEmpty)
                        OutlinedButton.icon(
                          onPressed: () async {
                            final uri = Uri(
                              scheme: 'tel',
                              path: widget.driver!.phone,
                            );
                            await launchUrl(uri);
                          },
                          icon: const Icon(Icons.call_rounded, size: 16),
                          label: const Text('Call'),
                        ),
                    ],
                  ),
                ],
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed:
                      (_subscribing || widget.route == null || stops.isEmpty)
                      ? null
                      : () => _openSubscribeDialog(context, stops),
                  icon: const Icon(Icons.notifications_active_outlined),
                  label: Text(
                    _subscribing ? 'Subscribing...' : 'Subscribe to Stop Alert',
                  ),
                ),
              ],
            ),
          ),
        ),
        if (stops.isNotEmpty) ...[
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Route stops',
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  Text(
                    'Heading to ${destinationStop?.name ?? 'Terminal'}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 14),
                  ...List.generate(stops.length, (i) {
                    final stop = stops[i];
                    final isPassed = i < nextIndex;
                    final isNext = i == nextIndex;
                    final distStop = live != null
                        ? haversineMeters(
                            live.lat,
                            live.lng,
                            stop.lat,
                            stop.lng,
                          )
                        : 0.0;
                    final stopEta = (distStop / speedMps / 60.0).ceil().clamp(
                      1,
                      99,
                    );

                    return Column(
                      children: [
                        if (isNext && live != null)
                          Container(
                            margin: const EdgeInsets.symmetric(vertical: 6),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.busAmber.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: AppColors.busAmber.withValues(
                                  alpha: 0.45,
                                ),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.directions_bus_rounded,
                                  size: 16,
                                  color: Color(0xFF92400E),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Bus ${widget.bus.busCode} is here',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 12.5,
                                    color: Color(0xFF92400E),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        InkWell(
                          onTap: () {
                            setState(() {
                              _selectedStopId = stop.id;
                              _backendEtaMinutes = null;
                            });
                            _refreshBackendEta();
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Row(
                              children: [
                                Container(
                                  width: 14,
                                  height: 14,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: isNext
                                        ? Theme.of(context).colorScheme.primary
                                        : (isPassed
                                              ? AppColors.notStarted
                                              : Colors.transparent),
                                    border: Border.all(
                                      color: isNext
                                          ? Theme.of(context)
                                                .colorScheme
                                                .primary
                                          : AppColors.notStarted,
                                      width: 2,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        stop.name,
                                        style: TextStyle(
                                          fontWeight: isNext
                                              ? FontWeight.w800
                                              : FontWeight.w600,
                                          color: isPassed
                                              ? Theme.of(context)
                                                    .colorScheme
                                                    .onSurfaceVariant
                                              : null,
                                        ),
                                      ),
                                      Text(
                                        isPassed ? 'Passed' : 'Scheduled stop',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                                if (isNext) ...[
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .primary,
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      'Next',
                                      style: TextStyle(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .onPrimary,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                ],
                                if (!isPassed)
                                  Text(
                                    '$stopEta min',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    );
                  }),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  String _occupancyLabel(String level) {
    return switch (level) {
      'low' => 'Seats available',
      'medium' => 'Moderate crowd',
      'high' => 'Standing room',
      'full' => 'Bus full',
      _ => 'Seats available',
    };
  }

  Future<void> _openSubscribeDialog(
    BuildContext context,
    List<StopItem> stops,
  ) async {
    String stopId = _selectedStopId ?? stops.first.id;
    double minutesBefore = 5;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text('Alert for Route ${widget.route!.code}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: stopId,
                decoration: const InputDecoration(labelText: 'Notify at Stop'),
                items: stops
                    .map(
                      (s) => DropdownMenuItem(value: s.id, child: Text(s.name)),
                    )
                    .toList(),
                onChanged: (v) => setLocal(() => stopId = v ?? stopId),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Text('Alert:'),
                  Expanded(
                    child: Slider(
                      value: minutesBefore,
                      min: 2,
                      max: 20,
                      divisions: 18,
                      label: '${minutesBefore.round()} min before',
                      onChanged: (v) => setLocal(() => minutesBefore = v),
                    ),
                  ),
                  Text('${minutesBefore.round()} min'),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                Navigator.pop(ctx);
                setState(() => _subscribing = true);
                try {
                  await ref
                      .read(passengerRepositoryProvider)
                      .createSubscription(
                        routeId: widget.route!.id,
                        stopId: stopId,
                        minutesBefore: minutesBefore.round(),
                      );
                  ref.invalidate(subscriptionsProvider);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Subscribed! You will receive push alerts.',
                        ),
                      ),
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(SnackBar(content: Text(extractApiError(e))));
                  }
                } finally {
                  if (mounted) setState(() => _subscribing = false);
                }
              },
              child: const Text('Subscribe'),
            ),
          ],
        ),
      ),
    );
  }
}

class _TelemetryGrid extends StatelessWidget {
  const _TelemetryGrid({required this.items});

  final List<(String, String)> items;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 16,
      runSpacing: 10,
      children: items
          .map(
            (item) => SizedBox(
              width: 145,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.$1,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    item.$2,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13.5,
                    ),
                  ),
                ],
              ),
            ),
          )
          .toList(),
    );
  }
}
