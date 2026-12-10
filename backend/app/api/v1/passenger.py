from __future__ import annotations

from datetime import UTC, datetime
from typing import Annotated, Any

import polyline as poly
from fastapi import APIRouter, Depends, HTTPException, Query, status

from app.api.v1.admin_master import _route_from_doc, _stop_from_doc
from app.core.config import get_settings
from app.core.firebase import get_firestore_client, get_rtdb_ref
from app.core.security import AuthenticatedUser, UserRole, get_current_user
from app.schemas.passenger import (
    ArrivingBusPreview,
    EtaResponse,
    FeedbackCreate,
    FeedbackOut,
    NearbyStopOut,
    SearchResultsOut,
    SubscriptionCreate,
    SubscriptionOut,
)
from app.schemas.trips import TripOut
from app.services.eta import compute_eta
from app.services.routing import haversine_meters

router = APIRouter(tags=["Passenger"])

AuthDep = Annotated[AuthenticatedUser, Depends(get_current_user)]


def _decode_route_polyline(encoded: str) -> list[tuple[float, float]]:
    if not encoded:
        return []
    try:
        return [(float(lat), float(lng)) for lat, lng in poly.decode(encoded)]
    except Exception:  # noqa: BLE001
        return []


@router.get("/eta", response_model=EtaResponse)
async def get_bus_stop_eta(
    _: AuthDep,
    bus_id: str = Query(..., alias="busId"),
    stop_id: str = Query(..., alias="stopId"),
) -> EtaResponse:
    """Compute road-based ETA (seconds & confidence) for a live bus to a target stop."""
    db = get_firestore_client()
    stop_snap = db.collection("stops").document(stop_id).get()
    if not stop_snap.exists:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Stop not found.")
    stop_data = stop_snap.to_dict() or {}

    live_data = get_rtdb_ref(f"/live/{bus_id}").get()
    if not isinstance(live_data, dict):
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="No live telemetry available for this bus.",
        )

    route_id = str(live_data.get("routeId") or "")
    poly_coords: list[tuple[float, float]] = []
    if route_id:
        route_snap = db.collection("routes").document(route_id).get()
        if route_snap.exists:
            poly_coords = _decode_route_polyline(
                str((route_snap.to_dict() or {}).get("polyline") or "")
            )

    settings = get_settings()
    est = compute_eta(
        bus_lat=float(live_data.get("lat") or 0.0),
        bus_lng=float(live_data.get("lng") or 0.0),
        live_speed_mps=float(live_data.get("speed") or 0.0),
        stop_lat=float(stop_data["lat"]),
        stop_lng=float(stop_data["lng"]),
        polyline_coords=poly_coords,
        historical_avg_kmh=settings.default_avg_speed_kmh,
    )
    return EtaResponse(
        bus_id=bus_id,
        stop_id=stop_id,
        seconds=est.seconds,
        minutes=max(0, (est.seconds + 59) // 60),
        distance_meters=est.distance_meters,
        speed_kmh=est.speed_kmh,
        confidence=est.confidence,
    )


@router.get("/stops/nearby", response_model=list[NearbyStopOut])
async def get_nearby_stops(
    user: AuthDep,
    lat: float = Query(..., ge=-90.0, le=90.0),
    lng: float = Query(..., ge=-180.0, le=180.0),
    radius: float = Query(default=2500.0, ge=100.0, le=50000.0),
) -> list[NearbyStopOut]:
    """Find stops within radius (m) sorted by distance with next arriving buses."""
    db = get_firestore_client()
    settings = get_settings()

    routes_map: dict[str, dict[str, Any]] = {
        s.id: (s.to_dict() or {}) for s in db.collection("routes").stream()
    }
    buses_map: dict[str, dict[str, Any]] = {
        s.id: (s.to_dict() or {}) for s in db.collection("buses").stream()
    }
    live_all = get_rtdb_ref("/live").get()
    live_dict: dict[str, dict[str, Any]] = (
        live_all if isinstance(live_all, dict) else {}
    )

    results: list[NearbyStopOut] = []
    for snap in db.collection("stops").stream():
        sdata = snap.to_dict() or {}
        if sdata.get("tenantId", "default") != user.tenant_id:
            continue
        dist = haversine_meters(lat, lng, float(sdata["lat"]), float(sdata["lng"]))
        if dist > radius:
            continue

        arrivals: list[ArrivingBusPreview] = []
        for bus_id, ldata in live_dict.items():
            if not isinstance(ldata, dict):
                continue
            status_val = str(ldata.get("status") or "offline")
            if status_val not in ("running", "delayed"):
                continue
            r_id = str(ldata.get("routeId") or "")
            rdata = routes_map.get(r_id)
            if not rdata or snap.id not in (rdata.get("stopIds") or []):
                continue
            poly_coords = _decode_route_polyline(str(rdata.get("polyline") or ""))
            est = compute_eta(
                bus_lat=float(ldata.get("lat") or 0.0),
                bus_lng=float(ldata.get("lng") or 0.0),
                live_speed_mps=float(ldata.get("speed") or 0.0),
                stop_lat=float(sdata["lat"]),
                stop_lng=float(sdata["lng"]),
                polyline_coords=poly_coords,
                historical_avg_kmh=settings.default_avg_speed_kmh,
            )
            bdata = buses_map.get(bus_id) or {}
            arrivals.append(
                ArrivingBusPreview(
                    bus_id=bus_id,
                    bus_code=str(bdata.get("busCode") or bus_id),
                    route_id=r_id,
                    route_code=str(rdata.get("code") or ""),
                    route_name=str(rdata.get("name") or ""),
                    eta_seconds=est.seconds,
                    eta_minutes=max(1, (est.seconds + 59) // 60),
                    status=status_val,
                )
            )
        arrivals.sort(key=lambda a: a.eta_seconds)
        results.append(
            NearbyStopOut(
                stop=_stop_from_doc(snap.id, sdata),
                distance_meters=round(dist, 1),
                arriving_buses=arrivals[:4],
            )
        )

    results.sort(key=lambda item: item.distance_meters)
    return results


@router.get("/routes/search", response_model=SearchResultsOut)
async def search_routes_and_stops(
    user: AuthDep,
    q: str = Query(default="", max_length=120),
) -> SearchResultsOut:
    """Search routes and stops by name or route code."""
    db = get_firestore_client()
    query_norm = q.strip().lower()

    matched_routes = []
    for snap in db.collection("routes").stream():
        data = snap.to_dict() or {}
        if data.get("tenantId", "default") != user.tenant_id:
            continue
        name = str(data.get("name") or "").lower()
        code = str(data.get("code") or "").lower()
        if not query_norm or query_norm in name or query_norm in code:
            matched_routes.append(_route_from_doc(snap.id, data))

    matched_stops = []
    for snap in db.collection("stops").stream():
        data = snap.to_dict() or {}
        if data.get("tenantId", "default") != user.tenant_id:
            continue
        name = str(data.get("name") or "").lower()
        if not query_norm or query_norm in name:
            matched_stops.append(_stop_from_doc(snap.id, data))

    return SearchResultsOut(routes=matched_routes, stops=matched_stops)


@router.get("/subscriptions", response_model=list[SubscriptionOut])
async def list_my_subscriptions(user: AuthDep) -> list[SubscriptionOut]:
    db = get_firestore_client()
    snaps = db.collection("subscriptions").where("userId", "==", user.uid).stream()
    items = []
    for snap in snaps:
        d = snap.to_dict() or {}
        items.append(
            SubscriptionOut(
                id=snap.id,
                user_id=str(d.get("userId") or user.uid),
                route_id=str(d.get("routeId") or ""),
                stop_id=str(d.get("stopId") or ""),
                minutes_before=int(d.get("minutesBefore") or 5),
                active=bool(d.get("active", True)),
            )
        )
    return items


@router.post(
    "/subscriptions",
    response_model=SubscriptionOut,
    status_code=status.HTTP_201_CREATED,
)
async def create_subscription(
    payload: SubscriptionCreate,
    user: AuthDep,
) -> SubscriptionOut:
    db = get_firestore_client()
    doc_ref = db.collection("subscriptions").document()
    data = {
        "userId": user.uid,
        "routeId": payload.route_id,
        "stopId": payload.stop_id,
        "minutesBefore": payload.minutes_before,
        "active": True,
        "lastNotifiedTripId": None,
        "tenantId": user.tenant_id,
    }
    doc_ref.set(data)
    return SubscriptionOut(
        id=doc_ref.id,
        user_id=user.uid,
        route_id=payload.route_id,
        stop_id=payload.stop_id,
        minutes_before=payload.minutes_before,
        active=True,
    )


@router.delete("/subscriptions/{sub_id}", status_code=status.HTTP_204_NO_CONTENT)
async def delete_subscription(sub_id: str, user: AuthDep) -> None:
    db = get_firestore_client()
    doc_ref = db.collection("subscriptions").document(sub_id)
    snap = doc_ref.get()
    if not snap.exists:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Subscription not found.",
        )
    data = snap.to_dict() or {}
    if data.get("userId") != user.uid and user.role != UserRole.ADMIN:
        raise HTTPException(status_code=status.HTTP_403_FORBIDDEN, detail="Access denied.")
    doc_ref.delete()


@router.post(
    "/feedback",
    response_model=FeedbackOut,
    status_code=status.HTTP_201_CREATED,
)
async def submit_feedback(payload: FeedbackCreate, user: AuthDep) -> FeedbackOut:
    db = get_firestore_client()
    now_iso = datetime.now(UTC).isoformat()
    doc_ref = db.collection("feedback").document()
    message_text = payload.message.strip()
    data = {
        "userId": user.uid,
        "message": message_text,
        "category": payload.category,
        "createdAt": now_iso,
        "resolved": False,
        "tenantId": user.tenant_id,
    }
    doc_ref.set(data)
    return FeedbackOut(
        id=doc_ref.id,
        user_id=user.uid,
        message=message_text,
        category=payload.category,
        created_at=now_iso,
        resolved=False,
    )


@router.get("/feedback", response_model=list[FeedbackOut])
async def list_feedback(user: AuthDep) -> list[FeedbackOut]:
    db = get_firestore_client()
    query = (
        db.collection("feedback")
        if user.role == UserRole.ADMIN
        else db.collection("feedback").where("userId", "==", user.uid)
    )
    items: list[FeedbackOut] = []
    for snap in query.stream():
        d = snap.to_dict() or {}
        if d.get("tenantId", "default") != user.tenant_id:
            continue
        items.append(
            FeedbackOut(
                id=snap.id,
                user_id=str(d.get("userId") or ""),
                message=str(d.get("message") or ""),
                category=str(d.get("category") or "general"),
                created_at=str(d.get("createdAt") or ""),
                resolved=bool(d.get("resolved", False)),
            )
        )
    items.sort(key=lambda f: f.created_at, reverse=True)
    return items


@router.get("/trips/history", response_model=list[TripOut])
async def list_trip_history(
    user: AuthDep,
    limit: int = Query(default=25, ge=1, le=100),
) -> list[TripOut]:
    """Return recent completed/running trips for passenger trip history & admin review."""
    db = get_firestore_client()
    items: list[TripOut] = []
    for snap in db.collection("trips").stream():
        d = snap.to_dict() or {}
        if d.get("tenantId", "default") != user.tenant_id:
            continue
        items.append(
            TripOut(
                id=snap.id,
                schedule_id=d.get("scheduleId"),
                bus_id=str(d.get("busId") or ""),
                driver_id=str(d.get("driverId") or ""),
                route_id=str(d.get("routeId") or ""),
                status=d.get("status") or "completed",
                started_at=d.get("startedAt"),
                ended_at=d.get("endedAt"),
                stop_arrivals=[],
                delay_minutes=int(d.get("delayMinutes") or 0),
                tenant_id=str(d.get("tenantId") or "default"),
            )
        )
    items.sort(key=lambda t: t.started_at or "", reverse=True)
    return items[:limit]
