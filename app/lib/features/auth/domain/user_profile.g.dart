// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_profile.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UserFavorites _$UserFavoritesFromJson(Map<String, dynamic> json) =>
    _UserFavorites(
      routes:
          (json['routes'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
      stops:
          (json['stops'] as List<dynamic>?)?.map((e) => e as String).toList() ??
          const <String>[],
    );

Map<String, dynamic> _$UserFavoritesToJson(_UserFavorites instance) =>
    <String, dynamic>{'routes': instance.routes, 'stops': instance.stops};

_UserProfile _$UserProfileFromJson(Map<String, dynamic> json) => _UserProfile(
  uid: json['uid'] as String,
  name: json['name'] as String? ?? '',
  phone: json['phone'] as String?,
  email: json['email'] as String?,
  role:
      $enumDecodeNullable(_$UserRoleEnumMap, json['role']) ??
      UserRole.passenger,
  fcmTokens:
      (json['fcm_tokens'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
  favorites: json['favorites'] == null
      ? const UserFavorites()
      : UserFavorites.fromJson(json['favorites'] as Map<String, dynamic>),
  language: json['language'] as String? ?? 'en',
  tenantId: json['tenant_id'] as String? ?? 'default',
  createdAt: json['created_at'] as String?,
);

Map<String, dynamic> _$UserProfileToJson(_UserProfile instance) =>
    <String, dynamic>{
      'uid': instance.uid,
      'name': instance.name,
      'phone': instance.phone,
      'email': instance.email,
      'role': _$UserRoleEnumMap[instance.role]!,
      'fcm_tokens': instance.fcmTokens,
      'favorites': instance.favorites,
      'language': instance.language,
      'tenant_id': instance.tenantId,
      'created_at': instance.createdAt,
    };

const _$UserRoleEnumMap = {
  UserRole.passenger: 'passenger',
  UserRole.driver: 'driver',
  UserRole.admin: 'admin',
};
