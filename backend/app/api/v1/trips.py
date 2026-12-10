from __future__ import annotations

from datetime import UTC, datetime
from typing import Annotated, Any

from fastapi import APIRouter, Depends, HTTPException, status

from app.core.firebase import get_firestore_client, get_rtdb_ref
from app.core.security import AuthenticatedUser, UserRole, get_current_user, require_roles
from app.schemas.trips import (
    AlertOut,
    ArriveStopRequest,
    StopArrivalSchema,
    TelemetryBatchRequest,
    TripEndRequest,
    TripIssueRequest,
    TripOut,
    TripSosRequest,
    TripStartRequest,
)
from app.services.notifications import notify_admins, notify_route_subscribers

router = APIRouter(prefix="/trips", tags=["Trips"])

DriverOrAdminDep = Annotated[
    AuthenticatedUser,
    Depends(require_roles(UserRole.DRIVER, UserRole.ADMIN)),
]
AuthDep = Annotated[AuthenticatedUser, Depends(get_current_user)]


def _trip_from_doc(doc_id: str, data: dict[str, Any]) -> TripOut:
    arrivals_raw = list(data.get("stopArrivals") or [])
    arrivals = [
        StopArrivalSchema(
            stop_id=str(item.get("stopId") or ""),
            arrived_at=str(item.get("arrivedAt") or ""),
            delay_seconds=int(item.get("delaySeconds") or 0),
        )
        for item in arrivals_raw
    ]
    return TripOut(
        id=doc_id,
        schedule_id=data.get("scheduleId"),
        bus_id=str(data.get("busId") or ""),
        driver_id=str(data.get("driverId") or ""),
        route_id=str(data.get("routeId") or ""),
        status=data.get("status") or "scheduled",
        started_at=data.get("startedAt"),
        ended_at=data.get("endedAt"),
        stop_arrivals=arrivals,
        delay_minutes=int(data.get("delayMinutes") or 0),
        tenant_id=str(data.get("tenantId") or "default"),
    )


def _assert_trip_owner_or_admin(trip_data: dict[str, Any], user: AuthenticatedUser) -> None:
    if user.role != UserRole.ADMIN and trip_data.get("driverId") != user.uid:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="You are not assigned to this trip.",
        )


@router.get("/active", response_model=list[TripOut])
async def list_active_trips(user: AuthDep) -> list[TripOut]:
    """List currently running trips for the tenant."""
    db = get_firestore_client()
    snaps = db.collection("trips").where("status", "==", "running").stream()
    result: list[TripOut] = []
    for snap in snaps:
        data = snap.to_dict() or {}
        if data.get("tenantId", "default") == user.tenant_id:
            result.append(_trip_from_doc(snap.id, data))
    result.sort(key=lambda t: t.started_at or "", reverse=True)
    return result


@router.post("/start", response_model=TripOut, status_code=status.HTTP_201_CREATED)
async def start_trip(payload: TripStartRequest, user: DriverOrAdminDep) -> TripOut:
    """Start a live trip, verify bus & route, and initialize RTDB /live/{busId}."""
    db = get_firestore_client()
    bus_snap = db.collection("buses").document(payload.bus_id).get()
    if not bus_snap.exists:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Bus not found.")
    route_snap = db.collection("routes").document(payload.route_id).get()
    if not route_snap.exists:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Route not found.")

    bus_data = bus_snap.to_dict() or {}
    if (
        user.role == UserRole.DRIVER
        and bus_data.get("assignedDriverId") not in (None, user.uid)
        and user.assigned_bus_id not in (None, payload.bus_id)
    ):
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Driver is not assigned to this bus.",
        )

    route_data = route_snap.to_dict() or {}
    stop_ids = list(route_data.get("stopIds") or [])
    first_stop_id = stop_ids[0] if stop_ids else None

    now_iso = datetime.now(UTC).isoformat()
    now_ms = int(datetime.now(UTC).timestamp() * 1000)

    trip_data: dict[str, Any] = {
        "scheduleId": payload.schedule_id,
        "busId": payload.bus_id,
        "driverId": user.uid if user.role == UserRole.DRIVER else (
            bus_data.get("assignedDriverId") or user.uid
        ),
        "routeId": payload.route_id,
        "status": "running",
        "startedAt": now_iso,
        "endedAt": None,
        "stopArrivals": [],
        "delayMinutes": 0,
        "tenantId": user.tenant_id,
    }
    trip_ref = db.collection("trips").document()
    trip_ref.set(trip_data)

    # Update bus currentRouteId
    db.collection("buses").document(payload.bus_id).update({"currentRouteId": payload.route_id})

    # Seed initial /live/{busId} node in RTDB
    lat = payload.lat
    lng = payload.lng
    if (lat is None or lng is None) and first_stop_id:
        stop_snap = db.collection("stops").document(first_stop_id).get()
        if stop_snap.exists:
            sdata = stop_snap.to_dict() or {}
            lat = float(sdata.get("lat", 0.0))
            lng = float(sdata.get("lng", 0.0))

    get_rtdb_ref(f"/live/{payload.bus_id}").set(
        {
            "lat": lat or 0.0,
            "lng": lng or 0.0,
            "speed": 0.0,
            "heading": 0.0,
            "accuracy": 15.0,
            "tripId": trip_ref.id,
            "routeId": payload.route_id,
            "nextStopId": first_stop_id,
            "occupancy": "low",
            "status": "running",
            "ts": now_ms,
        }
    )

    return _trip_from_doc(trip_ref.id, trip_data)


