import 'package:freezed_annotation/freezed_annotation.dart';

part 'transit_models.freezed.dart';
part 'transit_models.g.dart';

@freezed
abstract class BusItem with _$BusItem {
  const factory BusItem({
    required String id,
    @JsonKey(name: 'plate_number') required String plateNumber,
    @JsonKey(name: 'bus_code') required String busCode,
    @Default(45) int capacity,
    @Default('Standard Transit') String model,
    @JsonKey(name: 'image_url') String? imageUrl,
    @Default('active') String status,
    @JsonKey(name: 'assigned_driver_id') String? assignedDriverId,
    @JsonKey(name: 'current_route_id') String? currentRouteId,
    @JsonKey(name: 'tenant_id') @Default('default') String tenantId,
  }) = _BusItem;

  factory BusItem.fromJson(Map<String, dynamic> json) =>
      _$BusItemFromJson(json);
}

@freezed
abstract class DriverItem with _$DriverItem {
  const factory DriverItem({
    required String id,
    @JsonKey(name: 'user_id') required String userId,
    required String name,
    String? email,
    String? phone,
    @JsonKey(name: 'license_no') required String licenseNo,
    @JsonKey(name: 'assigned_bus_id') String? assignedBusId,
    @JsonKey(name: 'is_active') @Default(true) bool isActive,
    @JsonKey(name: 'tenant_id') @Default('default') String tenantId,
  }) = _DriverItem;

  factory DriverItem.fromJson(Map<String, dynamic> json) =>
      _$DriverItemFromJson(json);
}

@freezed
abstract class StopItem with _$StopItem {
  const factory StopItem({
    required String id,
    required String name,
    required double lat,
    required double lng,
    @Default('') String geohash,
    @JsonKey(name: 'radius_meters') @Default(50.0) double radiusMeters,
    @JsonKey(name: 'tenant_id') @Default('default') String tenantId,
  }) = _StopItem;

  factory StopItem.fromJson(Map<String, dynamic> json) =>
      _$StopItemFromJson(json);
}

@freezed
abstract class RouteItem with _$RouteItem {
  const factory RouteItem({
    required String id,
    required String name,
    @Default('R1') String code,
    @Default('#1D4ED8') String color,
    @JsonKey(name: 'stop_ids') @Default(<String>[]) List<String> stopIds,
    @Default('') String polyline,
    @JsonKey(name: 'distance_meters') @Default(0.0) double distanceMeters,
    @JsonKey(name: 'is_active') @Default(true) bool isActive,
    @JsonKey(name: 'tenant_id') @Default('default') String tenantId,
  }) = _RouteItem;

  factory RouteItem.fromJson(Map<String, dynamic> json) =>
      _$RouteItemFromJson(json);
}

@freezed
abstract class ScheduleItem with _$ScheduleItem {
  const factory ScheduleItem({
    required String id,
    @JsonKey(name: 'route_id') required String routeId,
    @JsonKey(name: 'bus_id') required String busId,
    @JsonKey(name: 'driver_id') required String driverId,
    @JsonKey(name: 'days_of_week') @Default(<int>[]) List<int> daysOfWeek,
    @JsonKey(name: 'start_time') required String startTime,
    @JsonKey(name: 'end_time') required String endTime,
    @JsonKey(name: 'is_active') @Default(true) bool isActive,
    @JsonKey(name: 'tenant_id') @Default('default') String tenantId,
  }) = _ScheduleItem;

  factory ScheduleItem.fromJson(Map<String, dynamic> json) =>
      _$ScheduleItemFromJson(json);
}

@freezed
abstract class StopArrival with _$StopArrival {
  const factory StopArrival({
    @JsonKey(name: 'stop_id') required String stopId,
    @JsonKey(name: 'arrived_at') required String arrivedAt,
    @JsonKey(name: 'delay_seconds') @Default(0) int delaySeconds,
  }) = _StopArrival;

  factory StopArrival.fromJson(Map<String, dynamic> json) =>
      _$StopArrivalFromJson(json);
}

@freezed
abstract class TripItem with _$TripItem {
  const factory TripItem({
    required String id,
    @JsonKey(name: 'schedule_id') String? scheduleId,
    @JsonKey(name: 'bus_id') required String busId,
    @JsonKey(name: 'driver_id') required String driverId,
    @JsonKey(name: 'route_id') required String routeId,
    @Default('scheduled') String status,
    @JsonKey(name: 'started_at') String? startedAt,
    @JsonKey(name: 'ended_at') String? endedAt,
    @JsonKey(name: 'stop_arrivals')
    @Default(<StopArrival>[])
    List<StopArrival> stopArrivals,
    @JsonKey(name: 'delay_minutes') @Default(0) int delayMinutes,
  }) = _TripItem;

  factory TripItem.fromJson(Map<String, dynamic> json) =>
      _$TripItemFromJson(json);
}

@freezed
abstract class LiveBusLocation with _$LiveBusLocation {
  const factory LiveBusLocation({
    required String busId,
    required double lat,
    required double lng,
    @Default(0.0) double speed,
    @Default(0.0) double heading,
    @Default(10.0) double accuracy,
    String? tripId,
    String? routeId,
    String? nextStopId,
    @Default('low') String occupancy,
    @Default('running') String status,
    @Default(0) int ts,
  }) = _LiveBusLocation;

  factory LiveBusLocation.fromJson(Map<String, dynamic> json) =>
      _$LiveBusLocationFromJson(json);
}

@freezed
abstract class AlertItem with _$AlertItem {
  const factory AlertItem({
    required String id,
    required String type,
    @JsonKey(name: 'trip_id') String? tripId,
    @JsonKey(name: 'bus_id') String? busId,
    @JsonKey(name: 'route_id') String? routeId,
    required String message,
    @JsonKey(name: 'created_at') required String createdAt,
    @Default(false) bool resolved,
  }) = _AlertItem;

  factory AlertItem.fromJson(Map<String, dynamic> json) =>
      _$AlertItemFromJson(json);
}

@freezed
abstract class SubscriptionItem with _$SubscriptionItem {
  const factory SubscriptionItem({
    required String id,
    @JsonKey(name: 'user_id') required String userId,
    @JsonKey(name: 'route_id') required String routeId,
    @JsonKey(name: 'stop_id') required String stopId,
    @JsonKey(name: 'minutes_before') @Default(5) int minutesBefore,
    @Default(true) bool active,
  }) = _SubscriptionItem;

  factory SubscriptionItem.fromJson(Map<String, dynamic> json) =>
      _$SubscriptionItemFromJson(json);
}
