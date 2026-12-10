from __future__ import annotations

from collections import defaultdict
from datetime import UTC, datetime, timedelta
from typing import Annotated, Any, Literal

from fastapi import APIRouter, Depends, HTTPException, status
from pydantic import BaseModel, Field

from app.core.firebase import get_firestore_client, get_rtdb_ref
from app.core.security import AuthenticatedUser, UserRole, require_roles
from app.schemas.passenger import FeedbackOut
from app.schemas.trips import AlertOut
from app.services.notifications import notify_route_subscribers, send_fcm_to_tokens

router = APIRouter(tags=["Admin Analytics & Operations"])

AdminDep = Annotated[AuthenticatedUser, Depends(require_roles(UserRole.ADMIN))]


class DailyTripCount(BaseModel):
    date: str
    count: int


class RouteDelayStat(BaseModel):
    route_id: str
    route_name: str
    avg_delay_minutes: float


class AnalyticsSummaryOut(BaseModel):
    active_buses: int
    delayed_buses: int
    offline_buses: int
    trips_today: int
    on_time_percent: float
    trips_per_day: list[DailyTripCount]
    avg_delay_per_route: list[RouteDelayStat]


class ReplayPointOut(BaseModel):
    lat: float
    lng: float
    speed: float = 0.0
    heading: float = 0.0
    ts: int


class AnnouncementRequest(BaseModel):
    title: str = Field(min_length=2, max_length=120)
    message: str = Field(min_length=3, max_length=500)
    route_id: str | None = None


@router.get("/analytics/summary", response_model=AnalyticsSummaryOut)
async def get_analytics_summary(admin: AdminDep) -> AnalyticsSummaryOut:
    """Return live fleet counters and historical on-time & delay metrics."""
    db = get_firestore_client()
    live_raw = get_rtdb_ref("/live").get()
    live_map: dict[str, Any] = live_raw if isinstance(live_raw, dict) else {}

    active_count = 0
    delayed_count = 0
    offline_count = 0
    for entry in live_map.values():
        if not isinstance(entry, dict):
            continue
        st = str(entry.get("status") or "")
        if st == "running":
            active_count += 1
        elif st == "delayed":
            active_count += 1
            delayed_count += 1
        elif st == "offline":
            offline_count += 1

    routes_map = {
        s.id: str((s.to_dict() or {}).get("name") or s.id)
        for s in db.collection("routes").stream()
    }

    now = datetime.now(UTC)
    today_prefix = now.strftime("%Y-%m-%d")
    trips_today = 0
    total_evaluated = 0
    on_time_count = 0

    day_counts: dict[str, int] = {
        (now - timedelta(days=i)).strftime("%Y-%m-%d"): 0 for i in range(6, -1, -1)
    }
    route_delays: dict[str, list[int]] = defaultdict(list)

    for snap in db.collection("trips").stream():
        d = snap.to_dict() or {}
        if d.get("tenantId", "default") != admin.tenant_id:
            continue
        started_at = str(d.get("startedAt") or "")
        day_str = started_at[:10] if len(started_at) >= 10 else ""
        if day_str == today_prefix:
            trips_today += 1
        if day_str in day_counts:
            day_counts[day_str] += 1

        if d.get("status") in ("running", "completed"):
            delay_min = int(d.get("delayMinutes") or 0)
            total_evaluated += 1
            if delay_min <= 5:
                on_time_count += 1
            rid = str(d.get("routeId") or "")
            if rid:
                route_delays[rid].append(delay_min)

    on_time_pct = (
        round((on_time_count / total_evaluated) * 100.0, 1)
        if total_evaluated > 0
        else 100.0
    )

    return AnalyticsSummaryOut(
        active_buses=active_count,
        delayed_buses=delayed_count,
        offline_buses=offline_count,
        trips_today=trips_today,
        on_time_percent=on_time_pct,
        trips_per_day=[
            DailyTripCount(date=k, count=v) for k, v in day_counts.items()
        ],
        avg_delay_per_route=[
            RouteDelayStat(
                route_id=rid,
                route_name=routes_map.get(rid, rid),
                avg_delay_minutes=round(sum(vals) / len(vals), 1),
            )
            for rid, vals in route_delays.items()
        ],
    )


