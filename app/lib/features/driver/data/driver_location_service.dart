import 'dart:async';
import 'dart:ui';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:geolocator/geolocator.dart';

import 'package:bustrack/core/map/transit_map_view.dart';
import 'package:bustrack/core/utils/polyline_codec.dart';
import 'package:bustrack/features/driver/data/driver_repository.dart';
import 'package:bustrack/features/driver/data/gps_offline_queue.dart';
import 'package:bustrack/features/shared/domain/transit_models.dart';
import 'package:bustrack/firebase_options.dart';

/// Top-level background entrypoint required by `flutter_background_service` on Android/iOS.
@pragma('vm:entry-point')
Future<void> onStartBackgroundService(ServiceInstance service) async {
  DartPluginRegistrant.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  String? busId;
  String? tripId;
  String? routeId;
  String occupancy = 'low';
  StreamSubscription<Position>? posSub;

  service.on('stopService').listen((_) async {
    await posSub?.cancel();
    await service.stopSelf();
  });

  service.on('updateOccupancy').listen((event) {
    if (event != null && event['occupancy'] != null) {
      occupancy = event['occupancy'].toString();
    }
  });

  service.on('startTracking').listen((event) async {
    if (event == null) return;
    busId = event['busId']?.toString();
    tripId = event['tripId']?.toString();
    routeId = event['routeId']?.toString();
    if (busId == null || tripId == null) return;

    await posSub?.cancel();
    posSub =
        Geolocator.getPositionStream(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
            distanceFilter: 5,
          ),
        ).listen((pos) async {
          final nowMs = DateTime.now().millisecondsSinceEpoch;
          try {
            final db = FirebaseDatabase.instanceFor(
              app: Firebase.app(),
              databaseURL: DefaultFirebaseOptions.databaseUrl,
            );
            await db.ref('live/$busId').update({
              'lat': pos.latitude,
              'lng': pos.longitude,
              'speed': pos.speed < 0 ? 0.0 : pos.speed,
              'heading': pos.heading < 0 ? 0.0 : pos.heading,
              'accuracy': pos.accuracy,
              'tripId': tripId,
              'routeId': routeId,
              'occupancy': occupancy,
              'status': 'running',
              'ts': nowMs,
            });
          } catch (_) {
            // Foreground controller queues offline points in SQLite for guaranteed replay.
          }
          service.invoke('positionUpdate', {
            'lat': pos.latitude,
            'lng': pos.longitude,
            'speed': pos.speed,
            'heading': pos.heading,
            'accuracy': pos.accuracy,
            'ts': nowMs,
          });
        });
  });
}

@pragma('vm:entry-point')
Future<bool> onIosBackground(ServiceInstance service) async {
  return true;
}

/// Manages live GPS broadcasting (3–5 s adaptive), offline SQLite buffering,
/// and 50 m geofence stop-arrival detection during an active driver trip.
class DriverLocationController {
  DriverLocationController({required this.repository, required this.queue});

  final DriverRepository repository;
  final GpsOfflineQueue queue;

  Timer? _tickTimer;
  StreamSubscription<List<ConnectivityResult>>? _connSub;
  DateTime _lastSendAt = DateTime.fromMillisecondsSinceEpoch(0);
  bool _isFlushing = false;
  bool _backgroundConfigured = false;

  Future<void> ensureBackgroundServiceInitialized() async {
    if (_backgroundConfigured || kIsWeb) return;
    if (defaultTargetPlatform != TargetPlatform.android &&
        defaultTargetPlatform != TargetPlatform.iOS) {
      return;
    }
    final service = FlutterBackgroundService();
    await service.configure(
      androidConfiguration: AndroidConfiguration(
        onStart: onStartBackgroundService,
        autoStart: false,
        isForegroundMode: true,
        initialNotificationTitle: 'BusTrack Driver Active',
        initialNotificationContent: 'Broadcasting live bus GPS telemetry',
        foregroundServiceTypes: [AndroidForegroundType.location],
      ),
      iosConfiguration: IosConfiguration(
        autoStart: false,
        onForeground: onStartBackgroundService,
        onBackground: onIosBackground,
      ),
    );
    _backgroundConfigured = true;
  }

