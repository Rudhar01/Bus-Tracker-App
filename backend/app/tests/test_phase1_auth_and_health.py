from __future__ import annotations

from typing import Any
from unittest.mock import MagicMock, patch

from fastapi.testclient import TestClient

from app.core.security import UserRole, verify_firebase_token
from app.main import app


def test_health_endpoint() -> None:
    client = TestClient(app)
    res = client.get("/api/v1/health")
    assert res.status_code == 200
    body = res.json()
    assert body["status"] == "ok"
    assert body["version"] == "0.1.0"
    assert "firebase_ready" in body


def test_protected_endpoint_requires_bearer_token() -> None:
    client = TestClient(app)
    res = client.get("/api/v1/users/me")
    assert res.status_code == 401
    assert res.json()["error"]["code"] == "http_401"


def test_verify_firebase_token_maps_custom_claims() -> None:
    fake_auth = MagicMock()
    fake_auth.verify_id_token.return_value = {
        "uid": "driver-123",
        "email": "driver@bustrack.app",
        "role": "driver",
        "assignedBusId": "bus-1207",
        "tenantId": "campus-a",
    }

    with (
        patch("app.core.security.is_firebase_ready", return_value=True),
        patch("app.core.security.get_auth_client", return_value=fake_auth),
    ):
        user = verify_firebase_token("fake-jwt-token")

    assert user.uid == "driver-123"
    assert user.role == UserRole.DRIVER
    assert user.assigned_bus_id == "bus-1207"
    assert user.tenant_id == "campus-a"


def test_verify_firebase_token_defaults_unknown_role_to_passenger() -> None:
    fake_auth = MagicMock()
    fake_auth.verify_id_token.return_value = {
        "uid": "user-999",
        "role": "super-hacker",
    }

    with (
        patch("app.core.security.is_firebase_ready", return_value=True),
        patch("app.core.security.get_auth_client", return_value=fake_auth),
    ):
        user = verify_firebase_token("fake-jwt-token")

    assert user.role == UserRole.PASSENGER


def test_bootstrap_endpoint_creates_profile_when_missing() -> None:
    fake_doc_snap = MagicMock()
    fake_doc_snap.exists = False

    fake_doc_ref = MagicMock()
    fake_doc_ref.get.return_value = fake_doc_snap

    fake_collection = MagicMock()
    fake_collection.document.return_value = fake_doc_ref

    fake_db = MagicMock()
    fake_db.collection.return_value = fake_collection

    fake_auth = MagicMock()
    fake_auth.verify_id_token.return_value = {
        "uid": "user-1",
        "email": "rider@bustrack.app",
    }

    def _fake_bootstrap_deps() -> tuple[Any, Any]:
        return fake_db, fake_auth

    with (
        patch("app.core.security.is_firebase_ready", return_value=True),
        patch("app.core.security.get_auth_client", return_value=fake_auth),
        patch("app.api.v1.users.get_firestore_client", return_value=fake_db),
        patch("app.api.v1.users.get_auth_client", return_value=fake_auth),
    ):
        client = TestClient(app)
        res = client.post(
            "/api/v1/users/bootstrap",
            json={"name": "Aarav", "language": "en"},
            headers={"Authorization": "Bearer valid-token"},
        )

    assert res.status_code == 200
    data = res.json()
    assert data["uid"] == "user-1"
    assert data["name"] == "Aarav"
    assert data["role"] == "passenger"
    fake_auth.set_custom_user_claims.assert_called_once()
    fake_doc_ref.set.assert_called_once()
