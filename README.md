# BusTrack — Real-Time Bus Tracking System

Production-quality, multi-tenant-ready real-time bus tracking platform built with **Flutter**, **FastAPI**, and **Firebase** (Auth, Firestore, Realtime Database, FCM, Storage).

---

## Architecture

```mermaid
flowchart TB
    subgraph App["Flutter App (Android / iOS / Web)"]
        P["Passenger\nLive Map, ETA, Stop Timeline, Alerts"]
        D["Driver\nBackground GPS, Geofence, Offline Queue, SOS"]
        A["Admin\nFleet Map, CRUD, OSRM Route Builder, Replay, Charts"]
        MAP["Abstract TransitMapView\n(flutter_map OSM default | Google Maps flag)"]
    end

    subgraph Backend["FastAPI Backend (Python 3.12 + Uvicorn)"]
        REST["REST /api/v1 (Token Verified + RBAC)"]
        WS["WebSocket /ws/live"]
        ETA["OSRM Polyline & Speed-Smoothed ETA"]
        WK["APScheduler Workers\nGeofence, FCM Push, 60s Offline, Daily Trips, TTL"]
    end

    subgraph Firebase["Firebase (bustrack-live-2026)"]
        AUTH["Auth (Phone OTP + Email + Claims)"]
        FS["Cloud Firestore"]
        RTDB["Realtime Database (/live & /history)"]
        FCM["Cloud Messaging"]
        GCS["Cloud Storage"]
    end

    App -- "Firebase ID Token + REST/WS" --> Backend
    App -- "Auth + Live RTDB/Firestore" --> Firebase
    Backend -- "firebase-admin SDK" --> Firebase
```

---

## Repository Layout

- `/app` — Flutter multi-role mobile & web application (Riverpod, GoRouter, Freezed, `flutter_map` OSM with `MAP_PROVIDER=osm|google` flag, `en`/`hi`/`pa` l10n).
- `/backend` — Python 3.12 FastAPI REST + WebSocket API, OSRM routing/ETA, APScheduler workers, `scripts/seed.py`, `scripts/simulator.py`, Dockerfile & Compose.
- `/firebase` — `firebase.json`, `firestore.rules`, `firestore.indexes.json`, `database.rules.json`, `storage.rules`.
- `/docs` — `PROGRESS.md`, `api.md`, `demo-guide.md`.

---

## Quick Setup & Run

### 1. Firebase Console Prerequisites
Project `bustrack-live-2026` is pre-configured in `app/` and `firebase/`:
1. Open [Firebase Console](https://console.firebase.google.com/) → `bustrack-live-2026`.
2. **Authentication → Sign-in method**: enable **Email/Password** and **Phone** (add test phone numbers + 6-digit OTPs for free Spark testing).
3. **Realtime Database**: create the default RTDB instance (`https://bustrack-live-2026-default-rtdb.asia-southeast1.firebasedatabase.app`), then deploy RTDB rules:
   `firebase deploy --only database` (from `/firebase`).
4. **Project Settings → Service accounts → Generate new private key**: save the JSON as `backend/service-account.json`.

### 2. Backend (FastAPI)

```bash
cd backend
cp .env.example .env
uv venv
uv pip install -e ".[dev]"
.venv\Scripts\python.exe scripts\seed.py
.venv\Scripts\uvicorn.exe app.main:app --reload --port 8000
```

Interactive OpenAPI docs: `http://localhost:8000/docs`

Or run via Docker:
```bash
cd backend
docker compose up --build
```

### 3. Live Bus GPS Simulator

```bash
cd backend
.venv\Scripts\python.exe scripts\simulator.py --interval 2.5
```

### 4. Flutter App (Dev / Prod Flavors & Map Flag)

```bash
cd app
flutter pub get
flutter gen-l10n
# Run on Chrome (Web)
flutter run -d chrome --dart-define=FLAVOR=dev --dart-define=MAP_PROVIDER=osm
# Run on Android (dev flavor)
flutter run --flavor dev --dart-define=FLAVOR=dev --dart-define=MAP_PROVIDER=osm
```

### 5. Release Builds

```bash
cd app
flutter build apk --release --flavor prod --dart-define=FLAVOR=prod
flutter build appbundle --release --flavor prod --dart-define=FLAVOR=prod
flutter build web --release --dart-define=FLAVOR=prod
```

---

## Verification Commands

```bash
# Backend
cd backend
.venv\Scripts\ruff.exe check app scripts
.venv\Scripts\mypy.exe app
.venv\Scripts\pytest.exe -v

# Flutter
cd app
dart format --output=none --set-exit-if-changed lib test integration_test
flutter analyze
flutter test
```
