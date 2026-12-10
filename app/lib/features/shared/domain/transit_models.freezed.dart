// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'transit_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$BusItem {

 String get id;@JsonKey(name: 'plate_number') String get plateNumber;@JsonKey(name: 'bus_code') String get busCode; int get capacity; String get model;@JsonKey(name: 'image_url') String? get imageUrl; String get status;@JsonKey(name: 'assigned_driver_id') String? get assignedDriverId;@JsonKey(name: 'current_route_id') String? get currentRouteId;@JsonKey(name: 'tenant_id') String get tenantId;
/// Create a copy of BusItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BusItemCopyWith<BusItem> get copyWith => _$BusItemCopyWithImpl<BusItem>(this as BusItem, _$identity);

  /// Serializes this BusItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as BusItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BusItem&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.plateNumber, _this.plateNumber) || other.plateNumber == _this.plateNumber)&&(identical(other.busCode, _this.busCode) || other.busCode == _this.busCode)&&(identical(other.capacity, _this.capacity) || other.capacity == _this.capacity)&&(identical(other.model, _this.model) || other.model == _this.model)&&(identical(other.imageUrl, _this.imageUrl) || other.imageUrl == _this.imageUrl)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.assignedDriverId, _this.assignedDriverId) || other.assignedDriverId == _this.assignedDriverId)&&(identical(other.currentRouteId, _this.currentRouteId) || other.currentRouteId == _this.currentRouteId)&&(identical(other.tenantId, _this.tenantId) || other.tenantId == _this.tenantId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as BusItem;
  return Object.hash(runtimeType,_this.id,_this.plateNumber,_this.busCode,_this.capacity,_this.model,_this.imageUrl,_this.status,_this.assignedDriverId,_this.currentRouteId,_this.tenantId);
}

@override
String toString() {
  final _this = this as BusItem;
  return 'BusItem(id: ${_this.id}, plateNumber: ${_this.plateNumber}, busCode: ${_this.busCode}, capacity: ${_this.capacity}, model: ${_this.model}, imageUrl: ${_this.imageUrl}, status: ${_this.status}, assignedDriverId: ${_this.assignedDriverId}, currentRouteId: ${_this.currentRouteId}, tenantId: ${_this.tenantId})';
}


}

