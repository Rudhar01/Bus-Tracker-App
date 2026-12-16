import 'package:bustrack/features/auth/domain/user_profile.dart';

/// Contract for authentication and profile bootstrapping.
abstract class AuthRepository {
  Stream<UserProfile?> watchCurrentUser();

  Future<UserProfile> signInWithEmail({
    required String email,
    required String password,
  });

  Future<UserProfile> signUpWithEmail({
    required String name,
    required String email,
    required String password,
  });

  Future<UserProfile> updateProfile({
    String? name,
    String? phone,
    String? language,
    UserFavorites? favorites,
  });

  Future<void> registerFcmToken(String token);

  Future<void> signOut();
}
