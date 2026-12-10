import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bustrack/features/auth/presentation/auth_providers.dart';

final fcmInitializerProvider = Provider<FcmService>((ref) {
  return FcmService(ref);
});

/// Handles FCM permission request, device token registration with `/users/fcm-token`,
/// and foreground push listeners.
class FcmService {
  FcmService(this._ref);

  final Ref _ref;
  bool _initialized = false;

  Future<void> ensureRegistered() async {
    if (_initialized || kIsWeb) return;
    _initialized = true;
    try {
      final messaging = FirebaseMessaging.instance;
      await messaging.requestPermission(alert: true, badge: true, sound: true);
      final token = await messaging.getToken();
      if (token != null && token.isNotEmpty) {
        await _ref.read(authRepositoryProvider).registerFcmToken(token);
      }
      messaging.onTokenRefresh.listen((newToken) async {
        try {
          await _ref.read(authRepositoryProvider).registerFcmToken(newToken);
        } catch (_) {}
      });
    } catch (_) {
      // Safe no-op on emulators/web without push play services.
    }
  }
}