/// @nodoc
abstract mixin class $BusItemCopyWith<$Res>  {
  factory $BusItemCopyWith(BusItem value, $Res Function(BusItem) _then) = _$BusItemCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(name: 'plate_number') String plateNumber,@JsonKey(name: 'bus_code') String busCode, int capacity, String model,@JsonKey(name: 'image_url') String? imageUrl, String status,@JsonKey(name: 'assigned_driver_id') String? assignedDriverId,@JsonKey(name: 'current_route_id') String? currentRouteId,@JsonKey(name: 'tenant_id') String tenantId
});




}
/// @nodoc
class _$BusItemCopyWithImpl<$Res>
    implements $BusItemCopyWith<$Res> {
  _$BusItemCopyWithImpl(this._self, this._then);

  final BusItem _self;
  final $Res Function(BusItem) _then;

/// Create a copy of BusItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? plateNumber = null,Object? busCode = null,Object? capacity = null,Object? model = null,Object? imageUrl = freezed,Object? status = null,Object? assignedDriverId = freezed,Object? currentRouteId = freezed,Object? tenantId = null,}) {
  return _then(BusItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,plateNumber: null == plateNumber ? _self.plateNumber : plateNumber // ignore: cast_nullable_to_non_nullable
as String,busCode: null == busCode ? _self.busCode : busCode // ignore: cast_nullable_to_non_nullable
as String,capacity: null == capacity ? _self.capacity : capacity // ignore: cast_nullable_to_non_nullable
as int,model: null == model ? _self.model : model // ignore: cast_nullable_to_non_nullable
as String,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,assignedDriverId: freezed == assignedDriverId ? _self.assignedDriverId : assignedDriverId // ignore: cast_nullable_to_non_nullable
as String?,currentRouteId: freezed == currentRouteId ? _self.currentRouteId : currentRouteId // ignore: cast_nullable_to_non_nullable
as String?,tenantId: null == tenantId ? _self.tenantId : tenantId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [BusItem].
extension BusItemPatterns on BusItem {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BusItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BusItem() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BusItem value)  $default,){
final _that = this;
switch (_that) {
case _BusItem():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BusItem value)?  $default,){
final _that = this;
switch (_that) {
case _BusItem() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'plate_number')  String plateNumber, @JsonKey(name: 'bus_code')  String busCode,  int capacity,  String model, @JsonKey(name: 'image_url')  String? imageUrl,  String status, @JsonKey(name: 'assigned_driver_id')  String? assignedDriverId, @JsonKey(name: 'current_route_id')  String? currentRouteId, @JsonKey(name: 'tenant_id')  String tenantId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BusItem() when $default != null:
return $default(_that.id,_that.plateNumber,_that.busCode,_that.capacity,_that.model,_that.imageUrl,_that.status,_that.assignedDriverId,_that.currentRouteId,_that.tenantId);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'plate_number')  String plateNumber, @JsonKey(name: 'bus_code')  String busCode,  int capacity,  String model, @JsonKey(name: 'image_url')  String? imageUrl,  String status, @JsonKey(name: 'assigned_driver_id')  String? assignedDriverId, @JsonKey(name: 'current_route_id')  String? currentRouteId, @JsonKey(name: 'tenant_id')  String tenantId)  $default,) {final _that = this;
switch (_that) {
case _BusItem():
return $default(_that.id,_that.plateNumber,_that.busCode,_that.capacity,_that.model,_that.imageUrl,_that.status,_that.assignedDriverId,_that.currentRouteId,_that.tenantId);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(name: 'plate_number')  String plateNumber, @JsonKey(name: 'bus_code')  String busCode,  int capacity,  String model, @JsonKey(name: 'image_url')  String? imageUrl,  String status, @JsonKey(name: 'assigned_driver_id')  String? assignedDriverId, @JsonKey(name: 'current_route_id')  String? currentRouteId, @JsonKey(name: 'tenant_id')  String tenantId)?  $default,) {final _that = this;
switch (_that) {
case _BusItem() when $default != null:
return $default(_that.id,_that.plateNumber,_that.busCode,_that.capacity,_that.model,_that.imageUrl,_that.status,_that.assignedDriverId,_that.currentRouteId,_that.tenantId);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BusItem implements BusItem {
  const _BusItem({required this.id, @JsonKey(name: 'plate_number') required this.plateNumber, @JsonKey(name: 'bus_code') required this.busCode, this.capacity = 45, this.model = 'Standard Transit', @JsonKey(name: 'image_url') this.imageUrl, this.status = 'active', @JsonKey(name: 'assigned_driver_id') this.assignedDriverId, @JsonKey(name: 'current_route_id') this.currentRouteId, @JsonKey(name: 'tenant_id') this.tenantId = 'default'});
  factory _BusItem.fromJson(Map<String, dynamic> json) => _$BusItemFromJson(json);

@override final  String id;
@override@JsonKey(name: 'plate_number') final  String plateNumber;
@override@JsonKey(name: 'bus_code') final  String busCode;
@override@JsonKey() final  int capacity;
@override@JsonKey() final  String model;
@override@JsonKey(name: 'image_url') final  String? imageUrl;
@override@JsonKey() final  String status;
@override@JsonKey(name: 'assigned_driver_id') final  String? assignedDriverId;
@override@JsonKey(name: 'current_route_id') final  String? currentRouteId;
@override@JsonKey(name: 'tenant_id') final  String tenantId;

/// Create a copy of BusItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BusItemCopyWith<_BusItem> get copyWith => __$BusItemCopyWithImpl<_BusItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BusItemToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BusItem&&(identical(other.id, id) || other.id == id)&&(identical(other.plateNumber, plateNumber) || other.plateNumber == plateNumber)&&(identical(other.busCode, busCode) || other.busCode == busCode)&&(identical(other.capacity, capacity) || other.capacity == capacity)&&(identical(other.model, model) || other.model == model)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.status, status) || other.status == status)&&(identical(other.assignedDriverId, assignedDriverId) || other.assignedDriverId == assignedDriverId)&&(identical(other.currentRouteId, currentRouteId) || other.currentRouteId == currentRouteId)&&(identical(other.tenantId, tenantId) || other.tenantId == tenantId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,plateNumber,busCode,capacity,model,imageUrl,status,assignedDriverId,currentRouteId,tenantId);
}

@override
String toString() {
    return 'BusItem(id: $id, plateNumber: $plateNumber, busCode: $busCode, capacity: $capacity, model: $model, imageUrl: $imageUrl, status: $status, assignedDriverId: $assignedDriverId, currentRouteId: $currentRouteId, tenantId: $tenantId)';
}


}

/// @nodoc
abstract mixin class _$BusItemCopyWith<$Res> implements $BusItemCopyWith<$Res> {
  factory _$BusItemCopyWith(_BusItem value, $Res Function(_BusItem) _then) = __$BusItemCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(name: 'plate_number') String plateNumber,@JsonKey(name: 'bus_code') String busCode, int capacity, String model,@JsonKey(name: 'image_url') String? imageUrl, String status,@JsonKey(name: 'assigned_driver_id') String? assignedDriverId,@JsonKey(name: 'current_route_id') String? currentRouteId,@JsonKey(name: 'tenant_id') String tenantId
});




}
/// @nodoc
class __$BusItemCopyWithImpl<$Res>
    implements _$BusItemCopyWith<$Res> {
  __$BusItemCopyWithImpl(this._self, this._then);

  final _BusItem _self;
  final $Res Function(_BusItem) _then;

/// Create a copy of BusItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? plateNumber = null,Object? busCode = null,Object? capacity = null,Object? model = null,Object? imageUrl = freezed,Object? status = null,Object? assignedDriverId = freezed,Object? currentRouteId = freezed,Object? tenantId = null,}) {
  return _then(_BusItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,plateNumber: null == plateNumber ? _self.plateNumber : plateNumber // ignore: cast_nullable_to_non_nullable
as String,busCode: null == busCode ? _self.busCode : busCode // ignore: cast_nullable_to_non_nullable
as String,capacity: null == capacity ? _self.capacity : capacity // ignore: cast_nullable_to_non_nullable
as int,model: null == model ? _self.model : model // ignore: cast_nullable_to_non_nullable
as String,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,assignedDriverId: freezed == assignedDriverId ? _self.assignedDriverId : assignedDriverId // ignore: cast_nullable_to_non_nullable
as String?,currentRouteId: freezed == currentRouteId ? _self.currentRouteId : currentRouteId // ignore: cast_nullable_to_non_nullable
as String?,tenantId: null == tenantId ? _self.tenantId : tenantId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$DriverItem {

 String get id;@JsonKey(name: 'user_id') String get userId; String get name; String? get email; String? get phone;@JsonKey(name: 'license_no') String get licenseNo;@JsonKey(name: 'assigned_bus_id') String? get assignedBusId;@JsonKey(name: 'is_active') bool get isActive;@JsonKey(name: 'tenant_id') String get tenantId;
/// Create a copy of DriverItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DriverItemCopyWith<DriverItem> get copyWith => _$DriverItemCopyWithImpl<DriverItem>(this as DriverItem, _$identity);

  /// Serializes this DriverItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DriverItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DriverItem&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.email, _this.email) || other.email == _this.email)&&(identical(other.phone, _this.phone) || other.phone == _this.phone)&&(identical(other.licenseNo, _this.licenseNo) || other.licenseNo == _this.licenseNo)&&(identical(other.assignedBusId, _this.assignedBusId) || other.assignedBusId == _this.assignedBusId)&&(identical(other.isActive, _this.isActive) || other.isActive == _this.isActive)&&(identical(other.tenantId, _this.tenantId) || other.tenantId == _this.tenantId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DriverItem;
  return Object.hash(runtimeType,_this.id,_this.userId,_this.name,_this.email,_this.phone,_this.licenseNo,_this.assignedBusId,_this.isActive,_this.tenantId);
}

@override
String toString() {
  final _this = this as DriverItem;
  return 'DriverItem(id: ${_this.id}, userId: ${_this.userId}, name: ${_this.name}, email: ${_this.email}, phone: ${_this.phone}, licenseNo: ${_this.licenseNo}, assignedBusId: ${_this.assignedBusId}, isActive: ${_this.isActive}, tenantId: ${_this.tenantId})';
}


}

/// @nodoc
abstract mixin class $DriverItemCopyWith<$Res>  {
  factory $DriverItemCopyWith(DriverItem value, $Res Function(DriverItem) _then) = _$DriverItemCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(name: 'user_id') String userId, String name, String? email, String? phone,@JsonKey(name: 'license_no') String licenseNo,@JsonKey(name: 'assigned_bus_id') String? assignedBusId,@JsonKey(name: 'is_active') bool isActive,@JsonKey(name: 'tenant_id') String tenantId
});




}
/// @nodoc
class _$DriverItemCopyWithImpl<$Res>
    implements $DriverItemCopyWith<$Res> {
  _$DriverItemCopyWithImpl(this._self, this._then);

  final DriverItem _self;
  final $Res Function(DriverItem) _then;

/// Create a copy of DriverItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? userId = null,Object? name = null,Object? email = freezed,Object? phone = freezed,Object? licenseNo = null,Object? assignedBusId = freezed,Object? isActive = null,Object? tenantId = null,}) {
  return _then(DriverItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,licenseNo: null == licenseNo ? _self.licenseNo : licenseNo // ignore: cast_nullable_to_non_nullable
as String,assignedBusId: freezed == assignedBusId ? _self.assignedBusId : assignedBusId // ignore: cast_nullable_to_non_nullable
as String?,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,tenantId: null == tenantId ? _self.tenantId : tenantId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [DriverItem].
extension DriverItemPatterns on DriverItem {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DriverItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DriverItem() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DriverItem value)  $default,){
final _that = this;
switch (_that) {
case _DriverItem():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DriverItem value)?  $default,){
final _that = this;
switch (_that) {
case _DriverItem() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'user_id')  String userId,  String name,  String? email,  String? phone, @JsonKey(name: 'license_no')  String licenseNo, @JsonKey(name: 'assigned_bus_id')  String? assignedBusId, @JsonKey(name: 'is_active')  bool isActive, @JsonKey(name: 'tenant_id')  String tenantId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DriverItem() when $default != null:
return $default(_that.id,_that.userId,_that.name,_that.email,_that.phone,_that.licenseNo,_that.assignedBusId,_that.isActive,_that.tenantId);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'user_id')  String userId,  String name,  String? email,  String? phone, @JsonKey(name: 'license_no')  String licenseNo, @JsonKey(name: 'assigned_bus_id')  String? assignedBusId, @JsonKey(name: 'is_active')  bool isActive, @JsonKey(name: 'tenant_id')  String tenantId)  $default,) {final _that = this;
switch (_that) {
case _DriverItem():
return $default(_that.id,_that.userId,_that.name,_that.email,_that.phone,_that.licenseNo,_that.assignedBusId,_that.isActive,_that.tenantId);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(name: 'user_id')  String userId,  String name,  String? email,  String? phone, @JsonKey(name: 'license_no')  String licenseNo, @JsonKey(name: 'assigned_bus_id')  String? assignedBusId, @JsonKey(name: 'is_active')  bool isActive, @JsonKey(name: 'tenant_id')  String tenantId)?  $default,) {final _that = this;
switch (_that) {
case _DriverItem() when $default != null:
return $default(_that.id,_that.userId,_that.name,_that.email,_that.phone,_that.licenseNo,_that.assignedBusId,_that.isActive,_that.tenantId);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DriverItem implements DriverItem {
  const _DriverItem({required this.id, @JsonKey(name: 'user_id') required this.userId, required this.name, this.email, this.phone, @JsonKey(name: 'license_no') required this.licenseNo, @JsonKey(name: 'assigned_bus_id') this.assignedBusId, @JsonKey(name: 'is_active') this.isActive = true, @JsonKey(name: 'tenant_id') this.tenantId = 'default'});
  factory _DriverItem.fromJson(Map<String, dynamic> json) => _$DriverItemFromJson(json);

@override final  String id;
@override@JsonKey(name: 'user_id') final  String userId;
@override final  String name;
@override final  String? email;
@override final  String? phone;
@override@JsonKey(name: 'license_no') final  String licenseNo;
@override@JsonKey(name: 'assigned_bus_id') final  String? assignedBusId;
@override@JsonKey(name: 'is_active') final  bool isActive;
@override@JsonKey(name: 'tenant_id') final  String tenantId;

/// Create a copy of DriverItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DriverItemCopyWith<_DriverItem> get copyWith => __$DriverItemCopyWithImpl<_DriverItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DriverItemToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DriverItem&&(identical(other.id, id) || other.id == id)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.name, name) || other.name == name)&&(identical(other.email, email) || other.email == email)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.licenseNo, licenseNo) || other.licenseNo == licenseNo)&&(identical(other.assignedBusId, assignedBusId) || other.assignedBusId == assignedBusId)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&(identical(other.tenantId, tenantId) || other.tenantId == tenantId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,userId,name,email,phone,licenseNo,assignedBusId,isActive,tenantId);
}

@override
String toString() {
    return 'DriverItem(id: $id, userId: $userId, name: $name, email: $email, phone: $phone, licenseNo: $licenseNo, assignedBusId: $assignedBusId, isActive: $isActive, tenantId: $tenantId)';
}


}

/// @nodoc
abstract mixin class _$DriverItemCopyWith<$Res> implements $DriverItemCopyWith<$Res> {
  factory _$DriverItemCopyWith(_DriverItem value, $Res Function(_DriverItem) _then) = __$DriverItemCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(name: 'user_id') String userId, String name, String? email, String? phone,@JsonKey(name: 'license_no') String licenseNo,@JsonKey(name: 'assigned_bus_id') String? assignedBusId,@JsonKey(name: 'is_active') bool isActive,@JsonKey(name: 'tenant_id') String tenantId
});




}
/// @nodoc
class __$DriverItemCopyWithImpl<$Res>
    implements _$DriverItemCopyWith<$Res> {
  __$DriverItemCopyWithImpl(this._self, this._then);

  final _DriverItem _self;
  final $Res Function(_DriverItem) _then;

/// Create a copy of DriverItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? userId = null,Object? name = null,Object? email = freezed,Object? phone = freezed,Object? licenseNo = null,Object? assignedBusId = freezed,Object? isActive = null,Object? tenantId = null,}) {
  return _then(_DriverItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,licenseNo: null == licenseNo ? _self.licenseNo : licenseNo // ignore: cast_nullable_to_non_nullable
as String,assignedBusId: freezed == assignedBusId ? _self.assignedBusId : assignedBusId // ignore: cast_nullable_to_non_nullable
as String?,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,tenantId: null == tenantId ? _self.tenantId : tenantId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$StopItem {

 String get id; String get name; double get lat; double get lng; String get geohash;@JsonKey(name: 'radius_meters') double get radiusMeters;@JsonKey(name: 'tenant_id') String get tenantId;
/// Create a copy of StopItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StopItemCopyWith<StopItem> get copyWith => _$StopItemCopyWithImpl<StopItem>(this as StopItem, _$identity);

  /// Serializes this StopItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as StopItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StopItem&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.lat, _this.lat) || other.lat == _this.lat)&&(identical(other.lng, _this.lng) || other.lng == _this.lng)&&(identical(other.geohash, _this.geohash) || other.geohash == _this.geohash)&&(identical(other.radiusMeters, _this.radiusMeters) || other.radiusMeters == _this.radiusMeters)&&(identical(other.tenantId, _this.tenantId) || other.tenantId == _this.tenantId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as StopItem;
  return Object.hash(runtimeType,_this.id,_this.name,_this.lat,_this.lng,_this.geohash,_this.radiusMeters,_this.tenantId);
}

@override
String toString() {
  final _this = this as StopItem;
  return 'StopItem(id: ${_this.id}, name: ${_this.name}, lat: ${_this.lat}, lng: ${_this.lng}, geohash: ${_this.geohash}, radiusMeters: ${_this.radiusMeters}, tenantId: ${_this.tenantId})';
}


}

/// @nodoc
abstract mixin class $StopItemCopyWith<$Res>  {
  factory $StopItemCopyWith(StopItem value, $Res Function(StopItem) _then) = _$StopItemCopyWithImpl;
@useResult
$Res call({
 String id, String name, double lat, double lng, String geohash,@JsonKey(name: 'radius_meters') double radiusMeters,@JsonKey(name: 'tenant_id') String tenantId
});




}
/// @nodoc
class _$StopItemCopyWithImpl<$Res>
    implements $StopItemCopyWith<$Res> {
  _$StopItemCopyWithImpl(this._self, this._then);

  final StopItem _self;
  final $Res Function(StopItem) _then;

/// Create a copy of StopItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? lat = null,Object? lng = null,Object? geohash = null,Object? radiusMeters = null,Object? tenantId = null,}) {
  return _then(StopItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,lat: null == lat ? _self.lat : lat // ignore: cast_nullable_to_non_nullable
as double,lng: null == lng ? _self.lng : lng // ignore: cast_nullable_to_non_nullable
as double,geohash: null == geohash ? _self.geohash : geohash // ignore: cast_nullable_to_non_nullable
as String,radiusMeters: null == radiusMeters ? _self.radiusMeters : radiusMeters // ignore: cast_nullable_to_non_nullable
as double,tenantId: null == tenantId ? _self.tenantId : tenantId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [StopItem].
extension StopItemPatterns on StopItem {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StopItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StopItem() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StopItem value)  $default,){
final _that = this;
switch (_that) {
case _StopItem():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StopItem value)?  $default,){
final _that = this;
switch (_that) {
case _StopItem() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  double lat,  double lng,  String geohash, @JsonKey(name: 'radius_meters')  double radiusMeters, @JsonKey(name: 'tenant_id')  String tenantId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StopItem() when $default != null:
return $default(_that.id,_that.name,_that.lat,_that.lng,_that.geohash,_that.radiusMeters,_that.tenantId);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  double lat,  double lng,  String geohash, @JsonKey(name: 'radius_meters')  double radiusMeters, @JsonKey(name: 'tenant_id')  String tenantId)  $default,) {final _that = this;
switch (_that) {
case _StopItem():
return $default(_that.id,_that.name,_that.lat,_that.lng,_that.geohash,_that.radiusMeters,_that.tenantId);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  double lat,  double lng,  String geohash, @JsonKey(name: 'radius_meters')  double radiusMeters, @JsonKey(name: 'tenant_id')  String tenantId)?  $default,) {final _that = this;
switch (_that) {
case _StopItem() when $default != null:
return $default(_that.id,_that.name,_that.lat,_that.lng,_that.geohash,_that.radiusMeters,_that.tenantId);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _StopItem implements StopItem {
  const _StopItem({required this.id, required this.name, required this.lat, required this.lng, this.geohash = '', @JsonKey(name: 'radius_meters') this.radiusMeters = 50.0, @JsonKey(name: 'tenant_id') this.tenantId = 'default'});
  factory _StopItem.fromJson(Map<String, dynamic> json) => _$StopItemFromJson(json);

@override final  String id;
@override final  String name;
@override final  double lat;
@override final  double lng;
@override@JsonKey() final  String geohash;
@override@JsonKey(name: 'radius_meters') final  double radiusMeters;
@override@JsonKey(name: 'tenant_id') final  String tenantId;

/// Create a copy of StopItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StopItemCopyWith<_StopItem> get copyWith => __$StopItemCopyWithImpl<_StopItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$StopItemToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StopItem&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.lat, lat) || other.lat == lat)&&(identical(other.lng, lng) || other.lng == lng)&&(identical(other.geohash, geohash) || other.geohash == geohash)&&(identical(other.radiusMeters, radiusMeters) || other.radiusMeters == radiusMeters)&&(identical(other.tenantId, tenantId) || other.tenantId == tenantId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,lat,lng,geohash,radiusMeters,tenantId);
}

@override
String toString() {
    return 'StopItem(id: $id, name: $name, lat: $lat, lng: $lng, geohash: $geohash, radiusMeters: $radiusMeters, tenantId: $tenantId)';
}


}

/// @nodoc
abstract mixin class _$StopItemCopyWith<$Res> implements $StopItemCopyWith<$Res> {
  factory _$StopItemCopyWith(_StopItem value, $Res Function(_StopItem) _then) = __$StopItemCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, double lat, double lng, String geohash,@JsonKey(name: 'radius_meters') double radiusMeters,@JsonKey(name: 'tenant_id') String tenantId
});




}
/// @nodoc
class __$StopItemCopyWithImpl<$Res>
    implements _$StopItemCopyWith<$Res> {
  __$StopItemCopyWithImpl(this._self, this._then);

  final _StopItem _self;
  final $Res Function(_StopItem) _then;

/// Create a copy of StopItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? lat = null,Object? lng = null,Object? geohash = null,Object? radiusMeters = null,Object? tenantId = null,}) {
  return _then(_StopItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,lat: null == lat ? _self.lat : lat // ignore: cast_nullable_to_non_nullable
as double,lng: null == lng ? _self.lng : lng // ignore: cast_nullable_to_non_nullable
as double,geohash: null == geohash ? _self.geohash : geohash // ignore: cast_nullable_to_non_nullable
as String,radiusMeters: null == radiusMeters ? _self.radiusMeters : radiusMeters // ignore: cast_nullable_to_non_nullable
as double,tenantId: null == tenantId ? _self.tenantId : tenantId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$RouteItem {

 String get id; String get name; String get code; String get color;@JsonKey(name: 'stop_ids') List<String> get stopIds; String get polyline;@JsonKey(name: 'distance_meters') double get distanceMeters;@JsonKey(name: 'is_active') bool get isActive;@JsonKey(name: 'tenant_id') String get tenantId;
/// Create a copy of RouteItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RouteItemCopyWith<RouteItem> get copyWith => _$RouteItemCopyWithImpl<RouteItem>(this as RouteItem, _$identity);

  /// Serializes this RouteItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as RouteItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RouteItem&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.code, _this.code) || other.code == _this.code)&&(identical(other.color, _this.color) || other.color == _this.color)&&const DeepCollectionEquality().equals(other.stopIds, _this.stopIds)&&(identical(other.polyline, _this.polyline) || other.polyline == _this.polyline)&&(identical(other.distanceMeters, _this.distanceMeters) || other.distanceMeters == _this.distanceMeters)&&(identical(other.isActive, _this.isActive) || other.isActive == _this.isActive)&&(identical(other.tenantId, _this.tenantId) || other.tenantId == _this.tenantId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RouteItem;
  return Object.hash(runtimeType,_this.id,_this.name,_this.code,_this.color,const DeepCollectionEquality().hash(_this.stopIds),_this.polyline,_this.distanceMeters,_this.isActive,_this.tenantId);
}

@override
String toString() {
  final _this = this as RouteItem;
  return 'RouteItem(id: ${_this.id}, name: ${_this.name}, code: ${_this.code}, color: ${_this.color}, stopIds: ${_this.stopIds}, polyline: ${_this.polyline}, distanceMeters: ${_this.distanceMeters}, isActive: ${_this.isActive}, tenantId: ${_this.tenantId})';
}


}

/// @nodoc
abstract mixin class $RouteItemCopyWith<$Res>  {
  factory $RouteItemCopyWith(RouteItem value, $Res Function(RouteItem) _then) = _$RouteItemCopyWithImpl;
@useResult
$Res call({
 String id, String name, String code, String color,@JsonKey(name: 'stop_ids') List<String> stopIds, String polyline,@JsonKey(name: 'distance_meters') double distanceMeters,@JsonKey(name: 'is_active') bool isActive,@JsonKey(name: 'tenant_id') String tenantId
});




}
/// @nodoc
class _$RouteItemCopyWithImpl<$Res>
    implements $RouteItemCopyWith<$Res> {
  _$RouteItemCopyWithImpl(this._self, this._then);

  final RouteItem _self;
  final $Res Function(RouteItem) _then;

/// Create a copy of RouteItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? code = null,Object? color = null,Object? stopIds = null,Object? polyline = null,Object? distanceMeters = null,Object? isActive = null,Object? tenantId = null,}) {
  return _then(RouteItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,color: null == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String,stopIds: null == stopIds ? _self.stopIds : stopIds // ignore: cast_nullable_to_non_nullable
as List<String>,polyline: null == polyline ? _self.polyline : polyline // ignore: cast_nullable_to_non_nullable
as String,distanceMeters: null == distanceMeters ? _self.distanceMeters : distanceMeters // ignore: cast_nullable_to_non_nullable
as double,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,tenantId: null == tenantId ? _self.tenantId : tenantId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [RouteItem].
extension RouteItemPatterns on RouteItem {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RouteItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RouteItem() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RouteItem value)  $default,){
final _that = this;
switch (_that) {
case _RouteItem():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RouteItem value)?  $default,){
final _that = this;
switch (_that) {
case _RouteItem() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String code,  String color, @JsonKey(name: 'stop_ids')  List<String> stopIds,  String polyline, @JsonKey(name: 'distance_meters')  double distanceMeters, @JsonKey(name: 'is_active')  bool isActive, @JsonKey(name: 'tenant_id')  String tenantId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RouteItem() when $default != null:
return $default(_that.id,_that.name,_that.code,_that.color,_that.stopIds,_that.polyline,_that.distanceMeters,_that.isActive,_that.tenantId);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String code,  String color, @JsonKey(name: 'stop_ids')  List<String> stopIds,  String polyline, @JsonKey(name: 'distance_meters')  double distanceMeters, @JsonKey(name: 'is_active')  bool isActive, @JsonKey(name: 'tenant_id')  String tenantId)  $default,) {final _that = this;
switch (_that) {
case _RouteItem():
return $default(_that.id,_that.name,_that.code,_that.color,_that.stopIds,_that.polyline,_that.distanceMeters,_that.isActive,_that.tenantId);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String code,  String color, @JsonKey(name: 'stop_ids')  List<String> stopIds,  String polyline, @JsonKey(name: 'distance_meters')  double distanceMeters, @JsonKey(name: 'is_active')  bool isActive, @JsonKey(name: 'tenant_id')  String tenantId)?  $default,) {final _that = this;
switch (_that) {
case _RouteItem() when $default != null:
return $default(_that.id,_that.name,_that.code,_that.color,_that.stopIds,_that.polyline,_that.distanceMeters,_that.isActive,_that.tenantId);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RouteItem implements RouteItem {
  const _RouteItem({required this.id, required this.name, this.code = 'R1', this.color = '#1D4ED8', @JsonKey(name: 'stop_ids')  List<String> stopIds = const <String>[], this.polyline = '', @JsonKey(name: 'distance_meters') this.distanceMeters = 0.0, @JsonKey(name: 'is_active') this.isActive = true, @JsonKey(name: 'tenant_id') this.tenantId = 'default'}): _stopIds = stopIds;
  factory _RouteItem.fromJson(Map<String, dynamic> json) => _$RouteItemFromJson(json);

@override final  String id;
@override final  String name;
@override@JsonKey() final  String code;
@override@JsonKey() final  String color;
 final  List<String> _stopIds;
@override@JsonKey(name: 'stop_ids') List<String> get stopIds {
  if (_stopIds is EqualUnmodifiableListView) return _stopIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_stopIds);
}

@override@JsonKey() final  String polyline;
@override@JsonKey(name: 'distance_meters') final  double distanceMeters;
@override@JsonKey(name: 'is_active') final  bool isActive;
@override@JsonKey(name: 'tenant_id') final  String tenantId;

/// Create a copy of RouteItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RouteItemCopyWith<_RouteItem> get copyWith => __$RouteItemCopyWithImpl<_RouteItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RouteItemToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RouteItem&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.code, code) || other.code == code)&&(identical(other.color, color) || other.color == color)&&const DeepCollectionEquality().equals(other.stopIds, _stopIds)&&(identical(other.polyline, polyline) || other.polyline == polyline)&&(identical(other.distanceMeters, distanceMeters) || other.distanceMeters == distanceMeters)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&(identical(other.tenantId, tenantId) || other.tenantId == tenantId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,code,color,const DeepCollectionEquality().hash(_stopIds),polyline,distanceMeters,isActive,tenantId);
}

@override
String toString() {
    return 'RouteItem(id: $id, name: $name, code: $code, color: $color, stopIds: $stopIds, polyline: $polyline, distanceMeters: $distanceMeters, isActive: $isActive, tenantId: $tenantId)';
}


}

/// @nodoc
abstract mixin class _$RouteItemCopyWith<$Res> implements $RouteItemCopyWith<$Res> {
  factory _$RouteItemCopyWith(_RouteItem value, $Res Function(_RouteItem) _then) = __$RouteItemCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String code, String color,@JsonKey(name: 'stop_ids') List<String> stopIds, String polyline,@JsonKey(name: 'distance_meters') double distanceMeters,@JsonKey(name: 'is_active') bool isActive,@JsonKey(name: 'tenant_id') String tenantId
});




}
/// @nodoc
class __$RouteItemCopyWithImpl<$Res>
    implements _$RouteItemCopyWith<$Res> {
  __$RouteItemCopyWithImpl(this._self, this._then);

  final _RouteItem _self;
  final $Res Function(_RouteItem) _then;

/// Create a copy of RouteItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? code = null,Object? color = null,Object? stopIds = null,Object? polyline = null,Object? distanceMeters = null,Object? isActive = null,Object? tenantId = null,}) {
  return _then(_RouteItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,color: null == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String,stopIds: null == stopIds ? _self._stopIds : stopIds // ignore: cast_nullable_to_non_nullable
as List<String>,polyline: null == polyline ? _self.polyline : polyline // ignore: cast_nullable_to_non_nullable
as String,distanceMeters: null == distanceMeters ? _self.distanceMeters : distanceMeters // ignore: cast_nullable_to_non_nullable
as double,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,tenantId: null == tenantId ? _self.tenantId : tenantId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$ScheduleItem {

 String get id;@JsonKey(name: 'route_id') String get routeId;@JsonKey(name: 'bus_id') String get busId;@JsonKey(name: 'driver_id') String get driverId;@JsonKey(name: 'days_of_week') List<int> get daysOfWeek;@JsonKey(name: 'start_time') String get startTime;@JsonKey(name: 'end_time') String get endTime;@JsonKey(name: 'is_active') bool get isActive;@JsonKey(name: 'tenant_id') String get tenantId;
/// Create a copy of ScheduleItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ScheduleItemCopyWith<ScheduleItem> get copyWith => _$ScheduleItemCopyWithImpl<ScheduleItem>(this as ScheduleItem, _$identity);

  /// Serializes this ScheduleItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ScheduleItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ScheduleItem&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.routeId, _this.routeId) || other.routeId == _this.routeId)&&(identical(other.busId, _this.busId) || other.busId == _this.busId)&&(identical(other.driverId, _this.driverId) || other.driverId == _this.driverId)&&const DeepCollectionEquality().equals(other.daysOfWeek, _this.daysOfWeek)&&(identical(other.startTime, _this.startTime) || other.startTime == _this.startTime)&&(identical(other.endTime, _this.endTime) || other.endTime == _this.endTime)&&(identical(other.isActive, _this.isActive) || other.isActive == _this.isActive)&&(identical(other.tenantId, _this.tenantId) || other.tenantId == _this.tenantId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ScheduleItem;
  return Object.hash(runtimeType,_this.id,_this.routeId,_this.busId,_this.driverId,const DeepCollectionEquality().hash(_this.daysOfWeek),_this.startTime,_this.endTime,_this.isActive,_this.tenantId);
}

@override
String toString() {
  final _this = this as ScheduleItem;
  return 'ScheduleItem(id: ${_this.id}, routeId: ${_this.routeId}, busId: ${_this.busId}, driverId: ${_this.driverId}, daysOfWeek: ${_this.daysOfWeek}, startTime: ${_this.startTime}, endTime: ${_this.endTime}, isActive: ${_this.isActive}, tenantId: ${_this.tenantId})';
}


}

/// @nodoc
abstract mixin class $ScheduleItemCopyWith<$Res>  {
  factory $ScheduleItemCopyWith(ScheduleItem value, $Res Function(ScheduleItem) _then) = _$ScheduleItemCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(name: 'route_id') String routeId,@JsonKey(name: 'bus_id') String busId,@JsonKey(name: 'driver_id') String driverId,@JsonKey(name: 'days_of_week') List<int> daysOfWeek,@JsonKey(name: 'start_time') String startTime,@JsonKey(name: 'end_time') String endTime,@JsonKey(name: 'is_active') bool isActive,@JsonKey(name: 'tenant_id') String tenantId
});




}
/// @nodoc
class _$ScheduleItemCopyWithImpl<$Res>
    implements $ScheduleItemCopyWith<$Res> {
  _$ScheduleItemCopyWithImpl(this._self, this._then);

  final ScheduleItem _self;
  final $Res Function(ScheduleItem) _then;

/// Create a copy of ScheduleItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? routeId = null,Object? busId = null,Object? driverId = null,Object? daysOfWeek = null,Object? startTime = null,Object? endTime = null,Object? isActive = null,Object? tenantId = null,}) {
  return _then(ScheduleItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,routeId: null == routeId ? _self.routeId : routeId // ignore: cast_nullable_to_non_nullable
as String,busId: null == busId ? _self.busId : busId // ignore: cast_nullable_to_non_nullable
as String,driverId: null == driverId ? _self.driverId : driverId // ignore: cast_nullable_to_non_nullable
as String,daysOfWeek: null == daysOfWeek ? _self.daysOfWeek : daysOfWeek // ignore: cast_nullable_to_non_nullable
as List<int>,startTime: null == startTime ? _self.startTime : startTime // ignore: cast_nullable_to_non_nullable
as String,endTime: null == endTime ? _self.endTime : endTime // ignore: cast_nullable_to_non_nullable
as String,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,tenantId: null == tenantId ? _self.tenantId : tenantId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ScheduleItem].
extension ScheduleItemPatterns on ScheduleItem {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ScheduleItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ScheduleItem() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ScheduleItem value)  $default,){
final _that = this;
switch (_that) {
case _ScheduleItem():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ScheduleItem value)?  $default,){
final _that = this;
switch (_that) {
case _ScheduleItem() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'route_id')  String routeId, @JsonKey(name: 'bus_id')  String busId, @JsonKey(name: 'driver_id')  String driverId, @JsonKey(name: 'days_of_week')  List<int> daysOfWeek, @JsonKey(name: 'start_time')  String startTime, @JsonKey(name: 'end_time')  String endTime, @JsonKey(name: 'is_active')  bool isActive, @JsonKey(name: 'tenant_id')  String tenantId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ScheduleItem() when $default != null:
return $default(_that.id,_that.routeId,_that.busId,_that.driverId,_that.daysOfWeek,_that.startTime,_that.endTime,_that.isActive,_that.tenantId);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'route_id')  String routeId, @JsonKey(name: 'bus_id')  String busId, @JsonKey(name: 'driver_id')  String driverId, @JsonKey(name: 'days_of_week')  List<int> daysOfWeek, @JsonKey(name: 'start_time')  String startTime, @JsonKey(name: 'end_time')  String endTime, @JsonKey(name: 'is_active')  bool isActive, @JsonKey(name: 'tenant_id')  String tenantId)  $default,) {final _that = this;
switch (_that) {
case _ScheduleItem():
return $default(_that.id,_that.routeId,_that.busId,_that.driverId,_that.daysOfWeek,_that.startTime,_that.endTime,_that.isActive,_that.tenantId);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(name: 'route_id')  String routeId, @JsonKey(name: 'bus_id')  String busId, @JsonKey(name: 'driver_id')  String driverId, @JsonKey(name: 'days_of_week')  List<int> daysOfWeek, @JsonKey(name: 'start_time')  String startTime, @JsonKey(name: 'end_time')  String endTime, @JsonKey(name: 'is_active')  bool isActive, @JsonKey(name: 'tenant_id')  String tenantId)?  $default,) {final _that = this;
switch (_that) {
case _ScheduleItem() when $default != null:
return $default(_that.id,_that.routeId,_that.busId,_that.driverId,_that.daysOfWeek,_that.startTime,_that.endTime,_that.isActive,_that.tenantId);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ScheduleItem implements ScheduleItem {
  const _ScheduleItem({required this.id, @JsonKey(name: 'route_id') required this.routeId, @JsonKey(name: 'bus_id') required this.busId, @JsonKey(name: 'driver_id') required this.driverId, @JsonKey(name: 'days_of_week')  List<int> daysOfWeek = const <int>[], @JsonKey(name: 'start_time') required this.startTime, @JsonKey(name: 'end_time') required this.endTime, @JsonKey(name: 'is_active') this.isActive = true, @JsonKey(name: 'tenant_id') this.tenantId = 'default'}): _daysOfWeek = daysOfWeek;
  factory _ScheduleItem.fromJson(Map<String, dynamic> json) => _$ScheduleItemFromJson(json);

@override final  String id;
@override@JsonKey(name: 'route_id') final  String routeId;
@override@JsonKey(name: 'bus_id') final  String busId;
@override@JsonKey(name: 'driver_id') final  String driverId;
 final  List<int> _daysOfWeek;
@override@JsonKey(name: 'days_of_week') List<int> get daysOfWeek {
  if (_daysOfWeek is EqualUnmodifiableListView) return _daysOfWeek;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_daysOfWeek);
}

@override@JsonKey(name: 'start_time') final  String startTime;
@override@JsonKey(name: 'end_time') final  String endTime;
@override@JsonKey(name: 'is_active') final  bool isActive;
@override@JsonKey(name: 'tenant_id') final  String tenantId;

/// Create a copy of ScheduleItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ScheduleItemCopyWith<_ScheduleItem> get copyWith => __$ScheduleItemCopyWithImpl<_ScheduleItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ScheduleItemToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ScheduleItem&&(identical(other.id, id) || other.id == id)&&(identical(other.routeId, routeId) || other.routeId == routeId)&&(identical(other.busId, busId) || other.busId == busId)&&(identical(other.driverId, driverId) || other.driverId == driverId)&&const DeepCollectionEquality().equals(other.daysOfWeek, _daysOfWeek)&&(identical(other.startTime, startTime) || other.startTime == startTime)&&(identical(other.endTime, endTime) || other.endTime == endTime)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&(identical(other.tenantId, tenantId) || other.tenantId == tenantId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,routeId,busId,driverId,const DeepCollectionEquality().hash(_daysOfWeek),startTime,endTime,isActive,tenantId);
}

@override
String toString() {
    return 'ScheduleItem(id: $id, routeId: $routeId, busId: $busId, driverId: $driverId, daysOfWeek: $daysOfWeek, startTime: $startTime, endTime: $endTime, isActive: $isActive, tenantId: $tenantId)';
}


}