  Future<void> startBroadcasting({
    required TripItem trip,
    required List<StopItem> orderedStops,
    required String Function() getOccupancy,
    required void Function(
      Position pos,
      int bufferedCount,
      TripItem? updatedTrip,
    )
    onTick,
  }) async {
    await stopBroadcasting();
    await ensureBackgroundServiceInitialized();

    if (!kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS)) {
      final service = FlutterBackgroundService();
      await service.startService();
      service.invoke('startTracking', {
        'busId': trip.busId,
        'tripId': trip.id,
        'routeId': trip.routeId,
      });
    }

    final visitedStops = trip.stopArrivals.map((a) => a.stopId).toSet();

    _connSub = Connectivity().onConnectivityChanged.listen((results) async {
      final online = results.any((r) => r != ConnectivityResult.none);
      if (online) {
        await flushBufferedPoints(trip.id);
      }
    });

    // Adaptive 3–5 s polling + geofence + offline buffering loop
    _tickTimer = Timer.periodic(const Duration(seconds: 3), (_) async {
      Position pos;
      try {
        pos = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
            timeLimit: Duration(seconds: 4),
          ),
        );
      } catch (_) {
        return;
      }

      // Adaptive cadence: if nearly stationary (< 1.5 m/s), emit every 5 s instead of 3 s.
      final now = DateTime.now();
      final minIntervalMs = pos.speed < 1.5 ? 5000 : 3000;
      if (now.difference(_lastSendAt).inMilliseconds < minIntervalMs) {
        return;
      }
      _lastSendAt = now;

      final nowMs = now.millisecondsSinceEpoch;
      final occupancy = getOccupancy();
      final speed = pos.speed < 0 ? 0.0 : pos.speed;
      final heading = pos.heading < 0 ? 0.0 : pos.heading;

      TripItem? updatedTrip;
      try {
        final db = FirebaseDatabase.instanceFor(
          app: Firebase.app(),
          databaseURL: DefaultFirebaseOptions.databaseUrl,
        );
        await db.ref('live/${trip.busId}').update({
          'lat': pos.latitude,
          'lng': pos.longitude,
          'speed': speed,
          'heading': heading,
          'accuracy': pos.accuracy,
          'tripId': trip.id,
          'routeId': trip.routeId,
          'occupancy': occupancy,
          'status': 'running',
          'ts': nowMs,
        });
        await db.ref('history/${trip.id}').push().set({
          'lat': pos.latitude,
          'lng': pos.longitude,
          'speed': speed,
          'heading': heading,
          'ts': nowMs,
        });

        // Flush any queued offline points now that connection succeeded.
        await flushBufferedPoints(trip.id);

        // Evaluate 50 m geofence stop arrival
        for (final stop in orderedStops) {
          if (visitedStops.contains(stop.id)) continue;
          final inside = isWithinGeofence(
            GeoPoint(pos.latitude, pos.longitude),
            GeoPoint(stop.lat, stop.lng),
            stop.radiusMeters > 0 ? stop.radiusMeters : 50.0,
          );
          if (inside) {
            visitedStops.add(stop.id);
            updatedTrip = await repository.arriveStop(trip.id, stopId: stop.id);
            break;
          }
        }
      } catch (_) {
        await queue.enqueue(
          BufferedGpsPoint(
            tripId: trip.id,
            lat: pos.latitude,
            lng: pos.longitude,
            speed: speed,
            heading: heading,
            accuracy: pos.accuracy,
            occupancy: occupancy,
            ts: nowMs,
          ),
        );
      }

      final pendingCount = await queue.countForTrip(trip.id);
      onTick(pos, pendingCount, updatedTrip);
    });
  }

  Future<int> flushBufferedPoints(String tripId) async {
    if (_isFlushing) return 0;
    _isFlushing = true;
    try {
      final pending = await queue.pendingForTrip(tripId);
      if (pending.isEmpty) return 0;
      final flushed = await repository.flushTelemetryBatch(
        tripId,
        pending.map((p) => p.toApiJson()).toList(),
      );
      if (flushed > 0) {
        final ids = pending.map((p) => p.id).whereType<int>().toList();
        await queue.deleteByIds(ids);
      }
      return flushed;
    } catch (_) {
      return 0;
    } finally {
      _isFlushing = false;
    }
  }

  Future<void> stopBroadcasting() async {
    _tickTimer?.cancel();
    _tickTimer = null;
    await _connSub?.cancel();
    _connSub = null;

    if (!kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS)) {
      final service = FlutterBackgroundService();
      if (await service.isRunning()) {
        service.invoke('stopService');
      }
    }
  }
}
