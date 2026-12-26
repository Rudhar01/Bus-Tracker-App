import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:bustrack/features/admin/presentation/admin_shell_screen.dart';
import 'package:bustrack/features/auth/domain/user_profile.dart';
import 'package:bustrack/features/auth/presentation/auth_providers.dart';
import 'package:bustrack/features/auth/presentation/login_screen.dart';
import 'package:bustrack/features/driver/presentation/driver_shell_screen.dart';
import 'package:bustrack/features/onboarding/presentation/onboarding_screen.dart';
import 'package:bustrack/features/passenger/presentation/passenger_shell_screen.dart';
import 'package:bustrack/features/splash/presentation/splash_screen.dart';

/// Pure redirect resolver for unit testing role-based navigation guards.
String? resolveRoleRedirect({
  required String location,
  required bool onboardingSeen,
  required UserProfile? user,
  bool splashComplete = true,
}) {
  if (!splashComplete) {
    return location == '/splash' ? null : '/splash';
  }

  if (!onboardingSeen && user == null) {
    return location == '/onboarding' ? null : '/onboarding';
  }

  if (user == null) {
    return location == '/login' ? null : '/login';
  }

  final homeRoute = switch (user.role) {
    UserRole.admin => '/admin',
    UserRole.driver => '/driver',
    UserRole.passenger => '/passenger',
  };

  if (location == '/splash' ||
      location == '/login' ||
      location == '/onboarding' ||
      location == '/') {
    return homeRoute;
  }

  // Prevent cross-role route access.
  if (location.startsWith('/admin') && user.role != UserRole.admin) {
    return homeRoute;
  }
  if (location.startsWith('/driver') && user.role != UserRole.driver) {
    return homeRoute;
  }
  if (location.startsWith('/passenger') && user.role != UserRole.passenger) {
    return homeRoute;
  }

  return null;
}

class _RouterRefreshNotifier extends ChangeNotifier {
  void refresh() => notifyListeners();
}

final routerProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = _RouterRefreshNotifier();
  ref.onDispose(refreshNotifier.dispose);

  // Trigger GoRouter redirect re-evaluation without recreating GoRouter itself
  // (recreating GoRouter on auth load would restart SplashScreen a second time).
  ref.listen(currentUserProvider, (_, _) => refreshNotifier.refresh());
  ref.listen(onboardingSeenProvider, (_, _) => refreshNotifier.refresh());
  ref.listen(splashCompleteProvider, (_, _) => refreshNotifier.refresh());

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: refreshNotifier,
    redirect: (BuildContext context, GoRouterState state) {
      final splashComplete = ref.read(splashCompleteProvider);
      if (!splashComplete) {
        return state.matchedLocation == '/splash' ? null : '/splash';
      }
      final authAsync = ref.read(currentUserProvider);
      if (authAsync.isLoading) {
        return null;
      }
      final onboardingSeen = ref.read(onboardingSeenProvider);
      return resolveRoleRedirect(
        location: state.matchedLocation,
        onboardingSeen: onboardingSeen,
        user: authAsync.value,
        splashComplete: splashComplete,
      );
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(
        path: '/passenger',
        builder: (context, state) => const PassengerShellScreen(),
      ),
      GoRoute(
        path: '/driver',
        builder: (context, state) => const DriverShellScreen(),
      ),
      GoRoute(
        path: '/admin',
        builder: (context, state) => const AdminShellScreen(),
      ),
    ],
  );
});
