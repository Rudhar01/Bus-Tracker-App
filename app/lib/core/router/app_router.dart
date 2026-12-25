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

final routerProvider = Provider<GoRouter>((ref) {
  final authAsync = ref.watch(currentUserProvider);
  final onboardingSeen = ref.watch(onboardingSeenProvider);
  final splashComplete = ref.watch(splashCompleteProvider);

  return GoRouter(
    initialLocation: '/splash',
    redirect: (BuildContext context, GoRouterState state) {
      if (!splashComplete) {
        return state.matchedLocation == '/splash' ? null : '/splash';
      }
      if (authAsync.isLoading) {
        return null;
      }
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
