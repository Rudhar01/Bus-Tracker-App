# BusTrack — Complete Architecture, File-by-File Reference & Interview Guide

---

## 1. End-to-End System Overview

**BusTrack** is a production-grade, multi-role, multi-tenant-ready real-time bus tracking system built with:
- **Flutter** (Single codebase for Android, iOS, and Web; Riverpod state management, `go_router`, `freezed`, `flutter_map` + OpenStreetMap).
- **FastAPI (Python 3.12)** (REST `/api/v1`, WebSocket `/ws/live`, OSRM routing/ETA, APScheduler background workers).
- **Firebase** (Authentication + Custom Claims, Cloud Firestore for master/transactional data, Realtime Database for high-frequency live GPS & trip history, Cloud Messaging for push notifications, Cloud Storage for images).

```mermaid
flowchart TB
    subgraph Clients["Flutter App (Android / iOS / Web)"]
        AUTH_UI["Auth & Onboarding\nEmail/Password + Phone OTP"]
        P_UI["Passenger Role\nLive Map, 3D Bus Markers, ETA, Alerts"]
        D_UI["Driver Role\nStart/End Trip, Background GPS, Geofence, SOS"]
        A_UI["Admin Role\nFleet Map, CRUD, OSRM Route Builder, Replay, Charts"]
    end

    subgraph Firebase["Firebase Platform"]
        FAUTH["Firebase Auth\nCustom Claims: role, assignedBusId, tenantId"]
        FS["Cloud Firestore\nusers, buses, drivers, routes, stops, schedules, trips, alerts, subscriptions, feedback"]
        RTDB["Realtime Database\n/live/{busId} & /history/{tripId}"]
        FCM["Cloud Messaging (FCM)\nArrival, Proximity, Delay, SOS, Broadcasts"]
    end

    subgraph Backend["FastAPI Backend"]
        REST["REST API (/api/v1)\nToken Guard + RBAC"]
        WS["WebSocket (/ws/live)\nLive Snapshot + Heartbeat"]
        OSRM["Routing & ETA Engine\nOSRM API + Speed Smoothing + Fallback"]
        WK["APScheduler Workers (10s / 15m / 6h)\nOffline 60s, Geofence, FCM, Daily Trips, TTL"]
    end

    Clients -- "Bearer Firebase ID Token" --> REST
    Clients -- "WS + Token" --> WS
    Clients -- "Direct RTDB / Firestore Streams" --> Firebase
    Backend -- "firebase-admin SDK" --> Firebase
    OSRM -- "HTTPS Polyline" --> EXT["OSRM Public API"]
```

---

## 2. Core Runtime Flows (Step by Step)

### Flow A: Authentication & Role-Based Routing
1. User completes `app/lib/features/onboarding/presentation/onboarding_screen.dart` (`onboarding_seen` saved in `SharedPreferences`).
2. User signs in via **Email/Password** or **Phone OTP** on `app/lib/features/auth/presentation/login_screen.dart`.
3. `app/lib/features/auth/data/firebase_auth_repository.dart` calls `POST /api/v1/users/bootstrap` with the Firebase ID token.
4. Backend `backend/app/api/v1/users.py` verifies the token via `firebase-admin`, ensures a `users/{uid}` Firestore document exists, and stamps default custom claims (`role: "passenger"`, `tenantId: "default"`) if absent.
5. Flutter refreshes the ID token if claims were just added, then `app/lib/core/router/app_router.dart` runs `resolveRoleRedirect(...)` to send:
   - `passenger` -> `/passenger`
   - `driver` -> `/driver`
   - `admin` -> `/admin`
   and blocks cross-role route access.

### Flow B: Admin Master Data & OSRM Route Building
1. Admin opens **Fleet CRUD**, **Routes & Stops**, or **Schedules**.
2. Creating a driver (`POST /api/v1/admin/drivers` in `backend/app/api/v1/admin_master.py`) creates a Firebase Auth user, stamps `{role: "driver", assignedBusId, tenantId}` custom claims, writes `users/{uid}` + `drivers/{uid}`, and links `buses/{busId}.assignedDriverId`.
3. In **Stops Map**, tapping anywhere on the map opens a dialog to save stop coordinates + geofence radius (`geohash` computed on backend).
4. In **Route Builder**, Admin drags stops to reorder (`ReorderableListView`) and taps **Build OSRM Polyline** (`POST /api/v1/routes/{id}/build-polyline`), which queries OSRM (`routing.py`) for road-following geometry (falling back to haversine + 28 km/h average speed if OSRM is unavailable) and persists the encoded polyline & distance to Firestore.