/// @nodoc
abstract mixin class _$ScheduleItemCopyWith<$Res> implements $ScheduleItemCopyWith<$Res> {
  factory _$ScheduleItemCopyWith(_ScheduleItem value, $Res Function(_ScheduleItem) _then) = __$ScheduleItemCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(name: 'route_id') String routeId,@JsonKey(name: 'bus_id') String busId,@JsonKey(name: 'driver_id') String driverId,@JsonKey(name: 'days_of_week') List<int> daysOfWeek,@JsonKey(name: 'start_time') String startTime,@JsonKey(name: 'end_time') String endTime,@JsonKey(name: 'is_active') bool isActive,@JsonKey(name: 'tenant_id') String tenantId
});




}
/// @nodoc
class __$ScheduleItemCopyWithImpl<$Res>
    implements _$ScheduleItemCopyWith<$Res> {
  __$ScheduleItemCopyWithImpl(this._self, this._then);

  final _ScheduleItem _self;
  final $Res Function(_ScheduleItem) _then;

/// Create a copy of ScheduleItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? routeId = null,Object? busId = null,Object? driverId = null,Object? daysOfWeek = null,Object? startTime = null,Object? endTime = null,Object? isActive = null,Object? tenantId = null,}) {
  return _then(_ScheduleItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,routeId: null == routeId ? _self.routeId : routeId // ignore: cast_nullable_to_non_nullable
as String,busId: null == busId ? _self.busId : busId // ignore: cast_nullable_to_non_nullable
as String,driverId: null == driverId ? _self.driverId : driverId // ignore: cast_nullable_to_non_nullable
as String,daysOfWeek: null == daysOfWeek ? _self._daysOfWeek : daysOfWeek // ignore: cast_nullable_to_non_nullable
as List<int>,startTime: null == startTime ? _self.startTime : startTime // ignore: cast_nullable_to_non_nullable
as String,endTime: null == endTime ? _self.endTime : endTime // ignore: cast_nullable_to_non_nullable
as String,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,tenantId: null == tenantId ? _self.tenantId : tenantId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$StopArrival {

@JsonKey(name: 'stop_id') String get stopId;@JsonKey(name: 'arrived_at') String get arrivedAt;@JsonKey(name: 'delay_seconds') int get delaySeconds;
/// Create a copy of StopArrival
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StopArrivalCopyWith<StopArrival> get copyWith => _$StopArrivalCopyWithImpl<StopArrival>(this as StopArrival, _$identity);

  /// Serializes this StopArrival to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as StopArrival;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StopArrival&&(identical(other.stopId, _this.stopId) || other.stopId == _this.stopId)&&(identical(other.arrivedAt, _this.arrivedAt) || other.arrivedAt == _this.arrivedAt)&&(identical(other.delaySeconds, _this.delaySeconds) || other.delaySeconds == _this.delaySeconds));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as StopArrival;
  return Object.hash(runtimeType,_this.stopId,_this.arrivedAt,_this.delaySeconds);
}

@override
String toString() {
  final _this = this as StopArrival;
  return 'StopArrival(stopId: ${_this.stopId}, arrivedAt: ${_this.arrivedAt}, delaySeconds: ${_this.delaySeconds})';
}


}

/// @nodoc
abstract mixin class $StopArrivalCopyWith<$Res>  {
  factory $StopArrivalCopyWith(StopArrival value, $Res Function(StopArrival) _then) = _$StopArrivalCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'stop_id') String stopId,@JsonKey(name: 'arrived_at') String arrivedAt,@JsonKey(name: 'delay_seconds') int delaySeconds
});




}
/// @nodoc
class _$StopArrivalCopyWithImpl<$Res>
    implements $StopArrivalCopyWith<$Res> {
  _$StopArrivalCopyWithImpl(this._self, this._then);

  final StopArrival _self;
  final $Res Function(StopArrival) _then;

/// Create a copy of StopArrival
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? stopId = null,Object? arrivedAt = null,Object? delaySeconds = null,}) {
  return _then(StopArrival(
stopId: null == stopId ? _self.stopId : stopId // ignore: cast_nullable_to_non_nullable
as String,arrivedAt: null == arrivedAt ? _self.arrivedAt : arrivedAt // ignore: cast_nullable_to_non_nullable
as String,delaySeconds: null == delaySeconds ? _self.delaySeconds : delaySeconds // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [StopArrival].
extension StopArrivalPatterns on StopArrival {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StopArrival value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StopArrival() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StopArrival value)  $default,){
final _that = this;
switch (_that) {
case _StopArrival():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StopArrival value)?  $default,){
final _that = this;
switch (_that) {
case _StopArrival() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'stop_id')  String stopId, @JsonKey(name: 'arrived_at')  String arrivedAt, @JsonKey(name: 'delay_seconds')  int delaySeconds)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StopArrival() when $default != null:
return $default(_that.stopId,_that.arrivedAt,_that.delaySeconds);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'stop_id')  String stopId, @JsonKey(name: 'arrived_at')  String arrivedAt, @JsonKey(name: 'delay_seconds')  int delaySeconds)  $default,) {final _that = this;
switch (_that) {
case _StopArrival():
return $default(_that.stopId,_that.arrivedAt,_that.delaySeconds);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'stop_id')  String stopId, @JsonKey(name: 'arrived_at')  String arrivedAt, @JsonKey(name: 'delay_seconds')  int delaySeconds)?  $default,) {final _that = this;
switch (_that) {
case _StopArrival() when $default != null:
return $default(_that.stopId,_that.arrivedAt,_that.delaySeconds);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _StopArrival implements StopArrival {
  const _StopArrival({@JsonKey(name: 'stop_id') required this.stopId, @JsonKey(name: 'arrived_at') required this.arrivedAt, @JsonKey(name: 'delay_seconds') this.delaySeconds = 0});
  factory _StopArrival.fromJson(Map<String, dynamic> json) => _$StopArrivalFromJson(json);

@override@JsonKey(name: 'stop_id') final  String stopId;
@override@JsonKey(name: 'arrived_at') final  String arrivedAt;
@override@JsonKey(name: 'delay_seconds') final  int delaySeconds;

/// Create a copy of StopArrival
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StopArrivalCopyWith<_StopArrival> get copyWith => __$StopArrivalCopyWithImpl<_StopArrival>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$StopArrivalToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StopArrival&&(identical(other.stopId, stopId) || other.stopId == stopId)&&(identical(other.arrivedAt, arrivedAt) || other.arrivedAt == arrivedAt)&&(identical(other.delaySeconds, delaySeconds) || other.delaySeconds == delaySeconds));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,stopId,arrivedAt,delaySeconds);
}

