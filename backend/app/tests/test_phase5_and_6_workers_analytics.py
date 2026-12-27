from __future__ import annotations

from datetime import UTC, datetime, timedelta
from unittest.mock import MagicMock, patch

from fastapi.testclient import TestClient

from app.main import app
from app.services.demo_simulator import (
    _park_simulated_buses_sync,
    _SimBusState,
    _step_once_sync,
)
from app.services.geofence import StopGeofence
from app.workers.scheduler import evaluate_offline_buses, monitor_live_buses_job


def test_evaluate_offline_buses_detects_stale_over_60s() -> None:
    now_ms = 1_700_000_100_000
    live = {
        "bus-1207": {"status": "running", "ts": now_ms - 15_000},
        "bus-1208": {"status": "running", "ts": now_ms - 75_000},
        "bus-2704": {"status": "not_started", "ts": now_ms - 120_000},
    }
    stale = evaluate_offline_buses(live, now_ms=now_ms, timeout_seconds=60)
    assert stale == ["bus-1208"]


async def test_monitor_live_buses_fires_proximity_fcm_alert() -> None:
    now_ms = int(datetime.now(UTC).timestamp() * 1000)

    def _doc(doc_id: str, data: dict[str, object]) -> MagicMock:
        m = MagicMock()
        m.id = doc_id
        m.to_dict.return_value = data
        return m

    stop_doc = _doc("stop-1", {"name": "City Hall", "lat": 30.7360, "lng": 76.7820})
    route_doc = _doc("route-12", {"stopIds": ["stop-1"], "polyline": ""})
    bus_doc = _doc("bus-1207", {"busCode": "1207"})
    trip_doc = _doc(
        "trip-1",
        {"busId": "bus-1207", "routeId": "route-12", "status": "running", "stopArrivals": []},
    )
    sub_doc = _doc(
        "sub-1",
        {
            "userId": "u1",
            "routeId": "route-12",
            "stopId": "stop-1",
            "minutesBefore": 5,
            "active": True,
            "lastNotifiedTripId": None,
        },
    )

    user_snap = MagicMock()
    user_snap.exists = True
    user_snap.to_dict.return_value = {"fcmTokens": ["fcm-tok-1"]}

    sub_doc_ref = MagicMock()

    def col_router(name: str) -> MagicMock:
        coll = MagicMock()
        if name == "stops":
            coll.stream.return_value = [stop_doc]
        elif name == "routes":
            coll.stream.return_value = [route_doc]
        elif name == "buses":
            coll.stream.return_value = [bus_doc]
        elif name == "trips":
            coll.where.return_value.stream.return_value = [trip_doc]
        elif name == "subscriptions":
            coll.where.return_value.stream.return_value = [sub_doc]
            coll.document.return_value = sub_doc_ref
        elif name == "users":
            coll.document.return_value.get.return_value = user_snap
        return coll

    fake_db = MagicMock()
    fake_db.collection.side_effect = col_router

    fake_rtdb = MagicMock()
    fake_rtdb.get.return_value = {
        "bus-1207": {
            "lat": 30.7333,
            "lng": 76.7794,
            "speed": 9.0,
            "tripId": "trip-1",
            "routeId": "route-12",
            "status": "running",
            "ts": now_ms,
        }
    }

    with (
        patch("app.workers.scheduler.is_firebase_ready", return_value=True),
        patch("app.workers.scheduler.get_firestore_client", return_value=fake_db),
        patch("app.workers.scheduler.get_rtdb_ref", return_value=fake_rtdb),
        patch("app.workers.scheduler.send_fcm_to_tokens", return_value=1) as mock_fcm,
    ):
        await monitor_live_buses_job()

    mock_fcm.assert_called_once()
    assert "Bus 1207" in mock_fcm.call_args.kwargs["title"]
    sub_doc_ref.update.assert_called_once_with({"lastNotifiedTripId": "trip-1"})