### Flow C: Driver Trip, Background GPS, Offline Buffer & Geofence Arrival
```mermaid
sequenceDiagram
    participant D as Driver App
    participant Q as SQLite gps_buffer
    participant API as FastAPI Backend
    participant RTDB as Firebase RTDB
    participant WK as Background Worker
    participant P as Passenger App

    D->>API: POST /api/v1/trips/start
    API->>RTDB: Seed /live/{busId} (status=running)
    loop Every 3-5s (adaptive to speed)
        alt Online
            D->>RTDB: Update /live/{busId} & push /history/{tripId}
            D->>API: Flush buffered points if any (/telemetry-batch)
            D->>D: Check 50m stop geofence -> POST /arrive-stop
        else Offline / Poor Network
            D->>Q: Enqueue point locally in SQLite
        end
    end
    WK->>RTDB: Poll /live every 10s
    WK->>WK: Check >60s stale -> mark offline + alert admin
    WK->>WK: Compute ETA to subscribed stops -> FCM Push
    RTDB-->>P: Live stream updates 3D bus marker smoothly
```

### Flow D: Passenger Live Tracking, 3D Bus Markers & Visual Separation
1. `passenger_providers.dart` streams RTDB `/live` (caching the latest snapshot locally for offline fallback) and watches connectivity (`connectivity_plus`).
2. `passenger_home_screen.dart` displays:
   - **Live Fleet Radar** hero card + **Where is my bus?** search & status chips (`Running`, `Delayed`, `Not Started`, `Offline`).
   - **Live position** interactive map card with `Follow bus`, full-screen expand (`_FullScreenLiveMapPage`), and floating `+`/`-`/recenter zoom buttons.
   - `bus_detail_sheet.dart` with live speed, distance, OSRM/smoothed ETA (`GET /api/v1/eta`), occupancy, call driver button, and a dynamic **Route stops** vertical timeline showing `"Bus XXXX is here"`.
3. `flutter_map_adapter.dart` passes bus markers through `separateOverlappingBuses(...)` (`marker_layout.dart`) so buses within 45 m fan out in a zoom-scaled ring with tether lines, then renders each bus using `Bus3DMarkerWidget` with smooth position & heading interpolation.

---

## 3. Complete File-by-File Reference

### A. Root, Firebase & Docs
| File | Responsibility |
| :--- | :--- |
| `.gitignore` | Excludes secrets (`backend/service-account.json`, `.env`), Python venv/caches, Flutter build artifacts, and Firebase debug logs. |
| `README.md` | Project overview, Mermaid architecture diagram, Firebase/Backend/Flutter setup, and release build commands. |
| `firebase/firebase.json` | Maps Firebase CLI targets (`database`, `firestore`, `auth`) to rules and index files. |
| `firebase/.firebaserc` | Binds default project alias to `bustrack-live-2026`. |
| `firebase/firestore.rules` | Enforces RBAC via `request.auth.token.role` custom claims: passengers read public master data & manage only own profile/subscriptions/feedback; drivers update only own active trips & alerts; admins have full access. |
| `firebase/firestore.indexes.json` | Composite indexes for `trips`, `alerts`, `subscriptions`, and `schedules` queries. |
| `firebase/database.rules.json` | RTDB rules: signed-in read on `/live`; writes restricted to admins or drivers whose `assignedBusId` claim matches `$busId`, validating `lat`, `lng`, `ts`. |
| `firebase/storage.rules` | Restricts image uploads (`< 5 MB`, `image/*`) to admins for `buses/` and profile owners/admins for `users/`. |
| `docs/api.md` | Concise catalog of REST and WebSocket endpoints. |
| `docs/demo-guide.md` | Step-by-step walkthrough with demo credentials for Admin, Driver, and Passenger testing. |
| `docs/PROGRESS.md` | Phase-by-phase build log across Phases 0–8. |

---

### B. FastAPI Backend (`/backend`)

#### Core & Configuration
| File | Responsibility |
| :--- | :--- |
| `backend/pyproject.toml` | Declares Python 3.11+ dependencies (`fastapi`, `firebase-admin`, `httpx`, `apscheduler`, `slowapi`, `structlog`, `polyline`), `ruff`, `mypy`, and `pytest` config. |
| `backend/.env.example` | Template for environment variables (Firebase project/RTDB URL/credentials, OSRM URL, speed/geofence/timeout/TTL tuning). |
| `backend/Dockerfile` | Multi-layer Python 3.12-slim container running `uvicorn app.main:app` on port 8000. |
| `backend/docker-compose.yml` | Orchestrates `bustrack-api` with `.env`, read-only `service-account.json` volume mount, and HTTP `/api/v1/health` healthcheck. |
| `backend/app/main.py` | App factory (`create_app()`), lifespan hooks (`init_firebase`, `start_background_workers`), `slowapi` rate limiting, CORS, `X-Request-ID` middleware, and unified JSON error handlers. |
| `backend/app/core/config.py` | `Settings` (`BaseSettings`) with cached `get_settings()` and CORS origin parser. |
| `backend/app/core/logging.py` | Configures `structlog` JSON logging with ISO timestamps and context vars. |
| `backend/app/core/firebase.py` | Initializes `firebase_admin` from file path or JSON env string and exposes typed accessors for Firestore, RTDB, Auth, Messaging, and Storage. |
| `backend/app/core/security.py` | Verifies Bearer Firebase ID tokens (`verify_firebase_token`), maps custom claims into `AuthenticatedUser`, and provides `require_roles(...)` FastAPI RBAC dependency. |

