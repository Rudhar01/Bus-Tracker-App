import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bustrack/core/router/app_router.dart';
import 'package:bustrack/core/services/fcm_service.dart';
import 'package:bustrack/core/theme/app_theme.dart';
import 'package:bustrack/features/auth/presentation/auth_providers.dart';
import 'package:bustrack/l10n/app_localizations.dart';

class BusTrackApp extends ConsumerWidget {
  const BusTrackApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final themeMode = ref.watch(themeModeProvider);
    final locale = ref.watch(localeProvider);
    ref.listen(currentUserProvider, (_, next) {
      if (next.value != null) {
        ref.read(fcmInitializerProvider).ensureRegistered();
      }
    });

    return MaterialApp.router(
      title: 'BusTrack',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      locale: locale,
      supportedLocales: const [Locale('en'), Locale('hi'), Locale('pa')],
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: router,
    );
  }
}
