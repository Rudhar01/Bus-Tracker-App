import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:bustrack/core/network/api_client.dart';
import 'package:bustrack/features/auth/data/firebase_auth_repository.dart';
import 'package:bustrack/features/auth/domain/auth_repository.dart';
import 'package:bustrack/features/auth/domain/user_profile.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return FirebaseAuthRepository(
    auth: FirebaseAuth.instance,
    firestore: FirebaseFirestore.instance,
    dio: ref.watch(dioProvider),
  );
});

final currentUserProvider = StreamProvider<UserProfile?>((ref) {
  return ref.watch(authRepositoryProvider).watchCurrentUser();
});

class SplashCompleteNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void markComplete() => state = true;
}

final splashCompleteProvider = NotifierProvider<SplashCompleteNotifier, bool>(
  SplashCompleteNotifier.new,
);

class OnboardingSeenNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void setSeen(bool value) => state = value;
}

final onboardingSeenProvider = NotifierProvider<OnboardingSeenNotifier, bool>(
  OnboardingSeenNotifier.new,
);

class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => ThemeMode.system;

  Future<void> setThemeMode(ThemeMode mode) async {
    state = mode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('theme_mode', mode.index);
  }
}

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);

class LocaleNotifier extends Notifier<Locale> {
  @override
  Locale build() => const Locale('en');

  Future<void> setLocale(Locale locale) async {
    state = locale;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('language_code', locale.languageCode);
  }
}

final localeProvider = NotifierProvider<LocaleNotifier, Locale>(
  LocaleNotifier.new,
);

class UseMilesNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  Future<void> setUseMiles(bool value) async {
    state = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('use_miles', value);
  }
}

final useMilesProvider = NotifierProvider<UseMilesNotifier, bool>(
  UseMilesNotifier.new,
);

Future<void> loadAppPreferences(ProviderContainer container) async {
  final prefs = await SharedPreferences.getInstance();
  container
      .read(onboardingSeenProvider.notifier)
      .setSeen(prefs.getBool('onboarding_seen') ?? false);
  final themeIdx = prefs.getInt('theme_mode');
  if (themeIdx != null && themeIdx >= 0 && themeIdx < ThemeMode.values.length) {
    await container
        .read(themeModeProvider.notifier)
        .setThemeMode(ThemeMode.values[themeIdx]);
  }
  final lang = prefs.getString('language_code');
  if (lang != null && lang.isNotEmpty) {
    await container.read(localeProvider.notifier).setLocale(Locale(lang));
  }
  await container
      .read(useMilesProvider.notifier)
      .setUseMiles(prefs.getBool('use_miles') ?? false);
}