@override
String toString() {
    return 'StopArrival(stopId: $stopId, arrivedAt: $arrivedAt, delaySeconds: $delaySeconds)';
}


}

/// @nodoc
abstract mixin class _$StopArrivalCopyWith<$Res> implements $StopArrivalCopyWith<$Res> {
  factory _$StopArrivalCopyWith(_StopArrival value, $Res Function(_StopArrival) _then) = __$StopArrivalCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'stop_id') String stopId,@JsonKey(name: 'arrived_at') String arrivedAt,@JsonKey(name: 'delay_seconds') int delaySeconds
});




}
/// @nodoc
class __$StopArrivalCopyWithImpl<$Res>
    implements _$StopArrivalCopyWith<$Res> {
  __$StopArrivalCopyWithImpl(this._self, this._then);

  final _StopArrival _self;
  final $Res Function(_StopArrival) _then;

/// Create a copy of StopArrival
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? stopId = null,Object? arrivedAt = null,Object? delaySeconds = null,}) {
  return _then(_StopArrival(
stopId: null == stopId ? _self.stopId : stopId // ignore: cast_nullable_to_non_nullable
as String,arrivedAt: null == arrivedAt ? _self.arrivedAt : arrivedAt // ignore: cast_nullable_to_non_nullable
as String,delaySeconds: null == delaySeconds ? _self.delaySeconds : delaySeconds // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$TripItem {

 String get id;@JsonKey(name: 'schedule_id') String? get scheduleId;@JsonKey(name: 'bus_id') String get busId;@JsonKey(name: 'driver_id') String get driverId;@JsonKey(name: 'route_id') String get routeId; String get status;@JsonKey(name: 'started_at') String? get startedAt;@JsonKey(name: 'ended_at') String? get endedAt;@JsonKey(name: 'stop_arrivals') List<StopArrival> get stopArrivals;@JsonKey(name: 'delay_minutes') int get delayMinutes;
/// Create a copy of TripItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TripItemCopyWith<TripItem> get copyWith => _$TripItemCopyWithImpl<TripItem>(this as TripItem, _$identity);

  /// Serializes this TripItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TripItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TripItem&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.scheduleId, _this.scheduleId) || other.scheduleId == _this.scheduleId)&&(identical(other.busId, _this.busId) || other.busId == _this.busId)&&(identical(other.driverId, _this.driverId) || other.driverId == _this.driverId)&&(identical(other.routeId, _this.routeId) || other.routeId == _this.routeId)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.startedAt, _this.startedAt) || other.startedAt == _this.startedAt)&&(identical(other.endedAt, _this.endedAt) || other.endedAt == _this.endedAt)&&const DeepCollectionEquality().equals(other.stopArrivals, _this.stopArrivals)&&(identical(other.delayMinutes, _this.delayMinutes) || other.delayMinutes == _this.delayMinutes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TripItem;
  return Object.hash(runtimeType,_this.id,_this.scheduleId,_this.busId,_this.driverId,_this.routeId,_this.status,_this.startedAt,_this.endedAt,const DeepCollectionEquality().hash(_this.stopArrivals),_this.delayMinutes);
}

@override
String toString() {
  final _this = this as TripItem;
  return 'TripItem(id: ${_this.id}, scheduleId: ${_this.scheduleId}, busId: ${_this.busId}, driverId: ${_this.driverId}, routeId: ${_this.routeId}, status: ${_this.status}, startedAt: ${_this.startedAt}, endedAt: ${_this.endedAt}, stopArrivals: ${_this.stopArrivals}, delayMinutes: ${_this.delayMinutes})';
}


}

/// @nodoc
abstract mixin class $TripItemCopyWith<$Res>  {
  factory $TripItemCopyWith(TripItem value, $Res Function(TripItem) _then) = _$TripItemCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(name: 'schedule_id') String? scheduleId,@JsonKey(name: 'bus_id') String busId,@JsonKey(name: 'driver_id') String driverId,@JsonKey(name: 'route_id') String routeId, String status,@JsonKey(name: 'started_at') String? startedAt,@JsonKey(name: 'ended_at') String? endedAt,@JsonKey(name: 'stop_arrivals') List<StopArrival> stopArrivals,@JsonKey(name: 'delay_minutes') int delayMinutes
});




}
/// @nodoc
class _$TripItemCopyWithImpl<$Res>
    implements $TripItemCopyWith<$Res> {
  _$TripItemCopyWithImpl(this._self, this._then);

  final TripItem _self;
  final $Res Function(TripItem) _then;

/// Create a copy of TripItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? scheduleId = freezed,Object? busId = null,Object? driverId = null,Object? routeId = null,Object? status = null,Object? startedAt = freezed,Object? endedAt = freezed,Object? stopArrivals = null,Object? delayMinutes = null,}) {
  return _then(TripItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,scheduleId: freezed == scheduleId ? _self.scheduleId : scheduleId // ignore: cast_nullable_to_non_nullable
as String?,busId: null == busId ? _self.busId : busId // ignore: cast_nullable_to_non_nullable
as String,driverId: null == driverId ? _self.driverId : driverId // ignore: cast_nullable_to_non_nullable
as String,routeId: null == routeId ? _self.routeId : routeId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,startedAt: freezed == startedAt ? _self.startedAt : startedAt // ignore: cast_nullable_to_non_nullable
as String?,endedAt: freezed == endedAt ? _self.endedAt : endedAt // ignore: cast_nullable_to_non_nullable
as String?,stopArrivals: null == stopArrivals ? _self.stopArrivals : stopArrivals // ignore: cast_nullable_to_non_nullable
as List<StopArrival>,delayMinutes: null == delayMinutes ? _self.delayMinutes : delayMinutes // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [TripItem].
extension TripItemPatterns on TripItem {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TripItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TripItem() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TripItem value)  $default,){
final _that = this;
switch (_that) {
case _TripItem():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TripItem value)?  $default,){
final _that = this;
switch (_that) {
case _TripItem() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'schedule_id')  String? scheduleId, @JsonKey(name: 'bus_id')  String busId, @JsonKey(name: 'driver_id')  String driverId, @JsonKey(name: 'route_id')  String routeId,  String status, @JsonKey(name: 'started_at')  String? startedAt, @JsonKey(name: 'ended_at')  String? endedAt, @JsonKey(name: 'stop_arrivals')  List<StopArrival> stopArrivals, @JsonKey(name: 'delay_minutes')  int delayMinutes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TripItem() when $default != null:
return $default(_that.id,_that.scheduleId,_that.busId,_that.driverId,_that.routeId,_that.status,_that.startedAt,_that.endedAt,_that.stopArrivals,_that.delayMinutes);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'schedule_id')  String? scheduleId, @JsonKey(name: 'bus_id')  String busId, @JsonKey(name: 'driver_id')  String driverId, @JsonKey(name: 'route_id')  String routeId,  String status, @JsonKey(name: 'started_at')  String? startedAt, @JsonKey(name: 'ended_at')  String? endedAt, @JsonKey(name: 'stop_arrivals')  List<StopArrival> stopArrivals, @JsonKey(name: 'delay_minutes')  int delayMinutes)  $default,) {final _that = this;
switch (_that) {
case _TripItem():
return $default(_that.id,_that.scheduleId,_that.busId,_that.driverId,_that.routeId,_that.status,_that.startedAt,_that.endedAt,_that.stopArrivals,_that.delayMinutes);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(name: 'schedule_id')  String? scheduleId, @JsonKey(name: 'bus_id')  String busId, @JsonKey(name: 'driver_id')  String driverId, @JsonKey(name: 'route_id')  String routeId,  String status, @JsonKey(name: 'started_at')  String? startedAt, @JsonKey(name: 'ended_at')  String? endedAt, @JsonKey(name: 'stop_arrivals')  List<StopArrival> stopArrivals, @JsonKey(name: 'delay_minutes')  int delayMinutes)?  $default,) {final _that = this;
switch (_that) {
case _TripItem() when $default != null:
return $default(_that.id,_that.scheduleId,_that.busId,_that.driverId,_that.routeId,_that.status,_that.startedAt,_that.endedAt,_that.stopArrivals,_that.delayMinutes);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TripItem implements TripItem {
  const _TripItem({required this.id, @JsonKey(name: 'schedule_id') this.scheduleId, @JsonKey(name: 'bus_id') required this.busId, @JsonKey(name: 'driver_id') required this.driverId, @JsonKey(name: 'route_id') required this.routeId, this.status = 'scheduled', @JsonKey(name: 'started_at') this.startedAt, @JsonKey(name: 'ended_at') this.endedAt, @JsonKey(name: 'stop_arrivals')  List<StopArrival> stopArrivals = const <StopArrival>[], @JsonKey(name: 'delay_minutes') this.delayMinutes = 0}): _stopArrivals = stopArrivals;
  factory _TripItem.fromJson(Map<String, dynamic> json) => _$TripItemFromJson(json);

@override final  String id;
@override@JsonKey(name: 'schedule_id') final  String? scheduleId;
@override@JsonKey(name: 'bus_id') final  String busId;
@override@JsonKey(name: 'driver_id') final  String driverId;
@override@JsonKey(name: 'route_id') final  String routeId;
@override@JsonKey() final  String status;
@override@JsonKey(name: 'started_at') final  String? startedAt;
@override@JsonKey(name: 'ended_at') final  String? endedAt;
 final  List<StopArrival> _stopArrivals;
@override@JsonKey(name: 'stop_arrivals') List<StopArrival> get stopArrivals {
  if (_stopArrivals is EqualUnmodifiableListView) return _stopArrivals;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_stopArrivals);
}

@override@JsonKey(name: 'delay_minutes') final  int delayMinutes;

/// Create a copy of TripItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TripItemCopyWith<_TripItem> get copyWith => __$TripItemCopyWithImpl<_TripItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TripItemToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TripItem&&(identical(other.id, id) || other.id == id)&&(identical(other.scheduleId, scheduleId) || other.scheduleId == scheduleId)&&(identical(other.busId, busId) || other.busId == busId)&&(identical(other.driverId, driverId) || other.driverId == driverId)&&(identical(other.routeId, routeId) || other.routeId == routeId)&&(identical(other.status, status) || other.status == status)&&(identical(other.startedAt, startedAt) || other.startedAt == startedAt)&&(identical(other.endedAt, endedAt) || other.endedAt == endedAt)&&const DeepCollectionEquality().equals(other.stopArrivals, _stopArrivals)&&(identical(other.delayMinutes, delayMinutes) || other.delayMinutes == delayMinutes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,scheduleId,busId,driverId,routeId,status,startedAt,endedAt,const DeepCollectionEquality().hash(_stopArrivals),delayMinutes);
}

@override
String toString() {
    return 'TripItem(id: $id, scheduleId: $scheduleId, busId: $busId, driverId: $driverId, routeId: $routeId, status: $status, startedAt: $startedAt, endedAt: $endedAt, stopArrivals: $stopArrivals, delayMinutes: $delayMinutes)';
}


}