@router.get("/trips/{trip_id}/replay", response_model=list[ReplayPointOut])
async def get_trip_replay(trip_id: str, _: AdminDep) -> list[ReplayPointOut]:
    """Return chronological GPS points for a trip from RTDB /history/{tripId}."""
    raw = get_rtdb_ref(f"/history/{trip_id}").get()
    if not isinstance(raw, dict):
        return []
    points = []
    for entry in raw.values():
        if not isinstance(entry, dict):
            continue
        points.append(
            ReplayPointOut(
                lat=float(entry.get("lat") or 0.0),
                lng=float(entry.get("lng") or 0.0),
                speed=float(entry.get("speed") or 0.0),
                heading=float(entry.get("heading") or 0.0),
                ts=int(entry.get("ts") or 0),
            )
        )
    points.sort(key=lambda p: p.ts)
    return points


@router.post("/announcements", response_model=AlertOut, status_code=status.HTTP_201_CREATED)
async def broadcast_announcement(
    payload: AnnouncementRequest,
    admin: AdminDep,
) -> AlertOut:
    """Broadcast announcement to all users or a specific route's subscribers via FCM."""
    db = get_firestore_client()
    now_iso = datetime.now(UTC).isoformat()
    alert_ref = db.collection("alerts").document()
    alert_data = {
        "type": "announcement",
        "tripId": None,
        "busId": None,
        "routeId": payload.route_id,
        "message": f"{payload.title.strip()}: {payload.message.strip()}",
        "createdAt": now_iso,
        "resolved": False,
        "tenantId": admin.tenant_id,
    }
    alert_ref.set(alert_data)

    if payload.route_id:
        notify_route_subscribers(
            route_id=payload.route_id,
            title=payload.title.strip(),
            body=payload.message.strip(),
            data={"type": "announcement", "routeId": payload.route_id},
        )
    else:
        tokens: list[str] = []
        for snap in db.collection("users").where("tenantId", "==", admin.tenant_id).stream():
            udata = snap.to_dict() or {}
            tokens.extend(list(udata.get("fcmTokens") or []))
        send_fcm_to_tokens(
            tokens,
            title=payload.title.strip(),
            body=payload.message.strip(),
            data={"type": "announcement"},
        )

    return AlertOut(
        id=alert_ref.id,
        type="announcement",
        route_id=payload.route_id,
        message=str(alert_data["message"]),
        created_at=now_iso,
        resolved=False,
    )


@router.get("/alerts", response_model=list[AlertOut])
async def list_alerts(admin: AdminDep) -> list[AlertOut]:
    db = get_firestore_client()
    items: list[AlertOut] = []
    for snap in db.collection("alerts").stream():
        d = snap.to_dict() or {}
        if d.get("tenantId", "default") != admin.tenant_id:
            continue
        raw_type = str(d.get("type") or "announcement")
        alert_type: Literal["delay", "breakdown", "sos", "announcement", "offline"] = (
            raw_type  # type: ignore[assignment]
            if raw_type in ("delay", "breakdown", "sos", "announcement", "offline")
            else "announcement"
        )
        items.append(
            AlertOut(
                id=snap.id,
                type=alert_type,
                trip_id=d.get("tripId"),
                bus_id=d.get("busId"),
                route_id=d.get("routeId"),
                message=str(d.get("message") or ""),
                created_at=str(d.get("createdAt") or ""),
                resolved=bool(d.get("resolved", False)),
                lat=d.get("lat"),
                lng=d.get("lng"),
            )
        )
    items.sort(key=lambda a: a.created_at, reverse=True)
    return items


@router.post("/alerts/{alert_id}/resolve", response_model=AlertOut)
async def resolve_alert(alert_id: str, _: AdminDep) -> AlertOut:
    db = get_firestore_client()
    ref = db.collection("alerts").document(alert_id)
    snap = ref.get()
    if not snap.exists:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Alert not found.")
    ref.update({"resolved": True})
    d = ref.get().to_dict() or {}
    return AlertOut(
        id=alert_id,
        type=d.get("type") or "announcement",
        trip_id=d.get("tripId"),
        bus_id=d.get("busId"),
        route_id=d.get("routeId"),
        message=str(d.get("message") or ""),
        created_at=str(d.get("createdAt") or ""),
        resolved=True,
        lat=d.get("lat"),
        lng=d.get("lng"),
    )


@router.post("/feedback/{feedback_id}/resolve", response_model=FeedbackOut)
async def resolve_feedback(feedback_id: str, _: AdminDep) -> FeedbackOut:
    db = get_firestore_client()
    ref = db.collection("feedback").document(feedback_id)
    snap = ref.get()
    if not snap.exists:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Feedback not found.")
    ref.update({"resolved": True})
    d = ref.get().to_dict() or {}
    return FeedbackOut(
        id=feedback_id,
        user_id=str(d.get("userId") or ""),
        message=str(d.get("message") or ""),
        category=str(d.get("category") or "general"),
        created_at=str(d.get("createdAt") or ""),
        resolved=True,
    )
