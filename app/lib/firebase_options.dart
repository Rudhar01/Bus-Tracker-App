import 'package:firebase_core/firebase_core.dart'
    show Firebase, FirebaseException, FirebaseOptions;
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;

/// Firebase configuration options for BusTrack (`bustrack-live-2026`).
class DefaultFirebaseOptions {
  /// Idempotently initializes the default Firebase app across Android, iOS, Web,
  /// background isolates, and hot restarts.
  static Future<void> ensureInitialized() async {
    if (Firebase.apps.isEmpty) {
      try {
        await Firebase.initializeApp(options: currentPlatform);
      } on FirebaseException catch (e) {
        if (e.code != 'duplicate-app') rethrow;
      }
    }
  }

  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
      case TargetPlatform.windows:
      case TargetPlatform.linux:
        return web;
      default:
        return web;
    }
  }

  static const String databaseUrl =
      'https://bustrack-live-2026-default-rtdb.asia-southeast1.firebasedatabase.app';

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDZ98uTYNBg-8O6Fm41_E6MwNJ4ecHi0LQ',
    appId: '1:418177027131:web:4fa3d17cd7dfbedcbc201e',
    messagingSenderId: '418177027131',
    projectId: 'bustrack-live-2026',
    authDomain: 'bustrack-live-2026.firebaseapp.com',
    databaseURL: databaseUrl,
    storageBucket: 'bustrack-live-2026.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyB54Mg2ZOuAhbhzVd9AMl_VD2TCCZNMtqg',
    appId: '1:418177027131:android:d69b5c9a67fa3d34bc201e',
    messagingSenderId: '418177027131',
    projectId: 'bustrack-live-2026',
    databaseURL: databaseUrl,
    storageBucket: 'bustrack-live-2026.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyCRL3OVHLM0p0nNyryV1lgx_Cg9dYXtz4Y',
    appId: '1:418177027131:ios:63bd7ace7af71100bc201e',
    messagingSenderId: '418177027131',
    projectId: 'bustrack-live-2026',
    databaseURL: databaseUrl,
    storageBucket: 'bustrack-live-2026.firebasestorage.app',
    iosBundleId: 'com.bustrack.bustrack',
  );
}
