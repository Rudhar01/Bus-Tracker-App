# BusTrack API Summary

All REST endpoints are prefixed with `/api/v1` and require `Authorization: Bearer <Firebase ID Token>` (except `/api/v1/health`). Live OpenAPI Swagger UI is available at `/docs`.

## Endpoints

- **Health & Users**:
  - `GET /api/v1/health`
  - `POST /api/v1/users/bootstrap`
  - `GET /api/v1/users/me`, `PUT /api/v1/users/me`
  - `POST /api/v1/users/fcm-token`
- **Admin Master CRUD & Routing**:
  - `GET/POST /api/v1/buses`, `GET/PUT/DELETE /api/v1/buses/{id}`
  - `GET /api/v1/drivers`, `POST /api/v1/admin/drivers`, `PUT/DELETE /api/v1/drivers/{id}`
  - `GET/POST /api/v1/stops`, `PUT/DELETE /api/v1/stops/{id}`
  - `GET/POST /api/v1/routes`, `GET/PUT/DELETE /api/v1/routes/{id}`, `POST /api/v1/routes/{id}/build-polyline`
  - `GET/POST /api/v1/schedules`, `PUT/DELETE /api/v1/schedules/{id}`
- **Trips (Driver / Admin)**:
  - `GET /api/v1/trips/active`, `GET /api/v1/trips/history`
  - `POST /api/v1/trips/start`, `POST /api/v1/trips/{id}/end`
  - `POST /api/v1/trips/{id}/arrive-stop`, `POST /api/v1/trips/{id}/issue`, `POST /api/v1/trips/{id}/sos`
  - `POST /api/v1/trips/{id}/telemetry-batch` (offline GPS flush)
- **Passenger**:
  - `GET /api/v1/eta?busId=&stopId=`
  - `GET /api/v1/stops/nearby?lat=&lng=&radius=`
  - `GET /api/v1/routes/search?q=`
  - `GET/POST /api/v1/subscriptions`, `DELETE /api/v1/subscriptions/{id}`
  - `GET/POST /api/v1/feedback`
- **Admin Analytics, Replay & Alerts**:
  - `GET /api/v1/analytics/summary`
  - `GET /api/v1/trips/{id}/replay`
  - `POST /api/v1/announcements`
  - `GET /api/v1/alerts`, `POST /api/v1/alerts/{id}/resolve`, `POST /api/v1/feedback/{id}/resolve`
- **WebSocket**:
  - `WS /api/v1/ws/live?routeId=&token=` (streams RTDB `/live` snapshots + `ping`/`pong` heartbeat)
