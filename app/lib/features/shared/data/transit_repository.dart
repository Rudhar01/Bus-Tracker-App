import 'package:dio/dio.dart';

import 'package:bustrack/features/shared/domain/transit_models.dart';

/// Repository bridging REST API and Firestore/RTDB transit operations.
class TransitRepository {
  TransitRepository({required this.dio});

  final Dio dio;

  Future<List<BusItem>> listBuses() async {
    final res = await dio.get<Map<String, dynamic>>(
      '/buses',
      queryParameters: {'limit': 200},
    );
    final items = (res.data?['items'] as List<dynamic>? ?? []);
    return items
        .map((e) => BusItem.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<BusItem> createBus(Map<String, dynamic> payload) async {
    final res = await dio.post<Map<String, dynamic>>('/buses', data: payload);
    return BusItem.fromJson(res.data!);
  }

  Future<BusItem> updateBus(String id, Map<String, dynamic> payload) async {
    final res = await dio.put<Map<String, dynamic>>(
      '/buses/$id',
      data: payload,
    );
    return BusItem.fromJson(res.data!);
  }

  Future<void> deleteBus(String id) async {
    await dio.delete<void>('/buses/$id');
  }

  Future<List<DriverItem>> listDrivers() async {
    final res = await dio.get<Map<String, dynamic>>(
      '/drivers',
      queryParameters: {'limit': 200},
    );
    final items = (res.data?['items'] as List<dynamic>? ?? []);
    return items
        .map((e) => DriverItem.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<DriverItem> createDriver(Map<String, dynamic> payload) async {
    final res = await dio.post<Map<String, dynamic>>(
      '/admin/drivers',
      data: payload,
    );
    return DriverItem.fromJson(res.data!);
  }

  Future<DriverItem> updateDriver(
    String id,
    Map<String, dynamic> payload,
  ) async {
    final res = await dio.put<Map<String, dynamic>>(
      '/drivers/$id',
      data: payload,
    );
    return DriverItem.fromJson(res.data!);
  }

  Future<void> deleteDriver(String id) async {
    await dio.delete<void>('/drivers/$id');
  }

  Future<List<StopItem>> listStops() async {
    final res = await dio.get<Map<String, dynamic>>(
      '/stops',
      queryParameters: {'limit': 500},
    );
    final items = (res.data?['items'] as List<dynamic>? ?? []);
    return items
        .map((e) => StopItem.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<StopItem> createStop(Map<String, dynamic> payload) async {
    final res = await dio.post<Map<String, dynamic>>('/stops', data: payload);
    return StopItem.fromJson(res.data!);
  }

  Future<StopItem> updateStop(String id, Map<String, dynamic> payload) async {
    final res = await dio.put<Map<String, dynamic>>(
      '/stops/$id',
      data: payload,
    );
    return StopItem.fromJson(res.data!);
  }

  Future<void> deleteStop(String id) async {
    await dio.delete<void>('/stops/$id');
  }

  Future<List<RouteItem>> listRoutes() async {
    final res = await dio.get<Map<String, dynamic>>(
      '/routes',
      queryParameters: {'limit': 200},
    );
    final items = (res.data?['items'] as List<dynamic>? ?? []);
    return items
        .map((e) => RouteItem.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<RouteItem> createRoute(Map<String, dynamic> payload) async {
    final res = await dio.post<Map<String, dynamic>>('/routes', data: payload);
    return RouteItem.fromJson(res.data!);
  }

  Future<RouteItem> updateRoute(String id, Map<String, dynamic> payload) async {
    final res = await dio.put<Map<String, dynamic>>(
      '/routes/$id',
      data: payload,
    );
    return RouteItem.fromJson(res.data!);
  }

  Future<void> deleteRoute(String id) async {
    await dio.delete<void>('/routes/$id');
  }

  Future<Map<String, dynamic>> buildRoutePolyline(String routeId) async {
    final res = await dio.post<Map<String, dynamic>>(
      '/routes/$routeId/build-polyline',
    );
    return res.data!;
  }

  Future<List<ScheduleItem>> listSchedules() async {
    final res = await dio.get<Map<String, dynamic>>(
      '/schedules',
      queryParameters: {'limit': 200},
    );
    final items = (res.data?['items'] as List<dynamic>? ?? []);
    return items
        .map((e) => ScheduleItem.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<ScheduleItem> createSchedule(Map<String, dynamic> payload) async {
    final res = await dio.post<Map<String, dynamic>>(
      '/schedules',
      data: payload,
    );
    return ScheduleItem.fromJson(res.data!);
  }

  Future<ScheduleItem> updateSchedule(
    String id,
    Map<String, dynamic> payload,
  ) async {
    final res = await dio.put<Map<String, dynamic>>(
      '/schedules/$id',
      data: payload,
    );
    return ScheduleItem.fromJson(res.data!);
  }

  Future<void> deleteSchedule(String id) async {
    await dio.delete<void>('/schedules/$id');
  }
}