#### Schemas (Pydantic v2)
| File | Responsibility |
| :--- | :--- |
| `backend/app/schemas/common.py` | `ErrorResponse`, `HealthResponse`, and generic `PaginatedResponse[T]`. |
| `backend/app/schemas/user.py` | `UserBootstrapRequest`, `UserUpdateRequest`, `FcmTokenRequest`, `FavoritesSchema`, `UserProfileResponse`. |
| `backend/app/schemas/transit.py` | Create/Update/Out schemas for `Bus`, `Driver`, `Stop`, `Route`, `Schedule`, and `BuildPolylineResult`. |
| `backend/app/schemas/trips.py` | `TripStartRequest`, `TripEndRequest`, `ArriveStopRequest`, `TripIssueRequest`, `TripSosRequest`, `TelemetryBatchRequest`, `TripOut`, `AlertOut`. |
| `backend/app/schemas/passenger.py` | `EtaResponse`, `NearbyStopOut`, `ArrivingBusPreview`, `SearchResultsOut`, `SubscriptionCreate/Out`, `FeedbackCreate/Out`. |

#### Services & Workers
| File | Responsibility |
| :--- | :--- |
| `backend/app/services/routing.py` | Base32 `encode_geohash`, `haversine_meters`, `total_path_meters`, and async `build_route_polyline` calling OSRM `/route/v1/driving` with straight-line/avg-speed fallback. |
| `backend/app/services/eta.py` | Projects live bus & target stop onto the route polyline (`remaining_polyline_meters`) and blends live speed (`0.65 * live + 0.35 * historical`) into `EtaEstimate` with `high`/`medium`/`low` confidence. |
| `backend/app/services/geofence.py` | Pure `evaluate_stop_arrival(...)` (50 m default radius) and `find_next_unvisited_stop(...)`. |
| `backend/app/services/notifications.py` | Batched FCM multicast sender (`send_fcm_to_tokens`), `notify_route_subscribers`, and `notify_admins`. |
| `backend/app/workers/scheduler.py` | APScheduler background jobs: `monitor_live_buses_job` (every 10 s: 60 s offline detection, geofence arrivals, proximity FCM alerts), `generate_daily_scheduled_trips_job` (every 15 min), and `cleanup_old_history_job` (every 6 h TTL cleanup). |

#### API Routers (`/api/v1`)
| File | Responsibility |
| :--- | :--- |
| `backend/app/api/v1/router.py` | Aggregates all v1 routers under `/api/v1`. |
| `backend/app/api/v1/health.py` | `GET /health` returning environment & Firebase readiness. |
| `backend/app/api/v1/users.py` | `POST /users/bootstrap`, `GET/PUT /users/me`, `POST /users/fcm-token`. |
| `backend/app/api/v1/admin_master.py` | Full paginated CRUD for buses, drivers (`POST /admin/drivers` with Auth + custom claims), stops, routes (+ `POST /routes/{id}/build-polyline`), and schedules. |
| `backend/app/api/v1/trips.py` | `GET /trips/active`, `POST /trips/start`, `POST /trips/{id}/end`, `POST /trips/{id}/arrive-stop`, `POST /trips/{id}/issue`, `POST /trips/{id}/sos`, `POST /trips/{id}/telemetry-batch`. |
| `backend/app/api/v1/passenger.py` | `GET /eta`, `GET /stops/nearby`, `GET /routes/search`, `subscriptions` CRUD, `feedback` GET/POST, `GET /trips/history`. |
| `backend/app/api/v1/ws.py` | `WS /ws/live` streaming `/live` snapshots every 2 s with optional `routeId` filter and `ping`/`pong` heartbeat. |
| `backend/app/api/v1/admin_analytics.py` | `GET /analytics/summary`, `GET /trips/{id}/replay`, `POST /announcements`, `GET /alerts`, `POST /alerts/{id}/resolve`, `POST /feedback/{id}/resolve`. |

