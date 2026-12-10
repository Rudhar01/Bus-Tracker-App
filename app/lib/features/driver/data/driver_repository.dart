import 'package:dio/dio.dart';

import 'package:bustrack/features/shared/domain/transit_models.dart';

class DriverRepository {
  DriverRepository({required this.dio});

  final Dio dio;

  Future<List<TripItem>> listActiveTrips() async {
    final res = await dio.get<List<dynamic>>('/trips/active');
    return (res.data ?? const [])
        .map((e) => TripItem.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<TripItem> startTrip({
    String? scheduleId,
    required String busId,
    required String routeId,
    double? lat,
    double? lng,
  }) async {
    final res = await dio.post<Map<String, dynamic>>(
      '/trips/start',
      data: {
        'schedule_id': ?scheduleId,
        'bus_id': busId,
        'route_id': routeId,
        'lat': ?lat,
        'lng': ?lng,
      },
    );
    return TripItem.fromJson(res.data!);
  }

  Future<TripItem> endTrip(
    String tripId, {
    String status = 'completed',
    String? reason,
  }) async {
    final res = await dio.post<Map<String, dynamic>>(
      '/trips/$tripId/end',
      data: {'status': status, 'reason': ?reason},
    );
    return TripItem.fromJson(res.data!);
  }

  Future<TripItem> arriveStop(
    String tripId, {
    required String stopId,
    int delaySeconds = 0,
    bool manualOverride = false,
  }) async {
    final res = await dio.post<Map<String, dynamic>>(
      '/trips/$tripId/arrive-stop',
      data: {
        'stop_id': stopId,
        'delay_seconds': delaySeconds,
        'manual_override': manualOverride,
      },
    );
    return TripItem.fromJson(res.data!);
  }

  Future<AlertItem> reportIssue(
    String tripId, {
    required String type,
    required String category,
    required int delayMinutes,
    required String message,
  }) async {
    final res = await dio.post<Map<String, dynamic>>(
      '/trips/$tripId/issue',
      data: {
        'type': type,
        'category': category,
        'delay_minutes': delayMinutes,
        'message': message,
      },
    );
    return AlertItem.fromJson(res.data!);
  }

  Future<AlertItem> triggerSos(
    String tripId, {
    required double lat,
    required double lng,
    String message = 'Driver triggered SOS emergency alert.',
  }) async {
    final res = await dio.post<Map<String, dynamic>>(
      '/trips/$tripId/sos',
      data: {'lat': lat, 'lng': lng, 'message': message},
    );
    return AlertItem.fromJson(res.data!);
  }

  Future<int> flushTelemetryBatch(
    String tripId,
    List<Map<String, dynamic>> points,
  ) async {
    final res = await dio.post<Map<String, dynamic>>(
      '/trips/$tripId/telemetry-batch',
      data: {'points': points},
    );
    return (res.data?['flushed'] as num?)?.toInt() ?? 0;
  }
}
