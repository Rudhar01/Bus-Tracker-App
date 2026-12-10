from __future__ import annotations

from unittest.mock import MagicMock, patch

from fastapi.testclient import TestClient

from app.main import app
from app.services.eta import compute_eta


def test_eta_uses_polyline_and_speed_smoothing() -> None:
    poly_coords = [
        (30.7333, 76.7794),
        (30.7385, 76.7858),
        (30.7438, 76.7912),
    ]
    est = compute_eta(
        bus_lat=30.7333,
        bus_lng=76.7794,
        live_speed_mps=10.0,  # 36 km/h
        stop_lat=30.7438,
        stop_lng=76.7912,
        polyline_coords=poly_coords,
        historical_avg_kmh=28.0,
    )
    assert est.distance_meters > 1400.0
    assert 120 < est.seconds < 260
    assert est.confidence == "high"


def test_eta_stationary_bus_falls_back_to_historical_speed() -> None:
    est = compute_eta(
        bus_lat=30.7333,
        bus_lng=76.7794,
        live_speed_mps=0.0,
        stop_lat=30.7433,
        stop_lng=76.7794,
        polyline_coords=None,
        historical_avg_kmh=28.0,
    )
    assert est.speed_kmh == 28.0
    assert est.confidence == "low"
    assert est.seconds > 100


def test_eta_endpoint_returns_minutes_and_confidence() -> None:
    fake_auth = MagicMock()
    fake_auth.verify_id_token.return_value = {"uid": "p1", "role": "passenger"}

    stop_snap = MagicMock()
    stop_snap.exists = True
    stop_snap.to_dict.return_value = {"lat": 30.7438, "lng": 76.7912}

    route_snap = MagicMock()
    route_snap.exists = True
    route_snap.to_dict.return_value = {"polyline": ""}

    def col_router(name: str) -> MagicMock:
        coll = MagicMock()
        if name == "stops":
            coll.document.return_value.get.return_value = stop_snap
        elif name == "routes":
            coll.document.return_value.get.return_value = route_snap
        return coll

    fake_db = MagicMock()
    fake_db.collection.side_effect = col_router

    fake_rtdb = MagicMock()
    fake_rtdb.get.return_value = {
        "lat": 30.7333,
        "lng": 76.7794,
        "speed": 9.5,
        "routeId": "route-12",
    }

    with (
        patch("app.core.security.is_firebase_ready", return_value=True),
        patch("app.core.security.get_auth_client", return_value=fake_auth),
        patch("app.api.v1.passenger.get_firestore_client", return_value=fake_db),
        patch("app.api.v1.passenger.get_rtdb_ref", return_value=fake_rtdb),
    ):
        client = TestClient(app)
        res = client.get(
            "/api/v1/eta?busId=bus-1207&stopId=stop-cityhall",
            headers={"Authorization": "Bearer p-token"},
        )

    assert res.status_code == 200
    body = res.json()
    assert body["bus_id"] == "bus-1207"
    assert body["seconds"] > 0
    assert body["minutes"] >= 1
    assert body["confidence"] in ("high", "medium", "low")