#### Scripts & Backend Tests
| File | Responsibility |
| :--- | :--- |
| `backend/scripts/seed.py` | Idempotently seeds 1 admin, 2 drivers, 1 passenger, 10 stops, 3 OSRM-routed routes, 5 buses, and 2 schedules. |
| `backend/scripts/simulator.py` | Densifies route polylines and moves active buses smoothly across RTDB `/live/{busId}` and `/history/{tripId}` with geofence arrival logging. |
| `backend/app/tests/test_phase1_auth_and_health.py` | Health endpoint, missing token 401, custom claims mapping, unknown role fallback, and `/users/bootstrap`. |
| `backend/app/tests/test_phase2_admin_crud_and_routing.py` | Geohash/haversine, OSRM fallback, role guard 403 on bus create, and polyline persistence. |
| `backend/app/tests/test_phase3_trips_and_geofence.py` | 50 m geofence evaluation, driver trip start, and passenger 403 rejection. |
| `backend/app/tests/test_phase4_eta_and_passenger.py` | Polyline ETA smoothing, stationary bus speed fallback, and `/eta` API test. |
| `backend/app/tests/test_phase5_and_6_workers_analytics.py` | 60 s offline bus detection, worker proximity FCM notification trigger, and analytics summary metrics. |

---

### C. Flutter App (`/app`)

#### Entrypoint, Config, Theme, Routing & Core Utilities
| File | Responsibility |
| :--- | :--- |
| `app/pubspec.yaml` | Declares Flutter/Firebase/Riverpod/GoRouter/Freezed/`flutter_map`/`fl_chart`/`sqflite` dependencies and `assets/images/`. |
| `app/lib/main.dart` | Initializes Flutter bindings, idempotent Firebase setup (`DefaultFirebaseOptions.ensureInitialized()`), loads persisted user preferences, and mounts `BusTrackApp`. |
| `app/lib/app.dart` | Root `MaterialApp.router` wiring light/dark themes, `en/hi/pa` localization delegates, `GoRouter`, and FCM token registration on sign-in. |
| `app/lib/firebase_options.dart` | Platform Firebase options for Android, iOS, and Web (`bustrack-live-2026` + `asia-southeast1` RTDB URL) and `ensureInitialized()`. |
| `app/lib/core/config/app_config.dart` | Reads `--dart-define=FLAVOR`, `MAP_PROVIDER`, `API_BASE_URL`, `TENANT_ID`; auto-maps Android emulator host to `10.0.2.2:8000`. |
| `app/lib/core/theme/app_theme.dart` | Defines Midnight Navy, Royal Cobalt, Emerald Teal, and Signal Gold Material 3 Light & Dark themes and `heroGradient`. |
| `app/lib/core/router/app_router.dart` | `GoRouter` setup and `resolveRoleRedirect(...)` enforcing onboarding, login, and role-isolated routes (`/passenger`, `/driver`, `/admin`). |
| `app/lib/core/network/api_client.dart` | Configured `Dio` client that injects fresh Firebase ID tokens into every request's `Authorization` header plus `extractApiError()`. |
| `app/lib/core/services/fcm_service.dart` | Requests notification permissions and registers/refreshes device FCM tokens with `/users/fcm-token`. |
| `app/lib/core/utils/polyline_codec.dart` | Encoded polyline decoder (`decodePolyline`), `haversineMeters`, `isWithinGeofence`, and metric/imperial `formatDistance`. |
| `app/lib/core/utils/marker_layout.dart` | `separateOverlappingBuses(...)` algorithm detecting buses within 45 m and arranging them around a zoom-scaled ring with anchor tethers. |
| `app/lib/core/widgets/bus_3d_marker.dart` | `Bus3DMarkerWidget` + `_Bus3DPainter` rendering a detailed heading-rotated 3D bus (roof AC, windshield, side windows, mirrors, headlights, taillights, shadow, selection ring). |
| `app/lib/core/widgets/status_views.dart` | Shared `LivePulsePill`, `BusStatusChip`, `OfflineBanner`, `AppEmptyState`, `AppErrorState`, and `AppSkeletonBox`. |

#### Abstract Map Layer
| File | Responsibility |
| :--- | :--- |
| `app/lib/core/map/transit_map_view.dart` | Platform-agnostic `GeoPoint`, `MapBusMarker`, `MapStopMarker`, `MapRoutePolyline`, and abstract `TransitMapView` contract. |
| `app/lib/core/map/flutter_map_adapter.dart` | `flutter_map` (OSM) implementation with dark-mode tile inversion filter, smooth 900 ms position/heading interpolation, radial overlap separation + tethers, `Bus3DMarkerWidget`, full pinch/scroll zoom, and floating `+`/`-`/recenter controls. |
| `app/lib/core/map/transit_map_factory.dart` | Config-flag switch (`MapProvider.osm` vs `MapProvider.google`) returning the active map widget without changing feature screens. |

