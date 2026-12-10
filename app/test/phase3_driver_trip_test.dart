import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:bustrack/core/map/transit_map_view.dart';
import 'package:bustrack/core/theme/app_theme.dart';
import 'package:bustrack/core/utils/polyline_codec.dart';
import 'package:bustrack/features/admin/presentation/admin_providers.dart';
import 'package:bustrack/features/auth/domain/user_profile.dart';
import 'package:bustrack/features/auth/presentation/auth_providers.dart';
import 'package:bustrack/features/driver/data/driver_repository.dart';
import 'package:bustrack/features/driver/presentation/driver_providers.dart';
import 'package:bustrack/features/driver/presentation/driver_today_screen.dart';
import 'package:bustrack/features/shared/domain/transit_models.dart';

class MockDriverRepository extends Mock implements DriverRepository {}

void main() {
  group('Driver geofence & polyline helpers', () {
    test('isWithinGeofence detects 50m radius accurately', () {
      const stop = GeoPoint(30.7333, 76.7794);
      const near = GeoPoint(30.7335, 76.7794); // ~22m north
      const far = GeoPoint(30.7350, 76.7794); // ~189m north

      expect(isWithinGeofence(near, stop, 50.0), isTrue);
      expect(isWithinGeofence(far, stop, 50.0), isFalse);
    });
  });

  group('DriverTodayView trip start widget test', () {
    testWidgets('displays assigned bus/route and triggers START TRIP', (
      tester,
    ) async {
      final mockDriverRepo = MockDriverRepository();
      var startedCallbackInvoked = false;

      when(
        () => mockDriverRepo.startTrip(
          scheduleId: any(named: 'scheduleId'),
          busId: 'bus-1207',
          routeId: 'route-12',
          lat: any(named: 'lat'),
          lng: any(named: 'lng'),
        ),
      ).thenAnswer(
        (_) async => const TripItem(
          id: 'trip-99',
          busId: 'bus-1207',
          driverId: 'driver-1',
          routeId: 'route-12',
          status: 'running',
        ),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            currentUserProvider.overrideWith(
              (ref) => Stream.value(
                const UserProfile(
                  uid: 'driver-1',
                  name: 'Harpreet',
                  role: UserRole.driver,
                ),
              ),
            ),
            busesStreamProvider.overrideWith(
              (ref) => Stream.value(const [
                BusItem(
                  id: 'bus-1207',
                  plateNumber: 'PB-65-BT-1207',
                  busCode: '1207',
                  assignedDriverId: 'driver-1',
                  currentRouteId: 'route-12',
                ),
              ]),
            ),
            routesStreamProvider.overrideWith(
              (ref) => Stream.value(const [
                RouteItem(
                  id: 'route-12',
                  name: 'Riverside Express',
                  code: '12',
                ),
              ]),
            ),
            schedulesStreamProvider.overrideWith(
              (ref) => Stream.value(const [
                ScheduleItem(
                  id: 'sched-1',
                  routeId: 'route-12',
                  busId: 'bus-1207',
                  driverId: 'driver-1',
                  daysOfWeek: [1, 2, 3, 4, 5],
                  startTime: '08:00',
                  endTime: '10:30',
                ),
              ]),
            ),
            driverActiveTripProvider.overrideWith((ref) => Stream.value(null)),
            driverRepositoryProvider.overrideWithValue(mockDriverRepo),
            currentGeoPointFetcherProvider.overrideWithValue(
              () async => const GeoPoint(30.7333, 76.7794),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.light(),
            home: Scaffold(
              body: DriverTodayView(
                onTripStarted: () => startedCallbackInvoked = true,
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Bus 1207'), findsOneWidget);
      expect(find.text('Route 12 · Riverside Express'), findsNWidgets(2));
      expect(find.text('START TRIP'), findsOneWidget);

      await tester.tap(find.text('START TRIP'));
      await tester.pumpAndSettle();

      verify(
        () => mockDriverRepo.startTrip(
          scheduleId: 'sched-1',
          busId: 'bus-1207',
          routeId: 'route-12',
          lat: any(named: 'lat'),
          lng: any(named: 'lng'),
        ),
      ).called(1);
      expect(startedCallbackInvoked, isTrue);
    });
  });
}
