import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bustrack/core/network/api_client.dart';
import 'package:bustrack/core/widgets/status_views.dart';
import 'package:bustrack/features/passenger/data/passenger_repository.dart';
import 'package:bustrack/features/shared/domain/transit_models.dart';
import 'package:bustrack/firebase_options.dart';

final passengerRepositoryProvider = Provider<PassengerRepository>((ref) {
  return PassengerRepository(dio: ref.watch(dioProvider));
});

final isOfflineProvider = StreamProvider<bool>((ref) {
  return Connectivity().onConnectivityChanged.map(
    (results) => results.every((r) => r == ConnectivityResult.none),
  );
});

/// Real-time RTDB `/live` stream merged with offline cache fallback.
final liveBusLocationsProvider = StreamProvider<Map<String, LiveBusLocation>>((
  ref,
) {
  final repo = ref.watch(passengerRepositoryProvider);
  final db = FirebaseDatabase.instanceFor(
    app: Firebase.app(),
    databaseURL: DefaultFirebaseOptions.databaseUrl,
  );

  return db.ref('live').onValue.asyncMap((event) async {
    final val = event.snapshot.value;
    if (val is! Map) {
      return repo.loadCachedLiveSnapshot();
    }
    final map = <String, LiveBusLocation>{};
    val.forEach((key, raw) {
      if (raw is Map) {
        final d = Map<String, dynamic>.from(raw);
        map[key.toString()] = LiveBusLocation(
          busId: key.toString(),
          lat: (d['lat'] as num?)?.toDouble() ?? 0.0,
          lng: (d['lng'] as num?)?.toDouble() ?? 0.0,
          speed: (d['speed'] as num?)?.toDouble() ?? 0.0,
          heading: (d['heading'] as num?)?.toDouble() ?? 0.0,
          accuracy: (d['accuracy'] as num?)?.toDouble() ?? 10.0,
          tripId: d['tripId']?.toString(),
          routeId: d['routeId']?.toString(),
          nextStopId: d['nextStopId']?.toString(),
          occupancy: (d['occupancy'] ?? 'low').toString(),
          status: (d['status'] ?? 'not_started').toString(),
          ts: (d['ts'] as num?)?.toInt() ?? 0,
        );
      }
    });
    await repo.cacheLiveSnapshot(map);
    return map;
  });
});

final recentAlertsProvider = StreamProvider<List<AlertItem>>((ref) {
  return FirebaseFirestore.instance
      .collection('alerts')
      .orderBy('createdAt', descending: true)
      .limit(30)
      .snapshots()
      .map((snap) {
        return snap.docs.map((doc) {
          final d = doc.data();
          return AlertItem(
            id: doc.id,
            type: (d['type'] ?? 'announcement').toString(),
            tripId: d['tripId']?.toString(),
            busId: d['busId']?.toString(),
            routeId: d['routeId']?.toString(),
            message: (d['message'] ?? '').toString(),
            createdAt: (d['createdAt'] ?? '').toString(),
            resolved: d['resolved'] as bool? ?? false,
          );
        }).toList();
      });
});

final subscriptionsProvider = FutureProvider<List<SubscriptionItem>>((ref) {
  return ref.watch(passengerRepositoryProvider).listSubscriptions();
});

final tripHistoryProvider = FutureProvider<List<TripItem>>((ref) {
  return ref.watch(passengerRepositoryProvider).fetchTripHistory();
});

BusLiveStatus deriveBusLiveStatus(LiveBusLocation? live, String busStatus) {
  if (busStatus != 'active') return BusLiveStatus.notStarted;
  if (live == null) return BusLiveStatus.notStarted;
  final ageSeconds =
      (DateTime.now().millisecondsSinceEpoch - live.ts).abs() ~/ 1000;
  if (live.ts > 0 && ageSeconds > 60) {
    return BusLiveStatus.offline;
  }
  return switch (live.status) {
    'running' => BusLiveStatus.running,
    'delayed' => BusLiveStatus.delayed,
    'offline' => BusLiveStatus.offline,
    _ => BusLiveStatus.notStarted,
  };
}