#### Localization & Native Configs
| File | Responsibility |
| :--- | :--- |
| `app/l10n.yaml` & `lib/l10n/*.arb` | Generates `AppLocalizations` for English (`en`), Hindi (`hi`), and Punjabi (`pa`). |
| `app/android/app/build.gradle.kts` | Configures `minSdk >= 24`, `google-services`, `resValues = true`, and `dev`/`prod` product flavors. |
| `app/android/app/src/main/AndroidManifest.xml` | Declares foreground/background location, internet, wake lock, and notification permissions. |
| `app/ios/Runner/Info.plist` | Declares iOS `WhenInUse`/`Always` location descriptions and `UIBackgroundModes` (`location`, `fetch`, `remote-notification`). |

#### Features: Auth, Onboarding & Shared
| File | Responsibility |
| :--- | :--- |
| `app/lib/features/auth/domain/user_profile.dart` | Freezed `UserProfile`, `UserFavorites`, and `UserRole` enum (`+ .freezed.dart / .g.dart`). |
| `app/lib/features/auth/domain/auth_repository.dart` | Abstract contract for auth & profile operations. |
| `app/lib/features/auth/data/firebase_auth_repository.dart` | Implements Email/Password, Phone OTP, `/users/bootstrap`, Firestore fallback, profile updates, and sign-out. |
| `app/lib/features/auth/presentation/auth_providers.dart` | Riverpod 3 providers (`authRepositoryProvider`, `currentUserProvider`, `onboardingSeenProvider`, `themeModeProvider`, `localeProvider`, `useMilesProvider`). |
| `app/lib/features/auth/presentation/login_screen.dart` | Dual-tab Email/Password & Phone OTP sign-in/sign-up UI with hero graphic. |
| `app/lib/features/onboarding/presentation/onboarding_screen.dart` | 3-slide feature walkthrough using `transit_hero.jpg` and `bus_3d_card.jpg`. |
| `app/lib/features/shared/domain/transit_models.dart` | Freezed models for `BusItem`, `DriverItem`, `StopItem`, `RouteItem`, `ScheduleItem`, `TripItem`, `LiveBusLocation`, `AlertItem`, `SubscriptionItem`. |
| `app/lib/features/shared/data/transit_repository.dart` | REST CRUD client for buses, drivers, stops, routes (+ OSRM polyline trigger), and schedules. |

#### Features: Passenger
| File | Responsibility |
| :--- | :--- |
| `app/lib/features/passenger/data/passenger_repository.dart` | Calls `/eta`, `/stops/nearby`, `/subscriptions`, `/feedback`, `/trips/history` and manages `SharedPreferences` offline snapshots & recent searches. |
| `app/lib/features/passenger/presentation/passenger_providers.dart` | Streams RTDB `/live` with offline cache fallback, streams `alerts`, loads `subscriptions` & `tripHistory`, and evaluates `deriveBusLiveStatus(...)` (marking >60 s stale as `offline`). |
| `app/lib/features/passenger/presentation/passenger_shell_screen.dart` | Top branded AppBar (`LivePulsePill`) + 4-tab `NavigationBar` (`Live Map`, `Routes`, `Alerts`, `Settings`). |
| `app/lib/features/passenger/presentation/passenger_home_screen.dart` | `Live Fleet Radar` hero card, `Where is my bus?` search & bus grid, `Live position` map with `Follow bus`, full-screen `_FullScreenLiveMapPage`, and `BusDetailPanel`. |
| `app/lib/features/passenger/presentation/bus_detail_sheet.dart` | Telemetry grid, call driver (`tel:`), favorite toggle, `Subscribe to Stop Alert` dialog, and vertical `Route stops` timeline with `"Bus XXXX is here"` pill. |
| `app/lib/features/passenger/presentation/passenger_routes_screen.dart` | 3 tabs: `All Routes` (search + recent chips + expandable route map), `Nearby Stops` (GPS distance sorted + arriving bus ETAs), and `Favorites`. |
| `app/lib/features/passenger/presentation/passenger_alerts_screen.dart` | Active stop alert subscriptions, live transit alerts & announcements feed, and trip history list. |
| `app/lib/features/passenger/presentation/passenger_settings_screen.dart` | Profile editor, push toggle, `en/hi/pa` language switcher, Light/Dark/System theme picker, `km/mi` unit toggle, and feedback submission form. |

