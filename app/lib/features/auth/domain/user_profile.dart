import 'package:freezed_annotation/freezed_annotation.dart';

part 'user_profile.freezed.dart';
part 'user_profile.g.dart';

enum UserRole {
  @JsonValue('passenger')
  passenger,
  @JsonValue('driver')
  driver,
  @JsonValue('admin')
  admin,
}

@freezed
abstract class UserFavorites with _$UserFavorites {
  const factory UserFavorites({
    @Default(<String>[]) List<String> routes,
    @Default(<String>[]) List<String> stops,
  }) = _UserFavorites;

  factory UserFavorites.fromJson(Map<String, dynamic> json) =>
      _$UserFavoritesFromJson(json);
}

@freezed
abstract class UserProfile with _$UserProfile {
  const factory UserProfile({
    required String uid,
    @Default('') String name,
    String? phone,
    String? email,
    @Default(UserRole.passenger) UserRole role,
    @JsonKey(name: 'fcm_tokens') @Default(<String>[]) List<String> fcmTokens,
    @Default(UserFavorites()) UserFavorites favorites,
    @Default('en') String language,
    @JsonKey(name: 'tenant_id') @Default('default') String tenantId,
    @JsonKey(name: 'created_at') String? createdAt,
  }) = _UserProfile;

  factory UserProfile.fromJson(Map<String, dynamic> json) =>
      _$UserProfileFromJson(json);
}
