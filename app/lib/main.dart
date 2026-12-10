import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bustrack/app.dart';
import 'package:bustrack/features/auth/presentation/auth_providers.dart';
import 'package:bustrack/firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  final container = ProviderContainer();
  await loadAppPreferences(container);

  runApp(
    UncontrolledProviderScope(container: container, child: const BusTrackApp()),
  );
}