#### Features: Driver
| File | Responsibility |
| :--- | :--- |
| `app/lib/features/driver/data/gps_offline_queue.dart` | SQLite table `gps_buffer` storing unsent telemetry points locally while offline. |
| `app/lib/features/driver/data/driver_repository.dart` | Calls `/trips/start`, `/end`, `/arrive-stop`, `/issue`, `/sos`, and `/telemetry-batch`. |
| `app/lib/features/driver/data/driver_location_service.dart` | `flutter_background_service` foreground isolate + `DriverLocationController` (adaptive 3–5 s GPS cadence, RTDB `/live` & `/history` writes, SQLite offline buffering/flush, 50 m geofence stop detection). |
| `app/lib/features/driver/presentation/driver_providers.dart` | Provides `DriverRepository`, `GpsOfflineQueue`, `DriverLocationController`, `currentGeoPointFetcherProvider`, and active trip Firestore stream. |
| `app/lib/features/driver/presentation/driver_shell_screen.dart` | Driver AppBar (`Broadcasting`/`Standby` pill) + 3-tab bottom bar (`Today`, `Live Trip`, `Issues & SOS`). |
| `app/lib/features/driver/presentation/driver_today_screen.dart` | Shows assigned bus (`bus_3d_card.jpg`), route, today's schedules, big **START TRIP** button, and permission wizard link. |
| `app/lib/features/driver/presentation/driver_live_trip_screen.dart` | Live route map, next stop ETA, manual **Arrived** override, passenger count `+/-` & occupancy segmented control, offline buffer banner, and **End Trip**. |
| `app/lib/features/driver/presentation/driver_issues_sos_screen.dart` | Confirmed **SOS Emergency** GPS alert + Delay/Traffic/Breakdown/Accident reporting form. |
| `app/lib/features/driver/presentation/driver_permission_wizard.dart` | 4-step checklist for GPS, "Always" location, battery optimization exemption, and notification permission. |

#### Features: Admin
| File | Responsibility |
| :--- | :--- |
| `app/lib/features/admin/presentation/admin_providers.dart` | Real-time Firestore stream providers for buses, drivers, stops, routes, and schedules. |
| `app/lib/features/admin/presentation/admin_shell_screen.dart` | Responsive layout using `NavigationRail` on screens `>= 840 px` and `NavigationBar` on phones across 5 sections. |
| `app/lib/features/admin/presentation/admin_dashboard_screen.dart` | KPI counters, Live Fleet Map, Broadcast Announcement composer, and SOS/alert/feedback resolution lists. |
| `app/lib/features/admin/presentation/buses_drivers_screens.dart` | Buses CRUD (+ Firebase Storage photo upload) and Driver account provisioning UI. |
| `app/lib/features/admin/presentation/stops_routes_screens.dart` | Interactive tap-to-place Stops Map with geofence slider + drag-to-reorder Route Builder with **Build OSRM Polyline**. |
| `app/lib/features/admin/presentation/schedules_screen.dart` | Recurring schedule builder linking Route + Bus + Driver + Days of Week + Time window. |
| `app/lib/features/admin/presentation/admin_analytics_replay_screen.dart` | `fl_chart` 7-day Trips Per Day bar chart, Average Delay Per Route breakdown, and interactive Trip Replay slider (`GET /trips/{id}/replay`). |

#### Flutter Tests
| File | Responsibility |
| :--- | :--- |
| `app/test/widget_test.dart` | Role redirect guard tests (`resolveRoleRedirect`) + `LoginScreen` widget test. |
| `app/test/phase3_driver_trip_test.dart` | 50 m geofence unit tests + `DriverTodayView` `START TRIP` widget test. |
| `app/test/phase4_eta_and_passenger_test.dart` | Distance formatting, 60 s offline status derivation, `separateOverlappingBuses` collision test, `Bus3DMarkerWidget` test, and `PassengerHomeView` widget test. |
| `app/integration_test/trip_tracking_flow_test.dart` | End-to-end flow test: Driver starts trip -> Passenger sees bus move -> Arrival alert triggers. |

---

## 4. Interview Questions, Cross-Questions & Model Answers

### Architecture & Database Design

**Q1. Why did you use BOTH Cloud Firestore and Firebase Realtime Database instead of just one?**
- **Answer:** They solve opposite access patterns. **Firestore** stores structured master & transactional data (`buses`, `routes`, `stops`, `trips`, `subscriptions`) where rich queries, composite indexes, and security rules per collection shine—and Firestore charges per document read/write. **Realtime Database** charges by bandwidth/storage rather than per operation, making it ideal for high-frequency GPS writes every 3–5 seconds per bus (`/live/{busId}`) and low-latency streaming to hundreds of passengers simultaneously.
- **Cross-question:** *Could you have stored `/live` in Firestore with 3-second updates?*
  - **Answer:** Technically yes, but 10 buses writing every 3 s for 10 hours/day = 120,000 writes/day, and 500 watching passengers would generate 60 million document reads/day—blowing past Firestore free/budget quotas. RTDB handles small JSON state broadcasts at sub-second latency for minimal bandwidth cost.

