import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bustrack/core/map/transit_map_view.dart';
import 'package:bustrack/core/theme/app_theme.dart';
import 'package:bustrack/core/utils/marker_layout.dart';
import 'package:bustrack/core/utils/polyline_codec.dart';
import 'package:bustrack/core/widgets/bus_3d_marker.dart';
import 'package:bustrack/core/widgets/status_views.dart';
import 'package:bustrack/features/admin/presentation/admin_providers.dart';
import 'package:bustrack/features/auth/domain/user_profile.dart';
import 'package:bustrack/features/auth/presentation/auth_providers.dart';
import 'package:bustrack/features/passenger/presentation/passenger_home_screen.dart';
import 'package:bustrack/features/passenger/presentation/passenger_providers.dart';
import 'package:bustrack/features/passenger/presentation/passenger_routes_screen.dart';
import 'package:bustrack/features/shared/domain/transit_models.dart';

void main() {
  group('Passenger utilities & live status', () {
    test('formatDistance handles metric and imperial units', () {
      expect(formatDistance(632), '632 m');
      expect(formatDistance(1500), '1.5 km');
      expect(formatDistance(1609.344, useMiles: true), '1.0 mi');
    });

    test('deriveBusLiveStatus flags stale > 60s as offline', () {
      final staleTs = DateTime.now()
          .subtract(const Duration(seconds: 75))
          .millisecondsSinceEpoch;
      final freshTs = DateTime.now().millisecondsSinceEpoch;

      expect(
        deriveBusLiveStatus(
          LiveBusLocation(
            busId: 'b1',
            lat: 30.7,
            lng: 76.7,
            status: 'running',
            ts: staleTs,
          ),
          'active',
        ),
        BusLiveStatus.offline,
      );
      expect(
        deriveBusLiveStatus(
          LiveBusLocation(
            busId: 'b1',
            lat: 30.7,
            lng: 76.7,
            status: 'running',
            ts: freshTs,
          ),
          'active',
        ),
        BusLiveStatus.running,
      );
    });

    test('separateOverlappingBuses fans out colocated buses cleanly', () {
      const sharedPos = GeoPoint(30.7333, 76.7794);
      final separated = separateOverlappingBuses([
        const MapBusMarker(busId: 'b1', label: 'Bus 1207', position: sharedPos),
        const MapBusMarker(busId: 'b2', label: 'Bus 1208', position: sharedPos),
        const MapBusMarker(
          busId: 'b3',
          label: 'Bus 2704',
          position: GeoPoint(30.7550, 76.8050),
        ),
      ], zoom: 14.5);

      expect(separated.length, 3);
      expect(separated[0].wasSeparated, isTrue);
      expect(separated[1].wasSeparated, isTrue);
      expect(separated[2].wasSeparated, isFalse);
      expect(
        separated[0].displayPosition.lat != separated[1].displayPosition.lat ||
            separated[0].displayPosition.lng !=
                separated[1].displayPosition.lng,
        isTrue,
      );
    });
  });

  testWidgets('Bus3DMarkerWidget renders 3D model and label without overflow', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: const Scaffold(
          body: Center(
            child: Bus3DMarkerWidget(
              label: 'Bus 1207',
              headingDegrees: 45,
              bodyColor: AppColors.busAmber,
              badgeColor: AppColors.primaryLight,
              isSelected: true,
            ),
          ),
        ),
      ),
    );
    expect(find.text('Bus 1207'), findsOneWidget);
    expect(find.byType(CustomPaint), findsAtLeastNWidgets(1));
  });

  group('PassengerHomeView widget test', () {
    testWidgets(
      'renders Where is my bus, Live position, and Route stops timeline',
      (tester) async {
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
              driversStreamProvider.overrideWith(
                (ref) => Stream.value(const []),
              ),
              liveBusLocationsProvider.overrideWith(
                (ref) => Stream.value({
                  'bus-1207': LiveBusLocation(
                    busId: 'bus-1207',
                    lat: 30.7510,
                    lng: 76.8000,
                    speed: 9.0,
                    heading: 180,
                    routeId: 'route-12',
                    nextStopId: 's2',
                    status: 'running',
                    ts: nowMs,
                  ),
                }),
              ),
            ],
            child: MaterialApp(
              theme: AppTheme.light(),
              home: const Scaffold(body: PassengerHomeView()),
            ),
          ),
        );

        await tester.pump(const Duration(milliseconds: 200));

        expect(find.text('Where is my bus?'), findsOneWidget);
        expect(find.text('Live position'), findsOneWidget);
        expect(find.text('Bus 1207'), findsAtLeastNWidgets(1));
        await tester.scrollUntilVisible(
          find.text('Route stops'),
          250,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('Route stops'), findsOneWidget);
        expect(find.text('Bus 1207 is here'), findsOneWidget);
      },
    );

    testWidgets(
      'PassengerRoutesAndNearbyView matches reference Routes cards & segments',
      (tester) async {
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
                    distanceMeters: 10800,
                    stopIds: ['s1', 's2', 's3'],
                  ),
                ]),
              ),
              stopsStreamProvider.overrideWith(
                (ref) => Stream.value(const [
                  StopItem(
                    id: 's1',
                    name: 'Central Station',
                    lat: 30.7333,
                    lng: 76.7794,
                  ),
                  StopItem(
                    id: 's2',
                    name: 'Market Square',
                    lat: 30.7385,
                    lng: 76.7858,
                  ),
                  StopItem(
                    id: 's3',
                    name: 'Museum Quarter',
                    lat: 30.7489,
                    lng: 76.7975,
                  ),
                ]),
              ),
              liveBusLocationsProvider.overrideWith(
                (ref) => Stream.value({
                  'bus-1207': LiveBusLocation(
                    busId: 'bus-1207',
                    lat: 30.7385,
                    lng: 76.7858,
                    routeId: 'route-12',
                    status: 'running',
                    ts: nowMs,
                  ),
                }),
              ),
            ],
            child: MaterialApp(
              theme: AppTheme.light(),
              home: const Scaffold(body: PassengerRoutesAndNearbyView()),
            ),
          ),
        );

        await tester.pumpAndSettle();

        expect(find.text('Routes'), findsOneWidget);
        expect(find.text('All'), findsOneWidget);
        expect(find.text('Nearby'), findsOneWidget);
        expect(find.text('Saved'), findsOneWidget);
        expect(find.text('Riverside Express'), findsOneWidget);
        expect(find.text('1 bus live'), findsOneWidget);
      },
    );
  });
}