/// @nodoc
abstract mixin class _$TripItemCopyWith<$Res> implements $TripItemCopyWith<$Res> {
  factory _$TripItemCopyWith(_TripItem value, $Res Function(_TripItem) _then) = __$TripItemCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(name: 'schedule_id') String? scheduleId,@JsonKey(name: 'bus_id') String busId,@JsonKey(name: 'driver_id') String driverId,@JsonKey(name: 'route_id') String routeId, String status,@JsonKey(name: 'started_at') String? startedAt,@JsonKey(name: 'ended_at') String? endedAt,@JsonKey(name: 'stop_arrivals') List<StopArrival> stopArrivals,@JsonKey(name: 'delay_minutes') int delayMinutes
});




}
/// @nodoc
class __$TripItemCopyWithImpl<$Res>
    implements _$TripItemCopyWith<$Res> {
  __$TripItemCopyWithImpl(this._self, this._then);

  final _TripItem _self;
  final $Res Function(_TripItem) _then;

/// Create a copy of TripItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? scheduleId = freezed,Object? busId = null,Object? driverId = null,Object? routeId = null,Object? status = null,Object? startedAt = freezed,Object? endedAt = freezed,Object? stopArrivals = null,Object? delayMinutes = null,}) {
  return _then(_TripItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,scheduleId: freezed == scheduleId ? _self.scheduleId : scheduleId // ignore: cast_nullable_to_non_nullable
as String?,busId: null == busId ? _self.busId : busId // ignore: cast_nullable_to_non_nullable
as String,driverId: null == driverId ? _self.driverId : driverId // ignore: cast_nullable_to_non_nullable
as String,routeId: null == routeId ? _self.routeId : routeId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,startedAt: freezed == startedAt ? _self.startedAt : startedAt // ignore: cast_nullable_to_non_nullable
as String?,endedAt: freezed == endedAt ? _self.endedAt : endedAt // ignore: cast_nullable_to_non_nullable
as String?,stopArrivals: null == stopArrivals ? _self._stopArrivals : stopArrivals // ignore: cast_nullable_to_non_nullable
as List<StopArrival>,delayMinutes: null == delayMinutes ? _self.delayMinutes : delayMinutes // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$LiveBusLocation {

 String get busId; double get lat; double get lng; double get speed; double get heading; double get accuracy; String? get tripId; String? get routeId; String? get nextStopId; String get occupancy; String get status; int get ts;
/// Create a copy of LiveBusLocation
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LiveBusLocationCopyWith<LiveBusLocation> get copyWith => _$LiveBusLocationCopyWithImpl<LiveBusLocation>(this as LiveBusLocation, _$identity);

  /// Serializes this LiveBusLocation to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as LiveBusLocation;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LiveBusLocation&&(identical(other.busId, _this.busId) || other.busId == _this.busId)&&(identical(other.lat, _this.lat) || other.lat == _this.lat)&&(identical(other.lng, _this.lng) || other.lng == _this.lng)&&(identical(other.speed, _this.speed) || other.speed == _this.speed)&&(identical(other.heading, _this.heading) || other.heading == _this.heading)&&(identical(other.accuracy, _this.accuracy) || other.accuracy == _this.accuracy)&&(identical(other.tripId, _this.tripId) || other.tripId == _this.tripId)&&(identical(other.routeId, _this.routeId) || other.routeId == _this.routeId)&&(identical(other.nextStopId, _this.nextStopId) || other.nextStopId == _this.nextStopId)&&(identical(other.occupancy, _this.occupancy) || other.occupancy == _this.occupancy)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.ts, _this.ts) || other.ts == _this.ts));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as LiveBusLocation;
  return Object.hash(runtimeType,_this.busId,_this.lat,_this.lng,_this.speed,_this.heading,_this.accuracy,_this.tripId,_this.routeId,_this.nextStopId,_this.occupancy,_this.status,_this.ts);
}

@override
String toString() {
  final _this = this as LiveBusLocation;
  return 'LiveBusLocation(busId: ${_this.busId}, lat: ${_this.lat}, lng: ${_this.lng}, speed: ${_this.speed}, heading: ${_this.heading}, accuracy: ${_this.accuracy}, tripId: ${_this.tripId}, routeId: ${_this.routeId}, nextStopId: ${_this.nextStopId}, occupancy: ${_this.occupancy}, status: ${_this.status}, ts: ${_this.ts})';
}


}

