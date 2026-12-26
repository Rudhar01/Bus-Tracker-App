import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import 'package:bustrack/core/map/transit_map_factory.dart';
import 'package:bustrack/core/map/transit_map_view.dart';
import 'package:bustrack/core/network/api_client.dart';
import 'package:bustrack/core/theme/app_theme.dart';
import 'package:bustrack/core/utils/polyline_codec.dart';
import 'package:bustrack/core/widgets/status_views.dart';
import 'package:bustrack/features/admin/presentation/admin_providers.dart';
import 'package:bustrack/features/driver/presentation/driver_providers.dart';
import 'package:bustrack/features/shared/domain/transit_models.dart';

class DriverLiveTripView extends ConsumerStatefulWidget {
  const DriverLiveTripView({super.key});

  @override
  ConsumerState<DriverLiveTripView> createState() => _DriverLiveTripViewState();
}

class _DriverLiveTripViewState extends ConsumerState<DriverLiveTripView> {
  String? _broadcastingTripId;
  Position? _lastPos;
  int _bufferedPoints = 0;
  int _passengerCount = 12;
  String _occupancy = 'low';

  @override
  Widget build(BuildContext context) {
    final config = ref.watch(appConfigProvider);
    final activeTripAsync = ref.watch(driverActiveTripProvider);
    final routes = ref.watch(routesStreamProvider).value ?? const <RouteItem>[];
    final stops = ref.watch(stopsStreamProvider).value ?? const <StopItem>[];
    final stopMap = {for (final s in stops) s.id: s};

    return activeTripAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => AppErrorState(message: extractApiError(e)),
      data: (trip) {
        if (trip == null) {
          if (_broadcastingTripId != null) {
            _broadcastingTripId = null;
            ref.read(driverLocationControllerProvider).stopBroadcasting();
          }
          return const AppEmptyState(
            icon: Icons.directions_bus_outlined,
            title: 'No Active Trip',
            subtitle: 'Go to the Today tab and press START TRIP to begin broadcasting.',
          );
        }

        final route = routes.where((r) => r.id == trip.routeId).firstOrNull;
        final orderedStops = (route?.stopIds ?? const <String>[])
            .map((id) => stopMap[id])
            .whereType<StopItem>()
            .toList();

        if (_broadcastingTripId != trip.id) {
          _broadcastingTripId = trip.id;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            ref
                .read(driverLocationControllerProvider)
                .startBroadcasting(
                  trip: trip,
                  orderedStops: orderedStops,
                  getOccupancy: () => _occupancy,
                  onTick: (pos, buffered, _) {
                    if (!mounted) return;
                    setState(() {
                      _lastPos = pos;
                      _bufferedPoints = buffered;
                    });
                  },
                );
          });
        }

        final arrivedIds = trip.stopArrivals.map((a) => a.stopId).toSet();
        final nextStop =
            orderedStops.where((s) => !arrivedIds.contains(s.id)).firstOrNull ??
            orderedStops.lastOrNull;

        final busCenter = _lastPos != null
            ? GeoPoint(_lastPos!.latitude, _lastPos!.longitude)
            : (nextStop != null
                  ? GeoPoint(nextStop.lat, nextStop.lng)
                  : const GeoPoint(30.7333, 76.7794));

        final distToNext = nextStop == null
            ? 0.0
            : haversineMeters(
                busCenter.lat,
                busCenter.lng,
                nextStop.lat,
                nextStop.lng,
              );
        final speedMps = (_lastPos != null && _lastPos!.speed > 1.5)
            ? _lastPos!.speed
            : 7.8;
        final etaMinutes = (distToNext / speedMps / 60.0).ceil();

        final polyPoints = (route != null && route.polyline.isNotEmpty)
            ? decodePolyline(route.polyline)
            : orderedStops.map((s) => GeoPoint(s.lat, s.lng)).toList();

        return Column(
          children: [
            if (_bufferedPoints > 0)
              OfflineBanner(
                message:
                    'Poor network: $_bufferedPoints GPS points buffered locally (auto-flushing on reconnect).',
              ),
            Expanded(
              child: TransitMapFactory.build(
                provider: config.mapProvider,
                center: busCenter,
                zoom: 14.5,
                polylines: [
                  if (polyPoints.length >= 2)
                    MapRoutePolyline(
                      routeId: trip.routeId,
                      points: polyPoints,
                      color: AppColors.primaryLight,
                    ),
                ],
                stops: orderedStops
                    .map(
                      (s) => MapStopMarker(
                        stopId: s.id,
                        name: s.name,
                        position: GeoPoint(s.lat, s.lng),
                        isNextStop: nextStop?.id == s.id,
                        isPassed: arrivedIds.contains(s.id),
                      ),
                    )
                    .toList(),
                buses: [
                  MapBusMarker(
                    busId: trip.busId,
                    label: 'You',
                    position: busCenter,
                    headingDegrees: _lastPos?.heading ?? 0,
                    isSelected: true,
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 102),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                border: Border(
                  top: BorderSide(
                    color: Theme.of(context).colorScheme.outlineVariant,
                  ),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              nextStop != null
                                  ? 'Next Stop: ${nextStop.name}'
                                  : 'All stops completed',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 16,
                              ),
                            ),
                            if (nextStop != null)
                              Text(
                                '${formatDistance(distToNext)} · ETA ~$etaMinutes min (50m geofence active)',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                          ],
                        ),
                      ),
                      if (nextStop != null)
                        FilledButton.tonal(
                          onPressed: () async {
                            await ref
                                .read(driverRepositoryProvider)
                                .arriveStop(
                                  trip.id,
                                  stopId: nextStop.id,
                                  manualOverride: true,
                                );
                          },
                          child: const Text('Arrived'),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                   Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    alignment: WrapAlignment.spaceBetween,
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            'Passengers:',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                          IconButton(
                            onPressed: () => setState(() {
                              if (_passengerCount > 0) _passengerCount--;
                              _occupancy = _deriveOccupancy(_passengerCount);
                            }),
                            icon: const Icon(Icons.remove_circle_outline),
                          ),
                          Text(
                            '$_passengerCount',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                            ),
                          ),
                          IconButton(
                            onPressed: () => setState(() {
                              _passengerCount++;
                              _occupancy = _deriveOccupancy(_passengerCount);
                            }),
                            icon: const Icon(Icons.add_circle_outline),
                          ),
                        ],
                      ),
                      SegmentedButton<String>(
                        segments: const [
                          ButtonSegment(value: 'low', label: Text('Low')),
                          ButtonSegment(value: 'medium', label: Text('Med')),
                          ButtonSegment(value: 'high', label: Text('Full')),
                        ],
                        selected: {_occupancy == 'full' ? 'high' : _occupancy},
                        onSelectionChanged: (sel) =>
                            setState(() => _occupancy = sel.first),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.offline,
                    ),
                    onPressed: () async {
                      await ref
                          .read(driverLocationControllerProvider)
                          .stopBroadcasting();
                      await ref.read(driverRepositoryProvider).endTrip(trip.id);
                    },
                    icon: const Icon(Icons.stop_rounded),
                    label: const Text('End Trip'),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  String _deriveOccupancy(int count) {
    if (count >= 40) return 'high';
    if (count >= 22) return 'medium';
    return 'low';
  }
}
