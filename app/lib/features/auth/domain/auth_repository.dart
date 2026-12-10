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

  Future<void> sendPhoneOtp({
    required String phoneNumber,
    required void Function(String verificationId) onCodeSent,
    required void Function(String error) onError,
    required void Function(UserProfile profile) onAutoVerified,
  });

  Future<UserProfile> verifyPhoneOtp({
    required String verificationId,
    required String smsCode,
    String? name,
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
