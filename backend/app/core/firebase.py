from __future__ import annotations

import base64
import json
from pathlib import Path
from typing import Any

import firebase_admin
from firebase_admin import auth, credentials, db, firestore, messaging, storage

from app.core.config import Settings, get_settings
from app.core.logging import get_logger

logger = get_logger(__name__)

_firebase_initialized = False


def init_firebase(settings: Settings | None = None) -> bool:
    """Initialize Firebase Admin SDK if credentials are available.

    Returns True if initialized, False if running without credentials (e.g., health/unit test mode).
    """
    global _firebase_initialized
    if _firebase_initialized or firebase_admin._apps:
        _firebase_initialized = True
        return True

    cfg = settings or get_settings()
    cred: credentials.Base | None = None

    if cfg.firebase_credentials_json.strip():
        raw = cfg.firebase_credentials_json.strip()
        try:
            try:
                info = json.loads(raw)
            except json.JSONDecodeError:
                decoded = base64.b64decode(raw).decode("utf-8")
                info = json.loads(decoded)
            cred = credentials.Certificate(info)
        except Exception as exc:  # noqa: BLE001
            logger.error("firebase_credentials_json_invalid", error=str(exc))
            return False
    else:
        cred_path = Path(cfg.firebase_credentials_path)
        if cred_path.exists() and cred_path.is_file():
            cred = credentials.Certificate(str(cred_path))

    if cred is None:
        logger.warning(
            "firebase_credentials_missing",
            path=cfg.firebase_credentials_path,
            hint="Place service-account.json in backend/ or set FIREBASE_CREDENTIALS_JSON",
        )
        return False

    options: dict[str, Any] = {
        "projectId": cfg.firebase_project_id,
        "databaseURL": cfg.firebase_database_url,
        "storageBucket": cfg.firebase_storage_bucket,
    }
    firebase_admin.initialize_app(cred, options)
    _firebase_initialized = True
    logger.info("firebase_initialized", project_id=cfg.firebase_project_id)
    return True


def is_firebase_ready() -> bool:
    """Check whether Firebase Admin SDK has an active app."""
    return bool(firebase_admin._apps)


def get_firestore_client() -> Any:
    """Return Firestore client, raising RuntimeError if Firebase is not configured."""
    if not is_firebase_ready():
        raise RuntimeError("Firebase Admin SDK is not initialized.")
    return firestore.client()


def get_rtdb_ref(path: str = "/") -> Any:
    """Return Realtime Database reference for the given path."""
    if not is_firebase_ready():
        raise RuntimeError("Firebase Admin SDK is not initialized.")
    return db.reference(path)


def get_auth_client() -> Any:
    """Return Firebase Auth module."""
    if not is_firebase_ready():
        raise RuntimeError("Firebase Admin SDK is not initialized.")
    return auth


def get_messaging_client() -> Any:
    """Return Firebase Cloud Messaging module."""
    if not is_firebase_ready():
        raise RuntimeError("Firebase Admin SDK is not initialized.")
    return messaging


def get_storage_bucket() -> Any:
    """Return default Firebase Storage bucket."""
    if not is_firebase_ready():
        raise RuntimeError("Firebase Admin SDK is not initialized.")
    return storage.bucket()
