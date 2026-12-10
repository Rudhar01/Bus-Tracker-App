from __future__ import annotations

from unittest.mock import MagicMock, patch

from fastapi.testclient import TestClient

from app.main import app
from app.services.geofence import (
    StopGeofence,
    evaluate_stop_arrival,
    find_next_unvisited_stop,
)


def test_geofence_arrival_detection() -> None:
    stops = [
        StopGeofence(stop_id="s1", name="Stop 1", lat=30.7333, lng=76.7794, radius_meters=50.0),
        StopGeofence(stop_id="s2", name="Stop 2", lat=30.7450, lng=76.7910, radius_meters=50.0),
    ]

    # Within 20 meters of s1 -> arrives at s1
    hit = evaluate_stop_arrival(30.7334, 76.7794, stops, arrived_stop_ids=set())
    assert hit is not None
    assert hit.stop_id == "s1"

    # Once s1 is visited, same coordinate does not re-trigger s1
    hit2 = evaluate_stop_arrival(30.7334, 76.7794, stops, arrived_stop_ids={"s1"})
    assert hit2 is None

    next_stop = find_next_unvisited_stop(stops, arrived_stop_ids={"s1"})
    assert next_stop is not None
    assert next_stop.stop_id == "s2"


def test_driver_start_and_arrive_stop() -> None:
    fake_auth = MagicMock()
    fake_auth.verify_id_token.return_value = {
        "uid": "driver-1",
        "role": "driver",
        "assignedBusId": "bus-1207",
        "tenantId": "default",
    }

    bus_snap = MagicMock()
    bus_snap.exists = True
    bus_snap.to_dict.return_value = {"assignedDriverId": "driver-1", "busCode": "1207"}

    route_snap = MagicMock()
    route_snap.exists = True
    route_snap.to_dict.return_value = {"stopIds": ["s1", "s2"]}

    stop_snap = MagicMock()
    stop_snap.exists = True
    stop_snap.to_dict.return_value = {"name": "Central Station", "lat": 30.7333, "lng": 76.7794}

    trip_ref = MagicMock()
    trip_ref.id = "trip-101"

    def collection_router(name: str) -> MagicMock:
        coll = MagicMock()
        if name == "buses":
            coll.document.return_value.get.return_value = bus_snap
        elif name == "routes":
            coll.document.return_value.get.return_value = route_snap
        elif name == "stops":
            coll.document.return_value.get.return_value = stop_snap
        elif name == "trips":
            coll.document.return_value = trip_ref
        return coll

    fake_db = MagicMock()
    fake_db.collection.side_effect = collection_router
    fake_rtdb = MagicMock()

    with (
        patch("app.core.security.is_firebase_ready", return_value=True),
        patch("app.core.security.get_auth_client", return_value=fake_auth),
        patch("app.api.v1.trips.get_firestore_client", return_value=fake_db),
        patch("app.api.v1.trips.get_rtdb_ref", return_value=fake_rtdb),
    ):
        client = TestClient(app)
        res = client.post(
            "/api/v1/trips/start",
            json={"bus_id": "bus-1207", "route_id": "route-12"},
            headers={"Authorization": "Bearer driver-token"},
        )

    assert res.status_code == 201
    body = res.json()
    assert body["id"] == "trip-101"
    assert body["status"] == "running"
    fake_rtdb.set.assert_called_once()


def test_passenger_cannot_start_trip() -> None:
    fake_auth = MagicMock()
    fake_auth.verify_id_token.return_value = {"uid": "p1", "role": "passenger"}

    with (
        patch("app.core.security.is_firebase_ready", return_value=True),
        patch("app.core.security.get_auth_client", return_value=fake_auth),
    ):
        client = TestClient(app)
        res = client.post(
            "/api/v1/trips/start",
            json={"bus_id": "bus-1207", "route_id": "route-12"},
            headers={"Authorization": "Bearer p-token"},
        )

    assert res.status_code == 403
