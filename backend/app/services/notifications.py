from __future__ import annotations

from typing import Any

from app.core.firebase import get_firestore_client, get_messaging_client, is_firebase_ready
from app.core.logging import get_logger

logger = get_logger(__name__)


def send_fcm_to_tokens(
    tokens: list[str],
    title: str,
    body: str,
    data: dict[str, str] | None = None,
) -> int:
    """Send an FCM multicast notification to a list of device tokens. Returns success count."""
    unique_tokens = [t for t in dict.fromkeys(tokens) if t]
    if not unique_tokens or not is_firebase_ready():
        return 0

    messaging = get_messaging_client()
    sent_count = 0
    # FCM multicast supports up to 500 tokens per batch.
    for idx in range(0, len(unique_tokens), 500):
        batch = unique_tokens[idx : idx + 500]
        msg = messaging.MulticastMessage(
            notification=messaging.Notification(title=title, body=body),
            data={k: str(v) for k, v in (data or {}).items()},
            tokens=batch,
        )
        try:
            resp = messaging.send_each_for_multicast(msg)
            sent_count += int(resp.success_count)
        except Exception as exc:  # noqa: BLE001
            logger.warning("fcm_multicast_failed", error=str(exc))
    return sent_count


def notify_route_subscribers(
    route_id: str,
    title: str,
    body: str,
    stop_id: str | None = None,
    data: dict[str, str] | None = None,
) -> int:
    """Notify users subscribed to a route (optionally filtered to a specific stop)."""
    if not is_firebase_ready():
        return 0
    db = get_firestore_client()
    subs = (
        db.collection("subscriptions")
        .where("routeId", "==", route_id)
        .where("active", "==", True)
        .stream()
    )
    user_ids: set[str] = set()
    for snap in subs:
        sdata: dict[str, Any] = snap.to_dict() or {}
        if stop_id is not None and sdata.get("stopId") != stop_id:
            continue
        if sdata.get("userId"):
            user_ids.add(str(sdata["userId"]))

    tokens: list[str] = []
    for uid in user_ids:
        usnap = db.collection("users").document(uid).get()
        if usnap.exists:
            udata = usnap.to_dict() or {}
            tokens.extend(list(udata.get("fcmTokens") or []))
    return send_fcm_to_tokens(tokens, title=title, body=body, data=data)


def notify_admins(
    title: str,
    body: str,
    tenant_id: str = "default",
    data: dict[str, str] | None = None,
) -> int:
    """Notify all admin users in a tenant via FCM."""
    if not is_firebase_ready():
        return 0
    db = get_firestore_client()
    admins = (
        db.collection("users")
        .where("role", "==", "admin")
        .where("tenantId", "==", tenant_id)
        .stream()
    )
    tokens: list[str] = []
    for snap in admins:
        udata = snap.to_dict() or {}
        tokens.extend(list(udata.get("fcmTokens") or []))
    return send_fcm_to_tokens(tokens, title=title, body=body, data=data)
