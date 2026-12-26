import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:bustrack/core/router/app_router.dart';
import 'package:bustrack/core/theme/app_theme.dart';
import 'package:bustrack/features/auth/domain/auth_repository.dart';
import 'package:bustrack/features/auth/domain/user_profile.dart';
import 'package:bustrack/features/auth/presentation/auth_providers.dart';
import 'package:bustrack/features/auth/presentation/login_screen.dart';
import 'package:bustrack/features/splash/presentation/splash_screen.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  group('Role guard redirects', () {
    test('incomplete splash redirects to /splash', () {
      expect(
        resolveRoleRedirect(
          location: '/passenger',
          onboardingSeen: true,
          user: null,
          splashComplete: false,
        ),
        '/splash',
      );
    });

    test('unauthenticated user before onboarding goes to /onboarding', () {
      expect(
        resolveRoleRedirect(
          location: '/passenger',
          onboardingSeen: false,
          user: null,
        ),
        '/onboarding',
      );
    });

    test('unauthenticated user after onboarding goes to /login', () {
      expect(
        resolveRoleRedirect(
          location: '/passenger',
          onboardingSeen: true,
          user: null,
        ),
        '/login',
      );
    });

    test('passenger cannot access /admin or /driver', () {
      const passenger = UserProfile(uid: 'u1', role: UserRole.passenger);
      expect(
        resolveRoleRedirect(
          location: '/admin',
          onboardingSeen: true,
          user: passenger,
        ),
        '/passenger',
      );
      expect(
        resolveRoleRedirect(
          location: '/driver',
          onboardingSeen: true,
          user: passenger,
        ),
        '/passenger',
      );
    });

    test('driver on /login redirects to /driver', () {
      const driver = UserProfile(uid: 'd1', role: UserRole.driver);
      expect(
        resolveRoleRedirect(
          location: '/login',
          onboardingSeen: true,
          user: driver,
        ),
        '/driver',
      );
    });

    test('admin can access /admin and is blocked from /passenger', () {
      const admin = UserProfile(uid: 'a1', role: UserRole.admin);
      expect(
        resolveRoleRedirect(
          location: '/admin',
          onboardingSeen: true,
          user: admin,
        ),
        isNull,
      );
      expect(
        resolveRoleRedirect(
          location: '/passenger',
          onboardingSeen: true,
          user: admin,
        ),
        '/admin',
      );
    });
  });

  group('LoginScreen widget tests', () {
    testWidgets('renders email & password form and signs in with email', (
      tester,
    ) async {
      final mockRepo = MockAuthRepository();
      when(
        () => mockRepo.signInWithEmail(
          email: 'rider@bustrack.app',
          password: 'password123',
        ),
      ).thenAnswer(
        (_) async => const UserProfile(
          uid: 'u1',
          name: 'Rider',
          email: 'rider@bustrack.app',
          role: UserRole.passenger,
        ),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [authRepositoryProvider.overrideWithValue(mockRepo)],
          child: MaterialApp(
            theme: AppTheme.light(),
            home: const LoginScreen(),
          ),
        ),
      );

      expect(find.text('Welcome back'), findsOneWidget);
      expect(find.text('Phone OTP'), findsNothing);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Email address'),
        'rider@bustrack.app',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Password'),
        'password123',
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Sign In'));
      await tester.pumpAndSettle();

      verify(
        () => mockRepo.signInWithEmail(
          email: 'rider@bustrack.app',
          password: 'password123',
        ),
      ).called(1);
    });
  });

  group('SplashScreen widget tests', () {
    testWidgets('expands, reveals BusSync, and marks splash complete', (
      tester,
    ) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.light(),
            home: const SplashScreen(),
          ),
        ),
      );

      expect(container.read(splashCompleteProvider), isFalse);

      // At 1.8s, bus has driven off while app name hasn't revealed yet (delayed 1s)
      await tester.pump(const Duration(milliseconds: 1800));
      expect(find.text('LIVE FLEET SYNC'), findsNothing);

      // Advance past the remaining 3.5s animation + 450ms settle timer
      await tester.pump(const Duration(milliseconds: 1800));
      await tester.pump(const Duration(milliseconds: 600));

      expect(find.text('LIVE FLEET SYNC'), findsOneWidget);
      expect(container.read(splashCompleteProvider), isTrue);
    });

    test('routerProvider keeps a single GoRouter instance on auth changes', () {
      final container = ProviderContainer(
        overrides: [
          currentUserProvider.overrideWith((ref) => Stream.value(null)),
        ],
      );
      addTearDown(container.dispose);

      final firstRouter = container.read(routerProvider);
      container.read(onboardingSeenProvider.notifier).setSeen(true);
      container.read(splashCompleteProvider.notifier).markComplete();
      final secondRouter = container.read(routerProvider);

      expect(identical(firstRouter, secondRouter), isTrue);
    });
  });
}
