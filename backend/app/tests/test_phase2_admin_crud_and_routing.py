from __future__ import annotations

from unittest.mock import AsyncMock, MagicMock, patch

from fastapi.testclient import TestClient

from app.main import app
from app.services.routing import build_route_polyline, encode_geohash, haversine_meters


def test_geohash_and_haversine() -> None:
    gh = encode_geohash(30.7333, 76.7794, precision=8)
    assert len(gh) == 8
    dist = haversine_meters(30.7333, 76.7794, 30.7433, 76.7794)
    assert 1050.0 < dist < 1150.0


async def test_build_route_polyline_fallback_when_osrm_unreachable() -> None:
    coords = [(30.7333, 76.7794), (30.7433, 76.7894)]
    with patch("app.services.routing.httpx.AsyncClient") as mock_client:
        mock_instance = AsyncMock()
        mock_instance.get.side_effect = RuntimeError("OSRM offline")
        mock_client.return_value.__aenter__.return_value = mock_instance

        encoded, dist_m, dur_s, source, decoded = await build_route_polyline(coords)

    assert source == "fallback"
    assert encoded
    assert dist_m > 1000.0
    assert dur_s > 0.0
    assert len(decoded) == 2


def test_create_bus_requires_admin_role() -> None:
    fake_auth = MagicMock()
    fake_auth.verify_id_token.return_value = {
        "uid": "passenger-1",
        "role": "passenger",
    }

    with (
        patch("app.core.security.is_firebase_ready", return_value=True),
        patch("app.core.security.get_auth_client", return_value=fake_auth),
    ):
        client = TestClient(app)
        res = client.post(
            "/api/v1/buses",
            json={"plate_number": "PB-01-AB-1207", "bus_code": "1207", "capacity": 48},
            headers={"Authorization": "Bearer passenger-token"},
        )

    assert res.status_code == 403
    assert res.json()["error"]["code"] == "http_403"


def test_admin_can_create_stop_and_build_polyline() -> None:
    fake_auth = MagicMock()
    fake_auth.verify_id_token.return_value = {
        "uid": "admin-1",
        "role": "admin",
        "tenantId": "default",
    }

    route_snap = MagicMock()
    route_snap.exists = True
    route_snap.to_dict.return_value = {"stopIds": ["s1", "s2"]}

    s1_snap = MagicMock()
    s1_snap.exists = True
    s1_snap.to_dict.return_value = {"lat": 30.7333, "lng": 76.7794}

    s2_snap = MagicMock()
    s2_snap.exists = True
    s2_snap.to_dict.return_value = {"lat": 30.7450, "lng": 76.7910}

    route_ref = MagicMock()
    route_ref.get.return_value = route_snap

    def doc_lookup(col: str) -> MagicMock:
        coll = MagicMock()
        if col == "routes":
            coll.document.return_value = route_ref
        elif col == "stops":
            def stop_doc(sid: str) -> MagicMock:
                m = MagicMock()
                m.get.return_value = s1_snap if sid == "s1" else s2_snap
                return m

            coll.document.side_effect = stop_doc
        return coll

    fake_db = MagicMock()
    fake_db.collection.side_effect = doc_lookup

    with (
        patch("app.core.security.is_firebase_ready", return_value=True),
        patch("app.core.security.get_auth_client", return_value=fake_auth),
        patch("app.api.v1.admin_master.get_firestore_client", return_value=fake_db),
        patch(
            "app.api.v1.admin_master.build_route_polyline",
            new=AsyncMock(
                return_value=(
                    "encodedPoly",
                    2450.0,
                    310.0,
                    "osrm",
                    [(30.7333, 76.7794), (30.7450, 76.7910)],
                )
            ),
        ),
    ):
        client = TestClient(app)
        res = client.post(
            "/api/v1/routes/route-12/build-polyline",
            headers={"Authorization": "Bearer admin-token"},
        )

    assert res.status_code == 200
    body = res.json()
    assert body["polyline"] == "encodedPoly"
    assert body["source"] == "osrm"
    assert body["distance_meters"] == 2450.0
    route_ref.update.assert_called_once_with(
        {"polyline": "encodedPoly", "distanceMeters": 2450.0}
    )
