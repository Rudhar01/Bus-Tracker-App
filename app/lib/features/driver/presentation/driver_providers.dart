import 'package:cloud_firestore/cloud_firestore.dart' hide GeoPoint;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import 'package:bustrack/core/map/transit_map_view.dart';
import 'package:bustrack/core/network/api_client.dart';
import 'package:bustrack/features/auth/presentation/auth_providers.dart';
import 'package:bustrack/features/driver/data/driver_location_service.dart';
import 'package:bustrack/features/driver/data/driver_repository.dart';
import 'package:bustrack/features/driver/data/gps_offline_queue.dart';
import 'package:bustrack/features/shared/domain/transit_models.dart';

final currentGeoPointFetcherProvider = Provider<Future<GeoPoint?> Function()>((
  ref,
) {
  return () async {
    try {
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          timeLimit: Duration(seconds: 4),
        ),
      );
      return GeoPoint(pos.latitude, pos.longitude);
    } catch (_) {
      return null;
    }
  };
});

final driverRepositoryProvider = Provider<DriverRepository>((ref) {
  return DriverRepository(dio: ref.watch(dioProvider));
});

final gpsOfflineQueueProvider = Provider<GpsOfflineQueue>((ref) {
  return GpsOfflineQueue();
});

final driverLocationControllerProvider = Provider<DriverLocationController>((
  ref,
) {
  final ctrl = DriverLocationController(
    repository: ref.watch(driverRepositoryProvider),
    queue: ref.watch(gpsOfflineQueueProvider),
  );
  ref.onDispose(ctrl.stopBroadcasting);
  return ctrl;
});

final driverActiveTripProvider = StreamProvider<TripItem?>((ref) {
  final user = ref.watch(currentUserProvider).value;
  if (user == null) return Stream.value(null);

  return FirebaseFirestore.instance
      .collection('trips')
      .where('driverId', isEqualTo: user.uid)
      .where('status', isEqualTo: 'running')
      .snapshots()
      .map((snap) {
        if (snap.docs.isEmpty) return null;
        final doc = snap.docs.first;
        final d = doc.data();
        final arrivalsRaw = d['stopArrivals'] as List? ?? const [];
        return TripItem(
          id: doc.id,
          scheduleId: d['scheduleId']?.toString(),
          busId: (d['busId'] ?? '').toString(),
          driverId: (d['driverId'] ?? '').toString(),
          routeId: (d['routeId'] ?? '').toString(),
          status: (d['status'] ?? 'running').toString(),
          startedAt: d['startedAt']?.toString(),
          endedAt: d['endedAt']?.toString(),
          delayMinutes: (d['delayMinutes'] as num?)?.toInt() ?? 0,
          stopArrivals: arrivalsRaw.map((raw) {
            final m = Map<String, dynamic>.from(raw as Map);
            return StopArrival(
              stopId: (m['stopId'] ?? '').toString(),
              arrivedAt: (m['arrivedAt'] ?? '').toString(),
              delaySeconds: (m['delaySeconds'] as num?)?.toInt() ?? 0,
            );
          }).toList(),
        );
      });
});
