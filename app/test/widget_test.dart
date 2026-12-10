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

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  group('Role guard redirects', () {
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
    testWidgets('renders email & phone tabs and signs in with email', (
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

      expect(find.text('Email & Password'), findsOneWidget);
      expect(find.text('Phone OTP'), findsOneWidget);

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
}
