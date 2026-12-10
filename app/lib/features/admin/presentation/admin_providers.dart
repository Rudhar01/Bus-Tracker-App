import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bustrack/core/network/api_client.dart';
import 'package:bustrack/features/shared/data/transit_repository.dart';
import 'package:bustrack/features/shared/domain/transit_models.dart';

final transitRepositoryProvider = Provider<TransitRepository>((ref) {
  return TransitRepository(dio: ref.watch(dioProvider));
});

/// Real-time Firestore stream of all buses, keeping UI reactive without polling.
final busesStreamProvider = StreamProvider<List<BusItem>>((ref) {
  return FirebaseFirestore.instance.collection('buses').snapshots().map((snap) {
    return snap.docs.map((doc) {
      final d = doc.data();
      return BusItem(
        id: doc.id,
        plateNumber: (d['plateNumber'] ?? '').toString(),
        busCode: (d['busCode'] ?? '').toString(),
        capacity: (d['capacity'] as num?)?.toInt() ?? 45,
        model: (d['model'] ?? 'Standard Transit').toString(),
        imageUrl: d['imageUrl']?.toString(),
        status: (d['status'] ?? 'active').toString(),
        assignedDriverId: d['assignedDriverId']?.toString(),
        currentRouteId: d['currentRouteId']?.toString(),
        tenantId: (d['tenantId'] ?? 'default').toString(),
      );
    }).toList()..sort((a, b) => a.busCode.compareTo(b.busCode));
  });
});

final driversStreamProvider = StreamProvider<List<DriverItem>>((ref) {
  return FirebaseFirestore.instance.collection('drivers').snapshots().map((
    snap,
  ) {
    return snap.docs.map((doc) {
      final d = doc.data();
      return DriverItem(
        id: doc.id,
        userId: (d['userId'] ?? doc.id).toString(),
        name: (d['name'] ?? '').toString(),
        email: d['email']?.toString(),
        phone: d['phone']?.toString(),
        licenseNo: (d['licenseNo'] ?? '').toString(),
        assignedBusId: d['assignedBusId']?.toString(),
        isActive: d['isActive'] as bool? ?? true,
        tenantId: (d['tenantId'] ?? 'default').toString(),
      );
    }).toList()..sort((a, b) => a.name.compareTo(b.name));
  });
});

final stopsStreamProvider = StreamProvider<List<StopItem>>((ref) {
  return FirebaseFirestore.instance.collection('stops').snapshots().map((snap) {
    return snap.docs.map((doc) {
      final d = doc.data();
      return StopItem(
        id: doc.id,
        name: (d['name'] ?? '').toString(),
        lat: (d['lat'] as num?)?.toDouble() ?? 0.0,
        lng: (d['lng'] as num?)?.toDouble() ?? 0.0,
        geohash: (d['geohash'] ?? '').toString(),
        radiusMeters: (d['radiusMeters'] as num?)?.toDouble() ?? 50.0,
        tenantId: (d['tenantId'] ?? 'default').toString(),
      );
    }).toList()..sort((a, b) => a.name.compareTo(b.name));
  });
});

final routesStreamProvider = StreamProvider<List<RouteItem>>((ref) {
  return FirebaseFirestore.instance.collection('routes').snapshots().map((
    snap,
  ) {
    return snap.docs.map((doc) {
      final d = doc.data();
      return RouteItem(
        id: doc.id,
        name: (d['name'] ?? '').toString(),
        code: (d['code'] ?? 'R1').toString(),
        color: (d['color'] ?? '#1D4ED8').toString(),
        stopIds: List<String>.from(d['stopIds'] as List? ?? const []),
        polyline: (d['polyline'] ?? '').toString(),
        distanceMeters: (d['distanceMeters'] as num?)?.toDouble() ?? 0.0,
        isActive: d['isActive'] as bool? ?? true,
        tenantId: (d['tenantId'] ?? 'default').toString(),
      );
    }).toList()..sort((a, b) => a.code.compareTo(b.code));
  });
});

final schedulesStreamProvider = StreamProvider<List<ScheduleItem>>((ref) {
  return FirebaseFirestore.instance.collection('schedules').snapshots().map((
    snap,
  ) {
    return snap.docs.map((doc) {
      final d = doc.data();
      return ScheduleItem(
        id: doc.id,
        routeId: (d['routeId'] ?? '').toString(),
        busId: (d['busId'] ?? '').toString(),
        driverId: (d['driverId'] ?? '').toString(),
        daysOfWeek: (d['daysOfWeek'] as List? ?? const [])
            .map((e) => (e as num).toInt())
            .toList(),
        startTime: (d['startTime'] ?? '08:00').toString(),
        endTime: (d['endTime'] ?? '09:00').toString(),
        isActive: d['isActive'] as bool? ?? true,
        tenantId: (d['tenantId'] ?? 'default').toString(),
      );
    }).toList()..sort((a, b) => a.startTime.compareTo(b.startTime));
  });
});
