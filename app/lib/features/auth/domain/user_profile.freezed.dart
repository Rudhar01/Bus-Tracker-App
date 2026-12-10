// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'user_profile.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UserFavorites {

 List<String> get routes; List<String> get stops;
/// Create a copy of UserFavorites
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UserFavoritesCopyWith<UserFavorites> get copyWith => _$UserFavoritesCopyWithImpl<UserFavorites>(this as UserFavorites, _$identity);

  /// Serializes this UserFavorites to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as UserFavorites;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UserFavorites&&const DeepCollectionEquality().equals(other.routes, _this.routes)&&const DeepCollectionEquality().equals(other.stops, _this.stops));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as UserFavorites;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.routes),const DeepCollectionEquality().hash(_this.stops));
}

@override
String toString() {
  final _this = this as UserFavorites;
  return 'UserFavorites(routes: ${_this.routes}, stops: ${_this.stops})';
}


}

/// @nodoc
abstract mixin class $UserFavoritesCopyWith<$Res>  {
  factory $UserFavoritesCopyWith(UserFavorites value, $Res Function(UserFavorites) _then) = _$UserFavoritesCopyWithImpl;
@useResult
$Res call({
 List<String> routes, List<String> stops
});




}
/// @nodoc
class _$UserFavoritesCopyWithImpl<$Res>
    implements $UserFavoritesCopyWith<$Res> {
  _$UserFavoritesCopyWithImpl(this._self, this._then);

  final UserFavorites _self;
  final $Res Function(UserFavorites) _then;

/// Create a copy of UserFavorites
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? routes = null,Object? stops = null,}) {
  return _then(UserFavorites(
routes: null == routes ? _self.routes : routes // ignore: cast_nullable_to_non_nullable
as List<String>,stops: null == stops ? _self.stops : stops // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [UserFavorites].
extension UserFavoritesPatterns on UserFavorites {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UserFavorites value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UserFavorites() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UserFavorites value)  $default,){
final _that = this;
switch (_that) {
case _UserFavorites():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UserFavorites value)?  $default,){
final _that = this;
switch (_that) {
case _UserFavorites() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<String> routes,  List<String> stops)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UserFavorites() when $default != null:
return $default(_that.routes,_that.stops);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<String> routes,  List<String> stops)  $default,) {final _that = this;
switch (_that) {
case _UserFavorites():
return $default(_that.routes,_that.stops);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<String> routes,  List<String> stops)?  $default,) {final _that = this;
switch (_that) {
case _UserFavorites() when $default != null:
return $default(_that.routes,_that.stops);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _UserFavorites implements UserFavorites {
  const _UserFavorites({ List<String> routes = const <String>[],  List<String> stops = const <String>[]}): _routes = routes,_stops = stops;
  factory _UserFavorites.fromJson(Map<String, dynamic> json) => _$UserFavoritesFromJson(json);

 final  List<String> _routes;
@override@JsonKey() List<String> get routes {
  if (_routes is EqualUnmodifiableListView) return _routes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_routes);
}

 final  List<String> _stops;
@override@JsonKey() List<String> get stops {
  if (_stops is EqualUnmodifiableListView) return _stops;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_stops);
}


/// Create a copy of UserFavorites
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UserFavoritesCopyWith<_UserFavorites> get copyWith => __$UserFavoritesCopyWithImpl<_UserFavorites>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UserFavoritesToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _UserFavorites&&const DeepCollectionEquality().equals(other.routes, _routes)&&const DeepCollectionEquality().equals(other.stops, _stops));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_routes),const DeepCollectionEquality().hash(_stops));
}

@override
String toString() {
    return 'UserFavorites(routes: $routes, stops: $stops)';
}


}