**Q2. Why have a FastAPI backend at all if Flutter can talk directly to Firebase?**
- **Answer:** Four critical operations cannot safely live in the client app:
  1. **Privileged Admin actions** (`POST /admin/drivers`, setting Firebase Custom Claims like `role` and `assignedBusId`).
  2. **Background automation** (60 s offline bus detection, daily trip generation, proximity FCM push dispatching, 30-day history TTL cleanup).
  3. **External API orchestration & caching** (calling OSRM for road polylines and hiding routing/fallback logic).
  4. **Consistent server-side analytics, replay aggregation, and rate limiting** (`slowapi`).

**Q3. How is the system "multi-tenant-ready"?**
- **Answer:** Every master/transactional Firestore document carries a `tenantId` field (defaulting to `"default"`), and `AuthenticatedUser.tenant_id` is extracted from Firebase Custom Claims. Every FastAPI list/query endpoint scopes results to `user.tenant_id`, so onboarding a second school or transit agency only requires issuing claims with a distinct `tenantId`—no schema rewrite.

---

### Security & Authentication

**Q4. How do you prevent a malicious passenger from modifying their Firestore `users/{uid}` document to set `role: "admin"` and gaining Admin access?**
- **Answer:** Two layers of defense:
  1. **Custom Claims (`request.auth.token.role`)**: Both `firestore.rules` and FastAPI `security.py` read the user's role exclusively from the signed JWT Custom Claims, which only `firebase-admin` on the backend can mint.
  2. **Field-level update lock in `firestore.rules`**: Users creating their own doc must have `role == 'passenger'`, and updates explicitly forbid changing `role` (`request.resource.data.role == resource.data.role`). Plus `UserUpdateRequest` in Pydantic omits `role` completely.
- **Cross-question:** *When the backend calls `set_custom_user_claims`, does the Flutter app see the new role immediately?*
  - **Answer:** No—Firebase ID tokens are cached JWTs valid up to 1 hour. That's why `firebase_auth_repository.dart` calls `await user.getIdToken(true)` (force refresh) right after `/users/bootstrap` stamps claims.

**Q5. How do you ensure Driver A cannot spoof GPS coordinates for Driver B's bus?**
- **Answer:** In `database.rules.json`, writes to `/live/$busId` require `auth.token.role == 'driver' && auth.token.assignedBusId == $busId` (or `admin`). And on REST trip endpoints (`trips.py`), `_assert_trip_owner_or_admin` verifies `trip.driverId == user.uid`. When an admin reassigns a driver to another bus in `admin_master.py`, `_sync_driver_bus_claims` updates the driver's `assignedBusId` custom claim.

---

### Real-Time GPS, Geofencing & Offline Resilience

**Q6. Explain how the Driver app handles poor/zero cellular connectivity without losing trip history.**
- **Answer:** Inside `driver_location_service.dart`, if writing to RTDB throws or fails due to offline connectivity, the point is persisted locally into an SQLite table (`gps_buffer` in `gps_offline_queue.dart`). We listen to `Connectivity().onConnectivityChanged` and also attempt a flush on every online tick: `flushBufferedPoints` sends points chronologically to `POST /trips/{id}/telemetry-batch`, which appends them to `/history/{tripId}` and updates `/live/{busId}` with the newest point, then deletes the flushed SQLite rows by ID.
- **Cross-question:** *What prevents duplicate flushes if connectivity flickers?*
  - **Answer:** `_isFlushing` acts as an in-flight mutex inside `DriverLocationController`, and rows are deleted by their SQLite primary key `id` immediately upon a `202 Accepted` response.

**Q7. How does stop-arrival detection work, and what if GPS drifts near a stop?**
- **Answer:** Both the Driver app (client-side) and the APScheduler worker (`monitor_live_buses_job` server-side) evaluate `haversineMeters` against each stop's coordinates and `radiusMeters` (default `50 m`). Once a stop ID is recorded in `trip.stopArrivals`, `arrived_stop_ids` skips it on subsequent ticks so brief GPS jitter near a stop never double-triggers arrivals or notifications. There is also a manual **"Arrived"** override button on the Driver Live Trip screen in case of urban canyon GPS drift.

**Q8. How does the app detect an offline bus vs a parked bus?**
- **Answer:** A parked bus has `status: "not_started"` (when `endTrip` completes, RTDB `/live/{busId}.status` is updated to `"not_started"`). A bus that is actively `"running"` or `"delayed"` updates `ts` every 3–5 s. Both the backend worker (`evaluate_offline_buses`) and passenger client (`deriveBusLiveStatus`) flag a running/delayed bus as `"offline"` if `now_ms - ts > 60,000 ms`, creating an admin alert and turning the marker/status chip red.

---

### Routing, ETA, Maps & UI Engineering

