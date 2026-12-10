import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:bustrack/core/map/transit_map_view.dart';
import 'package:bustrack/core/theme/app_theme.dart';
import 'package:bustrack/features/admin/presentation/admin_providers.dart';
import 'package:bustrack/features/auth/domain/user_profile.dart';
import 'package:bustrack/features/auth/presentation/auth_providers.dart';
import 'package:bustrack/features/driver/data/driver_repository.dart';
import 'package:bustrack/features/driver/presentation/driver_providers.dart';
import 'package:bustrack/features/driver/presentation/driver_today_screen.dart';
import 'package:bustrack/features/passenger/presentation/passenger_alerts_screen.dart';
import 'package:bustrack/features/passenger/presentation/passenger_home_screen.dart';
import 'package:bustrack/features/passenger/presentation/passenger_providers.dart';
import 'package:bustrack/features/shared/domain/transit_models.dart';

class _MockDriverRepo extends Mock implements DriverRepository {}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'End-to-end flow: driver starts trip -> passenger sees bus move -> arrival alert appears',
    (tester) async {
      final mockDriverRepo = _MockDriverRepo();
      final liveStreamCtrl =
          StreamController<Map<String, LiveBusLocation>>.broadcast();
      final alertsStreamCtrl = StreamController<List<AlertItem>>.broadcast();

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
          id: 'trip-e2e',
          busId: 'bus-1207',
          driverId: 'driver-1',
          routeId: 'route-12',
          status: 'running',
        ),
      );

      // 1) Driver starts trip
      var driverStarted = false;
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
              (ref) => Stream.value(const []),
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
              body: DriverTodayView(onTripStarted: () => driverStarted = true),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('START TRIP'));
      await tester.pumpAndSettle();
      expect(driverStarted, isTrue);

      // 2) Passenger sees bus move & receive arrival notification alert
      final nowMs = DateTime.now().millisecondsSinceEpoch;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            currentUserProvider.overrideWith(
              (ref) => Stream.value(
                const UserProfile(
                  uid: 'p1',
                  name: 'Ananya',
                  role: UserRole.passenger,
                ),
              ),
            ),
            isOfflineProvider.overrideWith((ref) => Stream.value(false)),
            busesStreamProvider.overrideWith(
              (ref) => Stream.value(const [
                BusItem(
                  id: 'bus-1207',
                  plateNumber: 'PB-65-BT-1207',
                  busCode: '1207',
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
                  stopIds: ['s1', 's2'],
                ),
              ]),
            ),
            stopsStreamProvider.overrideWith(
              (ref) => Stream.value(const [
                StopItem(
                  id: 's1',
                  name: 'Riverside Park',
                  lat: 30.7536,
                  lng: 76.8032,
                ),
                StopItem(
                  id: 's2',
                  name: 'Museum Quarter',
                  lat: 30.7489,
                  lng: 76.7975,
                ),
              ]),
            ),
            driversStreamProvider.overrideWith((ref) => Stream.value(const [])),
            liveBusLocationsProvider.overrideWith(
              (ref) => liveStreamCtrl.stream,
            ),
            recentAlertsProvider.overrideWith((ref) => alertsStreamCtrl.stream),
            subscriptionsProvider.overrideWith((ref) async => const []),
            tripHistoryProvider.overrideWith((ref) async => const []),
          ],
          child: MaterialApp(
            theme: AppTheme.light(),
            home: const Scaffold(
              body: Column(
                children: [
                  Expanded(child: PassengerHomeView()),
                  SizedBox(height: 180, child: PassengerAlertsAndHistoryView()),
                ],
              ),
            ),
          ),
        ),
      );

      liveStreamCtrl.add({
        'bus-1207': LiveBusLocation(
          busId: 'bus-1207',
          lat: 30.7510,
          lng: 76.8000,
          speed: 9.5,
          heading: 180,
          routeId: 'route-12',
          nextStopId: 's2',
          status: 'running',
          ts: nowMs,
        ),
      });
      alertsStreamCtrl.add([
        AlertItem(
          id: 'a1',
          type: 'announcement',
          busId: 'bus-1207',
          routeId: 'route-12',
          message: 'Bus 1207 has arrived at Museum Quarter.',
          createdAt: DateTime.now().toIso8601String(),
        ),
      ]);

      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Bus 1207'), findsAtLeastNWidgets(1));
      expect(
        find.text('Bus 1207 has arrived at Museum Quarter.'),
        findsOneWidget,
      );

      await liveStreamCtrl.close();
      await alertsStreamCtrl.close();
    },
  );
}