/// @nodoc
abstract mixin class $LiveBusLocationCopyWith<$Res>  {
  factory $LiveBusLocationCopyWith(LiveBusLocation value, $Res Function(LiveBusLocation) _then) = _$LiveBusLocationCopyWithImpl;
@useResult
$Res call({
 String busId, double lat, double lng, double speed, double heading, double accuracy, String? tripId, String? routeId, String? nextStopId, String occupancy, String status, int ts
});




}
/// @nodoc
class _$LiveBusLocationCopyWithImpl<$Res>
    implements $LiveBusLocationCopyWith<$Res> {
  _$LiveBusLocationCopyWithImpl(this._self, this._then);

  final LiveBusLocation _self;
  final $Res Function(LiveBusLocation) _then;

/// Create a copy of LiveBusLocation
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? busId = null,Object? lat = null,Object? lng = null,Object? speed = null,Object? heading = null,Object? accuracy = null,Object? tripId = freezed,Object? routeId = freezed,Object? nextStopId = freezed,Object? occupancy = null,Object? status = null,Object? ts = null,}) {
  return _then(LiveBusLocation(
busId: null == busId ? _self.busId : busId // ignore: cast_nullable_to_non_nullable
as String,lat: null == lat ? _self.lat : lat // ignore: cast_nullable_to_non_nullable
as double,lng: null == lng ? _self.lng : lng // ignore: cast_nullable_to_non_nullable
as double,speed: null == speed ? _self.speed : speed // ignore: cast_nullable_to_non_nullable
as double,heading: null == heading ? _self.heading : heading // ignore: cast_nullable_to_non_nullable
as double,accuracy: null == accuracy ? _self.accuracy : accuracy // ignore: cast_nullable_to_non_nullable
as double,tripId: freezed == tripId ? _self.tripId : tripId // ignore: cast_nullable_to_non_nullable
as String?,routeId: freezed == routeId ? _self.routeId : routeId // ignore: cast_nullable_to_non_nullable
as String?,nextStopId: freezed == nextStopId ? _self.nextStopId : nextStopId // ignore: cast_nullable_to_non_nullable
as String?,occupancy: null == occupancy ? _self.occupancy : occupancy // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,ts: null == ts ? _self.ts : ts // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [LiveBusLocation].
extension LiveBusLocationPatterns on LiveBusLocation {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LiveBusLocation value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LiveBusLocation() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LiveBusLocation value)  $default,){
final _that = this;
switch (_that) {
case _LiveBusLocation():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LiveBusLocation value)?  $default,){
final _that = this;
switch (_that) {
case _LiveBusLocation() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String busId,  double lat,  double lng,  double speed,  double heading,  double accuracy,  String? tripId,  String? routeId,  String? nextStopId,  String occupancy,  String status,  int ts)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LiveBusLocation() when $default != null:
return $default(_that.busId,_that.lat,_that.lng,_that.speed,_that.heading,_that.accuracy,_that.tripId,_that.routeId,_that.nextStopId,_that.occupancy,_that.status,_that.ts);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String busId,  double lat,  double lng,  double speed,  double heading,  double accuracy,  String? tripId,  String? routeId,  String? nextStopId,  String occupancy,  String status,  int ts)  $default,) {final _that = this;
switch (_that) {
case _LiveBusLocation():
return $default(_that.busId,_that.lat,_that.lng,_that.speed,_that.heading,_that.accuracy,_that.tripId,_that.routeId,_that.nextStopId,_that.occupancy,_that.status,_that.ts);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String busId,  double lat,  double lng,  double speed,  double heading,  double accuracy,  String? tripId,  String? routeId,  String? nextStopId,  String occupancy,  String status,  int ts)?  $default,) {final _that = this;
switch (_that) {
case _LiveBusLocation() when $default != null:
return $default(_that.busId,_that.lat,_that.lng,_that.speed,_that.heading,_that.accuracy,_that.tripId,_that.routeId,_that.nextStopId,_that.occupancy,_that.status,_that.ts);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _LiveBusLocation implements LiveBusLocation {
  const _LiveBusLocation({required this.busId, required this.lat, required this.lng, this.speed = 0.0, this.heading = 0.0, this.accuracy = 10.0, this.tripId, this.routeId, this.nextStopId, this.occupancy = 'low', this.status = 'running', this.ts = 0});
  factory _LiveBusLocation.fromJson(Map<String, dynamic> json) => _$LiveBusLocationFromJson(json);

@override final  String busId;
@override final  double lat;
@override final  double lng;
@override@JsonKey() final  double speed;
@override@JsonKey() final  double heading;
@override@JsonKey() final  double accuracy;
@override final  String? tripId;
@override final  String? routeId;
@override final  String? nextStopId;
@override@JsonKey() final  String occupancy;
@override@JsonKey() final  String status;
@override@JsonKey() final  int ts;

/// Create a copy of LiveBusLocation
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LiveBusLocationCopyWith<_LiveBusLocation> get copyWith => __$LiveBusLocationCopyWithImpl<_LiveBusLocation>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LiveBusLocationToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LiveBusLocation&&(identical(other.busId, busId) || other.busId == busId)&&(identical(other.lat, lat) || other.lat == lat)&&(identical(other.lng, lng) || other.lng == lng)&&(identical(other.speed, speed) || other.speed == speed)&&(identical(other.heading, heading) || other.heading == heading)&&(identical(other.accuracy, accuracy) || other.accuracy == accuracy)&&(identical(other.tripId, tripId) || other.tripId == tripId)&&(identical(other.routeId, routeId) || other.routeId == routeId)&&(identical(other.nextStopId, nextStopId) || other.nextStopId == nextStopId)&&(identical(other.occupancy, occupancy) || other.occupancy == occupancy)&&(identical(other.status, status) || other.status == status)&&(identical(other.ts, ts) || other.ts == ts));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,busId,lat,lng,speed,heading,accuracy,tripId,routeId,nextStopId,occupancy,status,ts);
}

@override
String toString() {
    return 'LiveBusLocation(busId: $busId, lat: $lat, lng: $lng, speed: $speed, heading: $heading, accuracy: $accuracy, tripId: $tripId, routeId: $routeId, nextStopId: $nextStopId, occupancy: $occupancy, status: $status, ts: $ts)';
}


}

