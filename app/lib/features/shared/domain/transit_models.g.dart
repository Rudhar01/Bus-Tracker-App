// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'transit_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_BusItem _$BusItemFromJson(Map<String, dynamic> json) => _BusItem(
  id: json['id'] as String,
  plateNumber: json['plate_number'] as String,
  busCode: json['bus_code'] as String,
  capacity: (json['capacity'] as num?)?.toInt() ?? 45,
  model: json['model'] as String? ?? 'Standard Transit',
  imageUrl: json['image_url'] as String?,
  status: json['status'] as String? ?? 'active',
  assignedDriverId: json['assigned_driver_id'] as String?,
  currentRouteId: json['current_route_id'] as String?,
  tenantId: json['tenant_id'] as String? ?? 'default',
);

Map<String, dynamic> _$BusItemToJson(_BusItem instance) => <String, dynamic>{
  'id': instance.id,
  'plate_number': instance.plateNumber,
  'bus_code': instance.busCode,
  'capacity': instance.capacity,
  'model': instance.model,
  'image_url': instance.imageUrl,
  'status': instance.status,
  'assigned_driver_id': instance.assignedDriverId,
  'current_route_id': instance.currentRouteId,
  'tenant_id': instance.tenantId,
};

_DriverItem _$DriverItemFromJson(Map<String, dynamic> json) => _DriverItem(
  id: json['id'] as String,
  userId: json['user_id'] as String,
  name: json['name'] as String,
  email: json['email'] as String?,
  phone: json['phone'] as String?,
  licenseNo: json['license_no'] as String,
  assignedBusId: json['assigned_bus_id'] as String?,
  isActive: json['is_active'] as bool? ?? true,
  tenantId: json['tenant_id'] as String? ?? 'default',
);

Map<String, dynamic> _$DriverItemToJson(_DriverItem instance) =>
    <String, dynamic>{
      'id': instance.id,
      'user_id': instance.userId,
      'name': instance.name,
      'email': instance.email,
      'phone': instance.phone,
      'license_no': instance.licenseNo,
      'assigned_bus_id': instance.assignedBusId,
      'is_active': instance.isActive,
      'tenant_id': instance.tenantId,
    };

_StopItem _$StopItemFromJson(Map<String, dynamic> json) => _StopItem(
  id: json['id'] as String,
  name: json['name'] as String,
  lat: (json['lat'] as num).toDouble(),
  lng: (json['lng'] as num).toDouble(),
  geohash: json['geohash'] as String? ?? '',
  radiusMeters: (json['radius_meters'] as num?)?.toDouble() ?? 50.0,
  tenantId: json['tenant_id'] as String? ?? 'default',
);

Map<String, dynamic> _$StopItemToJson(_StopItem instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'lat': instance.lat,
  'lng': instance.lng,
  'geohash': instance.geohash,
  'radius_meters': instance.radiusMeters,
  'tenant_id': instance.tenantId,
};