**Q9. How does your ETA calculation work, and why didn't you just divide straight-line distance by a constant speed?**
- **Answer:** Straight-line (Haversine) distance ignores curves, rivers, and road topology, causing severe underestimates. In `eta.py`, we first project both the bus's live GPS point and the target stop onto the route's OSRM road polyline (`remaining_polyline_meters`) and sum segment distances along the road. Second, raw GPS speed fluctuates wildly at traffic lights (`0 m/s`) or spikes, so we apply exponential smoothing (`0.65 * live_speed + 0.35 * historical_avg_kmh`) when moving (`>= 1.5 m/s`), and fall back cleanly to `historical_avg_kmh` (`28 km/h`) when stopped, returning a `confidence` level (`high`, `medium`, `low`).
- **Cross-question:** *What happens if the public OSRM API goes down or rate-limits you during route creation?*
  - **Answer:** `routing.py` catches any HTTP/timeout failure and transparently falls back to encoding the ordered stop coordinates with Haversine distance and average speed, returning `source: "fallback"` so route creation never blocks.

**Q10. How did you make the map layer swappable from OpenStreetMap to Google Maps with one flag?**
- **Answer:** Feature screens never import `flutter_map` or `google_maps_flutter` directly for rendering maps—they use `TransitMapFactory.build` with generic domain types (`GeoPoint`, `MapBusMarker`, `MapStopMarker`, `MapRoutePolyline`) from `transit_map_view.dart`. Switching `--dart-define=MAP_PROVIDER=google` routes through `TransitMapFactory` cleanly without modifying Passenger, Driver, or Admin screens.

**Q11. Explain how you solved overlapping buses at the same terminal/stop and smooth marker animation.**
- **Answer:**
  1. **Visual separation (`marker_layout.dart`):** `separateOverlappingBuses` clusters buses within `45 m` of one another, sorts each cluster deterministically by `busId` (preventing jitter), and spreads them evenly around a ring whose degree radius scales inversely with map zoom (`0.00032 * 2^(14.5 - zoom)`), drawing subtle tether lines back to the shared anchor coordinate.
  2. **Smooth animation (`flutter_map_adapter.dart`):** An `AnimationController` (900 ms, `Curves.easeOutCubic`) interpolates latitude, longitude, and shortest-arc heading (`_lerpAngle` via `(b - a + 540) % 360 - 180`) between consecutive GPS updates, rendering a custom 3D vector bus (`Bus3DMarkerWidget`).

---

### Notifications, Scaling & Production Readiness

**Q12. How do you ensure a passenger doesn't get spammed with `"Bus 12 is 5 minutes away"` every 10 seconds while the bus approaches their stop?**
- **Answer:** Each subscription document in Firestore (`subscriptions/{id}`) stores `lastNotifiedTripId`. Inside `monitor_live_buses_job` (`scheduler.py`), once `est.seconds <= minutesBefore * 60` triggers an FCM push, we immediately update `lastNotifiedTripId = trip_id`. Subsequent 10-second worker cycles skip that subscription for the rest of that trip, while resetting automatically on the next trip ID.

**Q13. What would you change to scale this backend from 1 city / 50 buses to 10,000 buses across multiple horizontal API replicas?**
- **Answer:**
  1. **Move APScheduler out of the web process** into a dedicated worker service (or Cloud Tasks / Celery + Redis) so scaling FastAPI replicas horizontally doesn't run duplicate background jobs.
  2. **Use RTDB event listeners / Redis pub-sub** instead of polling `/live` every 10 s or polling inside `/ws/live` every 2 s, cutting redundant RTDB reads.
  3. **Cache `stops` and `routes` in Redis / in-memory TTL cache** instead of streaming entire Firestore collections inside the 10 s worker tick.
  4. **Geohash spatial queries** on `/stops/nearby` so only nearby geohash cells are fetched rather than scanning all tenant stops.

**Q14. Why did you enable `buildFeatures { resValues = true }` in Android `build.gradle.kts` and guard `Firebase.initializeApp`?**
- **Answer:**
  1. **AGP 9.1.0** disables `resValues` by default, so defining `resValue("string", "app_name", ...)` inside `dev`/`prod` product flavors requires `buildFeatures { resValues = true }`.
  2. On Android, the `com.google.gms.google-services` plugin auto-initializes `[DEFAULT]` natively from `google-services.json` before `main()` runs; calling `Firebase.initializeApp(options: ...)` unconditionally throws `[core/duplicate-app]` when `DefaultFirebaseOptions` differs (e.g., `databaseURL`). Wrapping initialization in `DefaultFirebaseOptions.ensureInitialized()` (checking `Firebase.apps.isEmpty` and catching `duplicate-app`) plus adding `firebase_url` to `google-services.json` makes startup idempotent across Android, iOS, Web, background isolates, and hot restarts.