@router.post("/{trip_id}/end", response_model=TripOut)
async def end_trip(
    trip_id: str,
    payload: TripEndRequest,
    user: DriverOrAdminDep,
) -> TripOut:
    """Complete or cancel an active trip and update RTDB status."""
    db = get_firestore_client()
    trip_ref = db.collection("trips").document(trip_id)
    snap = trip_ref.get()
    if not snap.exists:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Trip not found.")
    data = snap.to_dict() or {}
    _assert_trip_owner_or_admin(data, user)

    now_iso = datetime.now(UTC).isoformat()
    trip_ref.update({"status": payload.status, "endedAt": now_iso})

    bus_id = str(data.get("busId") or "")
    route_id = str(data.get("routeId") or "")
    if bus_id:
        get_rtdb_ref(f"/live/{bus_id}").update(
            {
                "status": "not_started" if payload.status == "completed" else "offline",
                "tripId": None,
                "ts": int(datetime.now(UTC).timestamp() * 1000),
            }
        )

    if payload.status == "cancelled":
        reason = payload.reason or "Trip has been cancelled by operations."
        db.collection("alerts").document().set(
            {
                "type": "delay",
                "tripId": trip_id,
                "busId": bus_id,
                "routeId": route_id,
                "message": f"Trip cancelled: {reason}",
                "createdAt": now_iso,
                "resolved": False,
                "tenantId": data.get("tenantId", "default"),
            }
        )
        notify_route_subscribers(
            route_id=route_id,
            title="Trip Cancelled",
            body=f"Bus {bus_id} trip was cancelled: {reason}",
            data={"type": "trip_cancelled", "tripId": trip_id, "routeId": route_id},
        )

    updated = trip_ref.get()
    return _trip_from_doc(updated.id, updated.to_dict() or {})


@router.post("/{trip_id}/arrive-stop", response_model=TripOut)
async def arrive_stop(
    trip_id: str,
    payload: ArriveStopRequest,
    user: DriverOrAdminDep,
) -> TripOut:
    """Mark arrival at a stop (geofence or manual override) and notify stop subscribers."""
    db = get_firestore_client()
    trip_ref = db.collection("trips").document(trip_id)
    snap = trip_ref.get()
    if not snap.exists:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Trip not found.")
    data = snap.to_dict() or {}
    _assert_trip_owner_or_admin(data, user)

    arrivals: list[dict[str, Any]] = list(data.get("stopArrivals") or [])
    if not any(a.get("stopId") == payload.stop_id for a in arrivals):
        arrivals.append(
            {
                "stopId": payload.stop_id,
                "arrivedAt": datetime.now(UTC).isoformat(),
                "delaySeconds": payload.delay_seconds,
            }
        )
        trip_ref.update({"stopArrivals": arrivals})

    route_id = str(data.get("routeId") or "")
    bus_id = str(data.get("busId") or "")
    route_snap = db.collection("routes").document(route_id).get()
    stop_ids = list((route_snap.to_dict() or {}).get("stopIds") or []) if route_snap.exists else []
    arrived_set = {str(a.get("stopId")) for a in arrivals}
    next_stop_id = next((sid for sid in stop_ids if sid not in arrived_set), None)

    if bus_id:
        get_rtdb_ref(f"/live/{bus_id}").update({"nextStopId": next_stop_id})

    stop_snap = db.collection("stops").document(payload.stop_id).get()
    stop_name = str((stop_snap.to_dict() or {}).get("name") or payload.stop_id)
    bus_snap = db.collection("buses").document(bus_id).get()
    bus_code = str((bus_snap.to_dict() or {}).get("busCode") or bus_id)

    notify_route_subscribers(
        route_id=route_id,
        stop_id=payload.stop_id,
        title=f"Bus {bus_code} arrived",
        body=f"Bus {bus_code} has arrived at {stop_name}.",
        data={
            "type": "bus_arrived",
            "tripId": trip_id,
            "busId": bus_id,
            "stopId": payload.stop_id,
        },
    )

    updated = trip_ref.get()
    return _trip_from_doc(updated.id, updated.to_dict() or {})