def test_admin_analytics_summary_and_replay() -> None:
    fake_auth = MagicMock()
    fake_auth.verify_id_token.return_value = {
        "uid": "admin-1",
        "role": "admin",
        "tenantId": "default",
    }

    now = datetime.now(UTC)
    today = now.isoformat()
    yesterday = (now - timedelta(days=1)).isoformat()

    t1 = MagicMock()
    t1.to_dict.return_value = {
        "routeId": "route-12",
        "status": "completed",
        "startedAt": today,
        "delayMinutes": 2,
        "tenantId": "default",
    }
    t2 = MagicMock()
    t2.to_dict.return_value = {
        "routeId": "route-12",
        "status": "completed",
        "startedAt": yesterday,
        "delayMinutes": 10,
        "tenantId": "default",
    }

    r1 = MagicMock()
    r1.id = "route-12"
    r1.to_dict.return_value = {"name": "Riverside Express"}

    def col_router(name: str) -> MagicMock:
        coll = MagicMock()
        if name == "trips":
            coll.stream.return_value = [t1, t2]
        elif name == "routes":
            coll.stream.return_value = [r1]
        return coll

    fake_db = MagicMock()
    fake_db.collection.side_effect = col_router

    fake_rtdb = MagicMock()
    fake_rtdb.get.return_value = {
        "bus-1207": {"status": "running"},
        "bus-2704": {"status": "delayed"},
        "bus-0822": {"status": "offline"},
    }

    with (
        patch("app.core.security.is_firebase_ready", return_value=True),
        patch("app.core.security.get_auth_client", return_value=fake_auth),
        patch("app.api.v1.admin_analytics.get_firestore_client", return_value=fake_db),
        patch("app.api.v1.admin_analytics.get_rtdb_ref", return_value=fake_rtdb),
    ):
        client = TestClient(app)
        res = client.get(
            "/api/v1/analytics/summary",
            headers={"Authorization": "Bearer admin-token"},
        )

    assert res.status_code == 200
    body = res.json()
    assert body["active_buses"] == 2
    assert body["delayed_buses"] == 1
    assert body["offline_buses"] == 1
    assert body["trips_today"] == 1
    assert body["on_time_percent"] == 50.0
    assert body["avg_delay_per_route"][0]["avg_delay_minutes"] == 6.0


def test_demo_simulator_steps_and_yields_to_real_driver() -> None:
    now_ms = int(datetime.now(UTC).timestamp() * 1000)
    states = [
        _SimBusState(
            bus_id="bus-sim",
            bus_code="1207",
            route_id="route-12",
            trip_id="sim-trip-bus-sim",
            path=[(30.7300, 76.7700), (30.7350, 76.7750)],
            cursor=0,
            stops=[StopGeofence("stop-1", "Main Stop", 30.7350, 76.7750, 50.0)],
            status="running",
            occupancy="low",
        ),
        _SimBusState(
            bus_id="bus-real",
            bus_code="1208",
            route_id="route-12",
            trip_id="sim-trip-bus-real",
            path=[(30.7300, 76.7700), (30.7350, 76.7750)],
            cursor=0,
            stops=[],
            status="running",
            occupancy="low",
        ),
    ]

    live_root = MagicMock()
    live_root.get.return_value = {
        "bus-real": {"status": "running", "simulated": False, "ts": now_ms - 5_000},
    }
    bus_sim_ref = MagicMock()
    bus_real_ref = MagicMock()

    def rtdb_router(path: str) -> MagicMock:
        if path == "/live":
            return live_root
        if path == "/live/bus-sim":
            return bus_sim_ref
        if path == "/live/bus-real":
            return bus_real_ref
        return MagicMock()

    with patch("app.services.demo_simulator.get_rtdb_ref", side_effect=rtdb_router):
        count = _step_once_sync(states)

    assert count == 1
    bus_sim_ref.set.assert_called_once()
    written = bus_sim_ref.set.call_args.args[0]
    assert written["simulated"] is True
    assert written["lat"] == 30.7350
    bus_real_ref.set.assert_not_called()


def test_demo_simulator_parks_only_simulated_buses() -> None:
    states = [
        _SimBusState(
            "bus-sim", "1207", "r1", "t1", [(0.0, 0.0), (1.0, 1.0)], 0, [], "running", "low"
        ),
        _SimBusState(
            "bus-real", "1208", "r1", "t2", [(0.0, 0.0), (1.0, 1.0)], 0, [], "running", "low"
        ),
    ]
    live_root = MagicMock()
    live_root.get.return_value = {
        "bus-sim": {"status": "running", "simulated": True},
        "bus-real": {"status": "running", "simulated": False},
    }
    bus_sim_ref = MagicMock()
    bus_real_ref = MagicMock()

    def rtdb_router(path: str) -> MagicMock:
        if path == "/live":
            return live_root
        if path == "/live/bus-sim":
            return bus_sim_ref
        if path == "/live/bus-real":
            return bus_real_ref
        return MagicMock()

    with (
        patch("app.services.demo_simulator.is_firebase_ready", return_value=True),
        patch("app.services.demo_simulator.get_rtdb_ref", side_effect=rtdb_router),
    ):
        _park_simulated_buses_sync(states)

    bus_sim_ref.update.assert_called_once()
    assert bus_sim_ref.update.call_args.args[0]["status"] == "not_started"
    bus_real_ref.update.assert_not_called()


def test_health_does_not_wake_simulator_while_wake_does() -> None:
    with patch("app.main.mark_demo_simulator_activity") as mock_mark:
        client = TestClient(app)
        res_health = client.get("/api/v1/health")
        assert res_health.status_code == 200
        mock_mark.assert_not_called()

        res_status = client.get("/api/v1/simulator/status")
        assert res_status.status_code == 200
        mock_mark.assert_not_called()

        res_wake = client.post("/api/v1/simulator/wake")
        assert res_wake.status_code == 200
        assert mock_mark.call_count >= 1