/// @nodoc
abstract mixin class _$LiveBusLocationCopyWith<$Res> implements $LiveBusLocationCopyWith<$Res> {
  factory _$LiveBusLocationCopyWith(_LiveBusLocation value, $Res Function(_LiveBusLocation) _then) = __$LiveBusLocationCopyWithImpl;
@override @useResult
$Res call({
 String busId, double lat, double lng, double speed, double heading, double accuracy, String? tripId, String? routeId, String? nextStopId, String occupancy, String status, int ts
});




}
/// @nodoc
class __$LiveBusLocationCopyWithImpl<$Res>
    implements _$LiveBusLocationCopyWith<$Res> {
  __$LiveBusLocationCopyWithImpl(this._self, this._then);

  final _LiveBusLocation _self;
  final $Res Function(_LiveBusLocation) _then;

/// Create a copy of LiveBusLocation
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? busId = null,Object? lat = null,Object? lng = null,Object? speed = null,Object? heading = null,Object? accuracy = null,Object? tripId = freezed,Object? routeId = freezed,Object? nextStopId = freezed,Object? occupancy = null,Object? status = null,Object? ts = null,}) {
  return _then(_LiveBusLocation(
busId: null == busId ? _self.busId : busId // ignore: cast_nullable_to_non_nullable
as String,lat: null == lat ? _self.lat : lat // ignore: cast_nullable_to_non_nullable
as double,lng: null == lng ? _self.lng : lng // ignore: cast_nullable_to_non_nullable
as double,speed: null == speed ? _self.speed : speed // ignore: cast_nullable_to_non_nullable
as double,heading: null == heading ? _self.heading : heading // ignore: cast_nullable_to_non_nullable
as double,accuracy: null == accuracy ? _self.accuracy : accuracy // ignore: cast_nullable_to_non_nullable
as double,tripId: freezed == tripId ? _self.tripId : tripId // ignore: cast_nullable_to_non_nullable
as String?,routeId: freezed == routeId ? _self.routeId : routeId // ignore: cast_nullable_to_non_nullable
as String?,nextStopId: freezed == nextStopId ? _self.nextStopId : nextStopId // ignore: cast_nullable_to_non_nullable
as String?,occupancy: null == occupancy ? _self.occupancy : occupancy // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,ts: null == ts ? _self.ts : ts // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$AlertItem {

 String get id; String get type;@JsonKey(name: 'trip_id') String? get tripId;@JsonKey(name: 'bus_id') String? get busId;@JsonKey(name: 'route_id') String? get routeId; String get message;@JsonKey(name: 'created_at') String get createdAt; bool get resolved;
/// Create a copy of AlertItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AlertItemCopyWith<AlertItem> get copyWith => _$AlertItemCopyWithImpl<AlertItem>(this as AlertItem, _$identity);

  /// Serializes this AlertItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AlertItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AlertItem&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.tripId, _this.tripId) || other.tripId == _this.tripId)&&(identical(other.busId, _this.busId) || other.busId == _this.busId)&&(identical(other.routeId, _this.routeId) || other.routeId == _this.routeId)&&(identical(other.message, _this.message) || other.message == _this.message)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.resolved, _this.resolved) || other.resolved == _this.resolved));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AlertItem;
  return Object.hash(runtimeType,_this.id,_this.type,_this.tripId,_this.busId,_this.routeId,_this.message,_this.createdAt,_this.resolved);
}

@override
String toString() {
  final _this = this as AlertItem;
  return 'AlertItem(id: ${_this.id}, type: ${_this.type}, tripId: ${_this.tripId}, busId: ${_this.busId}, routeId: ${_this.routeId}, message: ${_this.message}, createdAt: ${_this.createdAt}, resolved: ${_this.resolved})';
}


}

/// @nodoc
abstract mixin class $AlertItemCopyWith<$Res>  {
  factory $AlertItemCopyWith(AlertItem value, $Res Function(AlertItem) _then) = _$AlertItemCopyWithImpl;
@useResult
$Res call({
 String id, String type,@JsonKey(name: 'trip_id') String? tripId,@JsonKey(name: 'bus_id') String? busId,@JsonKey(name: 'route_id') String? routeId, String message,@JsonKey(name: 'created_at') String createdAt, bool resolved
});




}
/// @nodoc
class _$AlertItemCopyWithImpl<$Res>
    implements $AlertItemCopyWith<$Res> {
  _$AlertItemCopyWithImpl(this._self, this._then);

  final AlertItem _self;
  final $Res Function(AlertItem) _then;

/// Create a copy of AlertItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? type = null,Object? tripId = freezed,Object? busId = freezed,Object? routeId = freezed,Object? message = null,Object? createdAt = null,Object? resolved = null,}) {
  return _then(AlertItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,tripId: freezed == tripId ? _self.tripId : tripId // ignore: cast_nullable_to_non_nullable
as String?,busId: freezed == busId ? _self.busId : busId // ignore: cast_nullable_to_non_nullable
as String?,routeId: freezed == routeId ? _self.routeId : routeId // ignore: cast_nullable_to_non_nullable
as String?,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String,resolved: null == resolved ? _self.resolved : resolved // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [AlertItem].
extension AlertItemPatterns on AlertItem {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AlertItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AlertItem() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AlertItem value)  $default,){
final _that = this;
switch (_that) {
case _AlertItem():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AlertItem value)?  $default,){
final _that = this;
switch (_that) {
case _AlertItem() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String type, @JsonKey(name: 'trip_id')  String? tripId, @JsonKey(name: 'bus_id')  String? busId, @JsonKey(name: 'route_id')  String? routeId,  String message, @JsonKey(name: 'created_at')  String createdAt,  bool resolved)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AlertItem() when $default != null:
return $default(_that.id,_that.type,_that.tripId,_that.busId,_that.routeId,_that.message,_that.createdAt,_that.resolved);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String type, @JsonKey(name: 'trip_id')  String? tripId, @JsonKey(name: 'bus_id')  String? busId, @JsonKey(name: 'route_id')  String? routeId,  String message, @JsonKey(name: 'created_at')  String createdAt,  bool resolved)  $default,) {final _that = this;
switch (_that) {
case _AlertItem():
return $default(_that.id,_that.type,_that.tripId,_that.busId,_that.routeId,_that.message,_that.createdAt,_that.resolved);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String type, @JsonKey(name: 'trip_id')  String? tripId, @JsonKey(name: 'bus_id')  String? busId, @JsonKey(name: 'route_id')  String? routeId,  String message, @JsonKey(name: 'created_at')  String createdAt,  bool resolved)?  $default,) {final _that = this;
switch (_that) {
case _AlertItem() when $default != null:
return $default(_that.id,_that.type,_that.tripId,_that.busId,_that.routeId,_that.message,_that.createdAt,_that.resolved);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AlertItem implements AlertItem {
  const _AlertItem({required this.id, required this.type, @JsonKey(name: 'trip_id') this.tripId, @JsonKey(name: 'bus_id') this.busId, @JsonKey(name: 'route_id') this.routeId, required this.message, @JsonKey(name: 'created_at') required this.createdAt, this.resolved = false});
  factory _AlertItem.fromJson(Map<String, dynamic> json) => _$AlertItemFromJson(json);

@override final  String id;
@override final  String type;
@override@JsonKey(name: 'trip_id') final  String? tripId;
@override@JsonKey(name: 'bus_id') final  String? busId;
@override@JsonKey(name: 'route_id') final  String? routeId;
@override final  String message;
@override@JsonKey(name: 'created_at') final  String createdAt;
@override@JsonKey() final  bool resolved;

/// Create a copy of AlertItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AlertItemCopyWith<_AlertItem> get copyWith => __$AlertItemCopyWithImpl<_AlertItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AlertItemToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AlertItem&&(identical(other.id, id) || other.id == id)&&(identical(other.type, type) || other.type == type)&&(identical(other.tripId, tripId) || other.tripId == tripId)&&(identical(other.busId, busId) || other.busId == busId)&&(identical(other.routeId, routeId) || other.routeId == routeId)&&(identical(other.message, message) || other.message == message)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.resolved, resolved) || other.resolved == resolved));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,type,tripId,busId,routeId,message,createdAt,resolved);
}

@override
String toString() {
    return 'AlertItem(id: $id, type: $type, tripId: $tripId, busId: $busId, routeId: $routeId, message: $message, createdAt: $createdAt, resolved: $resolved)';
}


}

/// @nodoc
abstract mixin class _$AlertItemCopyWith<$Res> implements $AlertItemCopyWith<$Res> {
  factory _$AlertItemCopyWith(_AlertItem value, $Res Function(_AlertItem) _then) = __$AlertItemCopyWithImpl;
@override @useResult
$Res call({
 String id, String type,@JsonKey(name: 'trip_id') String? tripId,@JsonKey(name: 'bus_id') String? busId,@JsonKey(name: 'route_id') String? routeId, String message,@JsonKey(name: 'created_at') String createdAt, bool resolved
});




}
/// @nodoc
class __$AlertItemCopyWithImpl<$Res>
    implements _$AlertItemCopyWith<$Res> {
  __$AlertItemCopyWithImpl(this._self, this._then);

  final _AlertItem _self;
  final $Res Function(_AlertItem) _then;

/// Create a copy of AlertItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? type = null,Object? tripId = freezed,Object? busId = freezed,Object? routeId = freezed,Object? message = null,Object? createdAt = null,Object? resolved = null,}) {
  return _then(_AlertItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,tripId: freezed == tripId ? _self.tripId : tripId // ignore: cast_nullable_to_non_nullable
as String?,busId: freezed == busId ? _self.busId : busId // ignore: cast_nullable_to_non_nullable
as String?,routeId: freezed == routeId ? _self.routeId : routeId // ignore: cast_nullable_to_non_nullable
as String?,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String,resolved: null == resolved ? _self.resolved : resolved // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$SubscriptionItem {

 String get id;@JsonKey(name: 'user_id') String get userId;@JsonKey(name: 'route_id') String get routeId;@JsonKey(name: 'stop_id') String get stopId;@JsonKey(name: 'minutes_before') int get minutesBefore; bool get active;
/// Create a copy of SubscriptionItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SubscriptionItemCopyWith<SubscriptionItem> get copyWith => _$SubscriptionItemCopyWithImpl<SubscriptionItem>(this as SubscriptionItem, _$identity);

  /// Serializes this SubscriptionItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SubscriptionItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SubscriptionItem&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.routeId, _this.routeId) || other.routeId == _this.routeId)&&(identical(other.stopId, _this.stopId) || other.stopId == _this.stopId)&&(identical(other.minutesBefore, _this.minutesBefore) || other.minutesBefore == _this.minutesBefore)&&(identical(other.active, _this.active) || other.active == _this.active));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SubscriptionItem;
  return Object.hash(runtimeType,_this.id,_this.userId,_this.routeId,_this.stopId,_this.minutesBefore,_this.active);
}

@override
String toString() {
  final _this = this as SubscriptionItem;
  return 'SubscriptionItem(id: ${_this.id}, userId: ${_this.userId}, routeId: ${_this.routeId}, stopId: ${_this.stopId}, minutesBefore: ${_this.minutesBefore}, active: ${_this.active})';
}


}

/// @nodoc
abstract mixin class $SubscriptionItemCopyWith<$Res>  {
  factory $SubscriptionItemCopyWith(SubscriptionItem value, $Res Function(SubscriptionItem) _then) = _$SubscriptionItemCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(name: 'user_id') String userId,@JsonKey(name: 'route_id') String routeId,@JsonKey(name: 'stop_id') String stopId,@JsonKey(name: 'minutes_before') int minutesBefore, bool active
});




}
/// @nodoc
class _$SubscriptionItemCopyWithImpl<$Res>
    implements $SubscriptionItemCopyWith<$Res> {
  _$SubscriptionItemCopyWithImpl(this._self, this._then);

  final SubscriptionItem _self;
  final $Res Function(SubscriptionItem) _then;

/// Create a copy of SubscriptionItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? userId = null,Object? routeId = null,Object? stopId = null,Object? minutesBefore = null,Object? active = null,}) {
  return _then(SubscriptionItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,routeId: null == routeId ? _self.routeId : routeId // ignore: cast_nullable_to_non_nullable
as String,stopId: null == stopId ? _self.stopId : stopId // ignore: cast_nullable_to_non_nullable
as String,minutesBefore: null == minutesBefore ? _self.minutesBefore : minutesBefore // ignore: cast_nullable_to_non_nullable
as int,active: null == active ? _self.active : active // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [SubscriptionItem].
extension SubscriptionItemPatterns on SubscriptionItem {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SubscriptionItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SubscriptionItem() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SubscriptionItem value)  $default,){
final _that = this;
switch (_that) {
case _SubscriptionItem():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SubscriptionItem value)?  $default,){
final _that = this;
switch (_that) {
case _SubscriptionItem() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'user_id')  String userId, @JsonKey(name: 'route_id')  String routeId, @JsonKey(name: 'stop_id')  String stopId, @JsonKey(name: 'minutes_before')  int minutesBefore,  bool active)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SubscriptionItem() when $default != null:
return $default(_that.id,_that.userId,_that.routeId,_that.stopId,_that.minutesBefore,_that.active);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'user_id')  String userId, @JsonKey(name: 'route_id')  String routeId, @JsonKey(name: 'stop_id')  String stopId, @JsonKey(name: 'minutes_before')  int minutesBefore,  bool active)  $default,) {final _that = this;
switch (_that) {
case _SubscriptionItem():
return $default(_that.id,_that.userId,_that.routeId,_that.stopId,_that.minutesBefore,_that.active);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(name: 'user_id')  String userId, @JsonKey(name: 'route_id')  String routeId, @JsonKey(name: 'stop_id')  String stopId, @JsonKey(name: 'minutes_before')  int minutesBefore,  bool active)?  $default,) {final _that = this;
switch (_that) {
case _SubscriptionItem() when $default != null:
return $default(_that.id,_that.userId,_that.routeId,_that.stopId,_that.minutesBefore,_that.active);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SubscriptionItem implements SubscriptionItem {
  const _SubscriptionItem({required this.id, @JsonKey(name: 'user_id') required this.userId, @JsonKey(name: 'route_id') required this.routeId, @JsonKey(name: 'stop_id') required this.stopId, @JsonKey(name: 'minutes_before') this.minutesBefore = 5, this.active = true});
  factory _SubscriptionItem.fromJson(Map<String, dynamic> json) => _$SubscriptionItemFromJson(json);

@override final  String id;
@override@JsonKey(name: 'user_id') final  String userId;
@override@JsonKey(name: 'route_id') final  String routeId;
@override@JsonKey(name: 'stop_id') final  String stopId;
@override@JsonKey(name: 'minutes_before') final  int minutesBefore;
@override@JsonKey() final  bool active;

/// Create a copy of SubscriptionItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SubscriptionItemCopyWith<_SubscriptionItem> get copyWith => __$SubscriptionItemCopyWithImpl<_SubscriptionItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SubscriptionItemToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SubscriptionItem&&(identical(other.id, id) || other.id == id)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.routeId, routeId) || other.routeId == routeId)&&(identical(other.stopId, stopId) || other.stopId == stopId)&&(identical(other.minutesBefore, minutesBefore) || other.minutesBefore == minutesBefore)&&(identical(other.active, active) || other.active == active));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,userId,routeId,stopId,minutesBefore,active);
}

@override
String toString() {
    return 'SubscriptionItem(id: $id, userId: $userId, routeId: $routeId, stopId: $stopId, minutesBefore: $minutesBefore, active: $active)';
}


}

/// @nodoc
abstract mixin class _$SubscriptionItemCopyWith<$Res> implements $SubscriptionItemCopyWith<$Res> {
  factory _$SubscriptionItemCopyWith(_SubscriptionItem value, $Res Function(_SubscriptionItem) _then) = __$SubscriptionItemCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(name: 'user_id') String userId,@JsonKey(name: 'route_id') String routeId,@JsonKey(name: 'stop_id') String stopId,@JsonKey(name: 'minutes_before') int minutesBefore, bool active
});




}
/// @nodoc
class __$SubscriptionItemCopyWithImpl<$Res>
    implements _$SubscriptionItemCopyWith<$Res> {
  __$SubscriptionItemCopyWithImpl(this._self, this._then);

  final _SubscriptionItem _self;
  final $Res Function(_SubscriptionItem) _then;

/// Create a copy of SubscriptionItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? userId = null,Object? routeId = null,Object? stopId = null,Object? minutesBefore = null,Object? active = null,}) {
  return _then(_SubscriptionItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,routeId: null == routeId ? _self.routeId : routeId // ignore: cast_nullable_to_non_nullable
as String,stopId: null == stopId ? _self.stopId : stopId // ignore: cast_nullable_to_non_nullable
as String,minutesBefore: null == minutesBefore ? _self.minutesBefore : minutesBefore // ignore: cast_nullable_to_non_nullable
as int,active: null == active ? _self.active : active // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