@router.post("/{trip_id}/issue", response_model=AlertOut, status_code=status.HTTP_201_CREATED)
async def report_trip_issue(
    trip_id: str,
    payload: TripIssueRequest,
    user: DriverOrAdminDep,
) -> AlertOut:
    """Report a delay, traffic, breakdown, or accident alert and notify passengers + admins."""
    db = get_firestore_client()
    trip_ref = db.collection("trips").document(trip_id)
    snap = trip_ref.get()
    if not snap.exists:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Trip not found.")
    data = snap.to_dict() or {}
    _assert_trip_owner_or_admin(data, user)

    bus_id = str(data.get("busId") or "")
    route_id = str(data.get("routeId") or "")
    now_iso = datetime.now(UTC).isoformat()

    if payload.delay_minutes > 0:
        trip_ref.update({"delayMinutes": payload.delay_minutes})
        if bus_id:
            get_rtdb_ref(f"/live/{bus_id}").update({"status": "delayed"})

    alert_ref = db.collection("alerts").document()
    alert_data: dict[str, Any] = {
        "type": payload.type,
        "category": payload.category,
        "tripId": trip_id,
        "busId": bus_id,
        "routeId": route_id,
        "driverId": user.uid,
        "message": payload.message.strip(),
        "createdAt": now_iso,
        "resolved": False,
        "tenantId": data.get("tenantId", "default"),
    }
    alert_ref.set(alert_data)

    bus_snap = db.collection("buses").document(bus_id).get()
    bus_code = str((bus_snap.to_dict() or {}).get("busCode") or bus_id)
    title = (
        f"Bus {bus_code} delayed by {payload.delay_minutes} min"
        if payload.type == "delay"
        else f"Bus {bus_code} service alert ({payload.category})"
    )
    notify_route_subscribers(
        route_id=route_id,
        title=title,
        body=payload.message.strip(),
        data={"type": payload.type, "tripId": trip_id, "busId": bus_id},
    )
    notify_admins(
        title=title,
        body=payload.message.strip(),
        tenant_id=str(data.get("tenantId", "default")),
        data={"type": payload.type, "alertId": alert_ref.id},
    )

    return AlertOut(
        id=alert_ref.id,
        type=payload.type,
        trip_id=trip_id,
        bus_id=bus_id,
        route_id=route_id,
        message=alert_data["message"],
        created_at=now_iso,
        resolved=False,
    )


@router.post("/{trip_id}/sos", response_model=AlertOut, status_code=status.HTTP_201_CREATED)
async def trigger_sos(
    trip_id: str,
    payload: TripSosRequest,
    user: DriverOrAdminDep,
) -> AlertOut:
    """Trigger high-priority SOS alert with live GPS coordinates to admins."""
    db = get_firestore_client()
    snap = db.collection("trips").document(trip_id).get()
    if not snap.exists:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Trip not found.")
    data = snap.to_dict() or {}
    _assert_trip_owner_or_admin(data, user)

    bus_id = str(data.get("busId") or "")
    route_id = str(data.get("routeId") or "")
    now_iso = datetime.now(UTC).isoformat()

    alert_ref = db.collection("alerts").document()
    alert_data: dict[str, Any] = {
        "type": "sos",
        "tripId": trip_id,
        "busId": bus_id,
        "routeId": route_id,
        "driverId": user.uid,
        "lat": payload.lat,
        "lng": payload.lng,
        "message": payload.message.strip(),
        "createdAt": now_iso,
        "resolved": False,
        "tenantId": data.get("tenantId", "default"),
    }
    alert_ref.set(alert_data)

    notify_admins(
        title=f"URGENT SOS · Bus {bus_id}",
        body=f"{payload.message} (Lat {payload.lat:.4f}, Lng {payload.lng:.4f})",
        tenant_id=str(data.get("tenantId", "default")),
        data={"type": "sos", "alertId": alert_ref.id, "busId": bus_id},
    )

    return AlertOut(
        id=alert_ref.id,
        type="sos",
        trip_id=trip_id,
        bus_id=bus_id,
        route_id=route_id,
        message=alert_data["message"],
        created_at=now_iso,
        resolved=False,
        lat=payload.lat,
        lng=payload.lng,
    )


@router.post("/{trip_id}/telemetry-batch", status_code=status.HTTP_202_ACCEPTED)
async def flush_telemetry_batch(
    trip_id: str,
    payload: TelemetryBatchRequest,
    user: DriverOrAdminDep,
) -> dict[str, int]:
    """Flush buffered offline GPS points to RTDB /history and latest point to /live."""
    db = get_firestore_client()
    snap = db.collection("trips").document(trip_id).get()
    if not snap.exists:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Trip not found.")
    data = snap.to_dict() or {}
    _assert_trip_owner_or_admin(data, user)

    bus_id = str(data.get("busId") or "")
    history_ref = get_rtdb_ref(f"/history/{trip_id}")
    sorted_pts = sorted(payload.points, key=lambda p: p.ts)
    for pt in sorted_pts:
        history_ref.push(
            {
                "lat": pt.lat,
                "lng": pt.lng,
                "speed": pt.speed,
                "heading": pt.heading,
                "ts": pt.ts,
            }
        )

    latest = sorted_pts[-1]
    if bus_id:
        get_rtdb_ref(f"/live/{bus_id}").update(
            {
                "lat": latest.lat,
                "lng": latest.lng,
                "speed": latest.speed,
                "heading": latest.heading,
                "accuracy": latest.accuracy,
                "occupancy": latest.occupancy,
                "ts": latest.ts,
            }
        )

    return {"flushed": len(sorted_pts)}