/// @nodoc
abstract mixin class _$UserFavoritesCopyWith<$Res> implements $UserFavoritesCopyWith<$Res> {
  factory _$UserFavoritesCopyWith(_UserFavorites value, $Res Function(_UserFavorites) _then) = __$UserFavoritesCopyWithImpl;
@override @useResult
$Res call({
 List<String> routes, List<String> stops
});




}
/// @nodoc
class __$UserFavoritesCopyWithImpl<$Res>
    implements _$UserFavoritesCopyWith<$Res> {
  __$UserFavoritesCopyWithImpl(this._self, this._then);

  final _UserFavorites _self;
  final $Res Function(_UserFavorites) _then;

/// Create a copy of UserFavorites
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? routes = null,Object? stops = null,}) {
  return _then(_UserFavorites(
routes: null == routes ? _self._routes : routes // ignore: cast_nullable_to_non_nullable
as List<String>,stops: null == stops ? _self._stops : stops // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}


/// @nodoc
mixin _$UserProfile {

 String get uid; String get name; String? get phone; String? get email; UserRole get role;@JsonKey(name: 'fcm_tokens') List<String> get fcmTokens; UserFavorites get favorites; String get language;@JsonKey(name: 'tenant_id') String get tenantId;@JsonKey(name: 'created_at') String? get createdAt;
/// Create a copy of UserProfile
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UserProfileCopyWith<UserProfile> get copyWith => _$UserProfileCopyWithImpl<UserProfile>(this as UserProfile, _$identity);

  /// Serializes this UserProfile to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as UserProfile;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UserProfile&&(identical(other.uid, _this.uid) || other.uid == _this.uid)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.phone, _this.phone) || other.phone == _this.phone)&&(identical(other.email, _this.email) || other.email == _this.email)&&(identical(other.role, _this.role) || other.role == _this.role)&&const DeepCollectionEquality().equals(other.fcmTokens, _this.fcmTokens)&&(identical(other.favorites, _this.favorites) || other.favorites == _this.favorites)&&(identical(other.language, _this.language) || other.language == _this.language)&&(identical(other.tenantId, _this.tenantId) || other.tenantId == _this.tenantId)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as UserProfile;
  return Object.hash(runtimeType,_this.uid,_this.name,_this.phone,_this.email,_this.role,const DeepCollectionEquality().hash(_this.fcmTokens),_this.favorites,_this.language,_this.tenantId,_this.createdAt);
}

@override
String toString() {
  final _this = this as UserProfile;
  return 'UserProfile(uid: ${_this.uid}, name: ${_this.name}, phone: ${_this.phone}, email: ${_this.email}, role: ${_this.role}, fcmTokens: ${_this.fcmTokens}, favorites: ${_this.favorites}, language: ${_this.language}, tenantId: ${_this.tenantId}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $UserProfileCopyWith<$Res>  {
  factory $UserProfileCopyWith(UserProfile value, $Res Function(UserProfile) _then) = _$UserProfileCopyWithImpl;
@useResult
$Res call({
 String uid, String name, String? phone, String? email, UserRole role,@JsonKey(name: 'fcm_tokens') List<String> fcmTokens, UserFavorites favorites, String language,@JsonKey(name: 'tenant_id') String tenantId,@JsonKey(name: 'created_at') String? createdAt
});


$UserFavoritesCopyWith<$Res> get favorites;

}
/// @nodoc
class _$UserProfileCopyWithImpl<$Res>
    implements $UserProfileCopyWith<$Res> {
  _$UserProfileCopyWithImpl(this._self, this._then);

  final UserProfile _self;
  final $Res Function(UserProfile) _then;

/// Create a copy of UserProfile
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? uid = null,Object? name = null,Object? phone = freezed,Object? email = freezed,Object? role = null,Object? fcmTokens = null,Object? favorites = null,Object? language = null,Object? tenantId = null,Object? createdAt = freezed,}) {
  return _then(UserProfile(
uid: null == uid ? _self.uid : uid // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as UserRole,fcmTokens: null == fcmTokens ? _self.fcmTokens : fcmTokens // ignore: cast_nullable_to_non_nullable
as List<String>,favorites: null == favorites ? _self.favorites : favorites // ignore: cast_nullable_to_non_nullable
as UserFavorites,language: null == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as String,tenantId: null == tenantId ? _self.tenantId : tenantId // ignore: cast_nullable_to_non_nullable
as String,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of UserProfile
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UserFavoritesCopyWith<$Res> get favorites {
  
  return $UserFavoritesCopyWith<$Res>(_self.favorites, (value) {
    return _then(_self.copyWith(favorites: value));
  });
}
}


/// Adds pattern-matching-related methods to [UserProfile].
extension UserProfilePatterns on UserProfile {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UserProfile value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UserProfile() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UserProfile value)  $default,){
final _that = this;
switch (_that) {
case _UserProfile():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UserProfile value)?  $default,){
final _that = this;
switch (_that) {
case _UserProfile() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String uid,  String name,  String? phone,  String? email,  UserRole role, @JsonKey(name: 'fcm_tokens')  List<String> fcmTokens,  UserFavorites favorites,  String language, @JsonKey(name: 'tenant_id')  String tenantId, @JsonKey(name: 'created_at')  String? createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UserProfile() when $default != null:
return $default(_that.uid,_that.name,_that.phone,_that.email,_that.role,_that.fcmTokens,_that.favorites,_that.language,_that.tenantId,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String uid,  String name,  String? phone,  String? email,  UserRole role, @JsonKey(name: 'fcm_tokens')  List<String> fcmTokens,  UserFavorites favorites,  String language, @JsonKey(name: 'tenant_id')  String tenantId, @JsonKey(name: 'created_at')  String? createdAt)  $default,) {final _that = this;
switch (_that) {
case _UserProfile():
return $default(_that.uid,_that.name,_that.phone,_that.email,_that.role,_that.fcmTokens,_that.favorites,_that.language,_that.tenantId,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String uid,  String name,  String? phone,  String? email,  UserRole role, @JsonKey(name: 'fcm_tokens')  List<String> fcmTokens,  UserFavorites favorites,  String language, @JsonKey(name: 'tenant_id')  String tenantId, @JsonKey(name: 'created_at')  String? createdAt)?  $default,) {final _that = this;
switch (_that) {
case _UserProfile() when $default != null:
return $default(_that.uid,_that.name,_that.phone,_that.email,_that.role,_that.fcmTokens,_that.favorites,_that.language,_that.tenantId,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _UserProfile implements UserProfile {
  const _UserProfile({required this.uid, this.name = '', this.phone, this.email, this.role = UserRole.passenger, @JsonKey(name: 'fcm_tokens')  List<String> fcmTokens = const <String>[], this.favorites = const UserFavorites(), this.language = 'en', @JsonKey(name: 'tenant_id') this.tenantId = 'default', @JsonKey(name: 'created_at') this.createdAt}): _fcmTokens = fcmTokens;
  factory _UserProfile.fromJson(Map<String, dynamic> json) => _$UserProfileFromJson(json);

@override final  String uid;
@override@JsonKey() final  String name;
@override final  String? phone;
@override final  String? email;
@override@JsonKey() final  UserRole role;
 final  List<String> _fcmTokens;
@override@JsonKey(name: 'fcm_tokens') List<String> get fcmTokens {
  if (_fcmTokens is EqualUnmodifiableListView) return _fcmTokens;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_fcmTokens);
}

@override@JsonKey() final  UserFavorites favorites;
@override@JsonKey() final  String language;
@override@JsonKey(name: 'tenant_id') final  String tenantId;
@override@JsonKey(name: 'created_at') final  String? createdAt;

/// Create a copy of UserProfile
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UserProfileCopyWith<_UserProfile> get copyWith => __$UserProfileCopyWithImpl<_UserProfile>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UserProfileToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _UserProfile&&(identical(other.uid, uid) || other.uid == uid)&&(identical(other.name, name) || other.name == name)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.email, email) || other.email == email)&&(identical(other.role, role) || other.role == role)&&const DeepCollectionEquality().equals(other.fcmTokens, _fcmTokens)&&(identical(other.favorites, favorites) || other.favorites == favorites)&&(identical(other.language, language) || other.language == language)&&(identical(other.tenantId, tenantId) || other.tenantId == tenantId)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,uid,name,phone,email,role,const DeepCollectionEquality().hash(_fcmTokens),favorites,language,tenantId,createdAt);
}

@override
String toString() {
    return 'UserProfile(uid: $uid, name: $name, phone: $phone, email: $email, role: $role, fcmTokens: $fcmTokens, favorites: $favorites, language: $language, tenantId: $tenantId, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$UserProfileCopyWith<$Res> implements $UserProfileCopyWith<$Res> {
  factory _$UserProfileCopyWith(_UserProfile value, $Res Function(_UserProfile) _then) = __$UserProfileCopyWithImpl;
@override @useResult
$Res call({
 String uid, String name, String? phone, String? email, UserRole role,@JsonKey(name: 'fcm_tokens') List<String> fcmTokens, UserFavorites favorites, String language,@JsonKey(name: 'tenant_id') String tenantId,@JsonKey(name: 'created_at') String? createdAt
});


@override $UserFavoritesCopyWith<$Res> get favorites;

}
/// @nodoc
class __$UserProfileCopyWithImpl<$Res>
    implements _$UserProfileCopyWith<$Res> {
  __$UserProfileCopyWithImpl(this._self, this._then);

  final _UserProfile _self;
  final $Res Function(_UserProfile) _then;

/// Create a copy of UserProfile
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? uid = null,Object? name = null,Object? phone = freezed,Object? email = freezed,Object? role = null,Object? fcmTokens = null,Object? favorites = null,Object? language = null,Object? tenantId = null,Object? createdAt = freezed,}) {
  return _then(_UserProfile(
uid: null == uid ? _self.uid : uid // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as UserRole,fcmTokens: null == fcmTokens ? _self._fcmTokens : fcmTokens // ignore: cast_nullable_to_non_nullable
as List<String>,favorites: null == favorites ? _self.favorites : favorites // ignore: cast_nullable_to_non_nullable
as UserFavorites,language: null == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as String,tenantId: null == tenantId ? _self.tenantId : tenantId // ignore: cast_nullable_to_non_nullable
as String,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of UserProfile
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UserFavoritesCopyWith<$Res> get favorites {
  
  return $UserFavoritesCopyWith<$Res>(_self.favorites, (value) {
    return _then(_self.copyWith(favorites: value));
  });
}
}

// dart format on