_RouteItem _$RouteItemFromJson(Map<String, dynamic> json) => _RouteItem(
  id: json['id'] as String,
  name: json['name'] as String,
  code: json['code'] as String? ?? 'R1',
  color: json['color'] as String? ?? '#1D4ED8',
  stopIds:
      (json['stop_ids'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
  polyline: json['polyline'] as String? ?? '',
  distanceMeters: (json['distance_meters'] as num?)?.toDouble() ?? 0.0,
  isActive: json['is_active'] as bool? ?? true,
  tenantId: json['tenant_id'] as String? ?? 'default',
);

Map<String, dynamic> _$RouteItemToJson(_RouteItem instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'code': instance.code,
      'color': instance.color,
      'stop_ids': instance.stopIds,
      'polyline': instance.polyline,
      'distance_meters': instance.distanceMeters,
      'is_active': instance.isActive,
      'tenant_id': instance.tenantId,
    };

_ScheduleItem _$ScheduleItemFromJson(Map<String, dynamic> json) =>
    _ScheduleItem(
      id: json['id'] as String,
      routeId: json['route_id'] as String,
      busId: json['bus_id'] as String,
      driverId: json['driver_id'] as String,
      daysOfWeek:
          (json['days_of_week'] as List<dynamic>?)
              ?.map((e) => (e as num).toInt())
              .toList() ??
          const <int>[],
      startTime: json['start_time'] as String,
      endTime: json['end_time'] as String,
      isActive: json['is_active'] as bool? ?? true,
      tenantId: json['tenant_id'] as String? ?? 'default',
    );

Map<String, dynamic> _$ScheduleItemToJson(_ScheduleItem instance) =>
    <String, dynamic>{
      'id': instance.id,
      'route_id': instance.routeId,
      'bus_id': instance.busId,
      'driver_id': instance.driverId,
      'days_of_week': instance.daysOfWeek,
      'start_time': instance.startTime,
      'end_time': instance.endTime,
      'is_active': instance.isActive,
      'tenant_id': instance.tenantId,
    };

_StopArrival _$StopArrivalFromJson(Map<String, dynamic> json) => _StopArrival(
  stopId: json['stop_id'] as String,
  arrivedAt: json['arrived_at'] as String,
  delaySeconds: (json['delay_seconds'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$StopArrivalToJson(_StopArrival instance) =>
    <String, dynamic>{
      'stop_id': instance.stopId,
      'arrived_at': instance.arrivedAt,
      'delay_seconds': instance.delaySeconds,
    };

_TripItem _$TripItemFromJson(Map<String, dynamic> json) => _TripItem(
  id: json['id'] as String,
  scheduleId: json['schedule_id'] as String?,
  busId: json['bus_id'] as String,
  driverId: json['driver_id'] as String,
  routeId: json['route_id'] as String,
  status: json['status'] as String? ?? 'scheduled',
  startedAt: json['started_at'] as String?,
  endedAt: json['ended_at'] as String?,
  stopArrivals:
      (json['stop_arrivals'] as List<dynamic>?)
          ?.map((e) => StopArrival.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <StopArrival>[],
  delayMinutes: (json['delay_minutes'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$TripItemToJson(_TripItem instance) => <String, dynamic>{
  'id': instance.id,
  'schedule_id': instance.scheduleId,
  'bus_id': instance.busId,
  'driver_id': instance.driverId,
  'route_id': instance.routeId,
  'status': instance.status,
  'started_at': instance.startedAt,
  'ended_at': instance.endedAt,
  'stop_arrivals': instance.stopArrivals,
  'delay_minutes': instance.delayMinutes,
};

_LiveBusLocation _$LiveBusLocationFromJson(Map<String, dynamic> json) =>
    _LiveBusLocation(
      busId: json['busId'] as String,
      lat: (json['lat'] as num).toDouble(),
      lng: (json['lng'] as num).toDouble(),
      speed: (json['speed'] as num?)?.toDouble() ?? 0.0,
      heading: (json['heading'] as num?)?.toDouble() ?? 0.0,
      accuracy: (json['accuracy'] as num?)?.toDouble() ?? 10.0,
      tripId: json['tripId'] as String?,
      routeId: json['routeId'] as String?,
      nextStopId: json['nextStopId'] as String?,
      occupancy: json['occupancy'] as String? ?? 'low',
      status: json['status'] as String? ?? 'running',
      ts: (json['ts'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$LiveBusLocationToJson(_LiveBusLocation instance) =>
    <String, dynamic>{
      'busId': instance.busId,
      'lat': instance.lat,
      'lng': instance.lng,
      'speed': instance.speed,
      'heading': instance.heading,
      'accuracy': instance.accuracy,
      'tripId': instance.tripId,
      'routeId': instance.routeId,
      'nextStopId': instance.nextStopId,
      'occupancy': instance.occupancy,
      'status': instance.status,
      'ts': instance.ts,
    };

_AlertItem _$AlertItemFromJson(Map<String, dynamic> json) => _AlertItem(
  id: json['id'] as String,
  type: json['type'] as String,
  tripId: json['trip_id'] as String?,
  busId: json['bus_id'] as String?,
  routeId: json['route_id'] as String?,
  message: json['message'] as String,
  createdAt: json['created_at'] as String,
  resolved: json['resolved'] as bool? ?? false,
);

Map<String, dynamic> _$AlertItemToJson(_AlertItem instance) =>
    <String, dynamic>{
      'id': instance.id,
      'type': instance.type,
      'trip_id': instance.tripId,
      'bus_id': instance.busId,
      'route_id': instance.routeId,
      'message': instance.message,
      'created_at': instance.createdAt,
      'resolved': instance.resolved,
    };

_SubscriptionItem _$SubscriptionItemFromJson(Map<String, dynamic> json) =>
    _SubscriptionItem(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      routeId: json['route_id'] as String,
      stopId: json['stop_id'] as String,
      minutesBefore: (json['minutes_before'] as num?)?.toInt() ?? 5,
      active: json['active'] as bool? ?? true,
    );

Map<String, dynamic> _$SubscriptionItemToJson(_SubscriptionItem instance) =>
    <String, dynamic>{
      'id': instance.id,
      'user_id': instance.userId,
      'route_id': instance.routeId,
      'stop_id': instance.stopId,
      'minutes_before': instance.minutesBefore,
      'active': instance.active,
    };
