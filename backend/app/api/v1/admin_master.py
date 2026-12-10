from __future__ import annotations

from datetime import UTC, datetime
from typing import Annotated, Any

from fastapi import APIRouter, Depends, HTTPException, Query, status

from app.core.firebase import get_auth_client, get_firestore_client
from app.core.security import AuthenticatedUser, UserRole, get_current_user, require_roles
from app.schemas.common import PaginatedResponse
from app.schemas.transit import (
    BuildPolylineResult,
    BusCreate,
    BusOut,
    BusUpdate,
    DriverCreate,
    DriverOut,
    DriverUpdate,
    RouteCreate,
    RouteOut,
    RouteUpdate,
    ScheduleCreate,
    ScheduleOut,
    ScheduleUpdate,
    StopCreate,
    StopOut,
    StopUpdate,
)
from app.services.routing import build_route_polyline, encode_geohash

router = APIRouter(tags=["Master Data & Admin CRUD"])

AdminDep = Annotated[AuthenticatedUser, Depends(require_roles(UserRole.ADMIN))]
AuthDep = Annotated[AuthenticatedUser, Depends(get_current_user)]


def _paginate(
    items: list[Any],
    limit: int,
    offset: int,
) -> tuple[list[Any], int]:
    total = len(items)
    return items[offset : offset + limit], total


def _list_collection(
    collection_name: str,
    tenant_id: str,
    limit: int,
    offset: int,
) -> tuple[list[tuple[str, dict[str, Any]]], int]:
    db = get_firestore_client()
    docs = db.collection(collection_name).stream()
    rows: list[tuple[str, dict[str, Any]]] = []
    for snap in docs:
        data = snap.to_dict() or {}
        if data.get("tenantId", "default") == tenant_id:
            rows.append((snap.id, data))
    rows.sort(key=lambda r: r[0])
    paged, total = _paginate(rows, limit, offset)
    return paged, total


def _bus_from_doc(doc_id: str, data: dict[str, Any]) -> BusOut:
    return BusOut(
        id=doc_id,
        plate_number=str(data.get("plateNumber") or ""),
        bus_code=str(data.get("busCode") or ""),
        capacity=int(data.get("capacity") or 45),
        model=str(data.get("model") or "Standard Transit"),
        image_url=data.get("imageUrl"),
        status=data.get("status") or "active",
        assigned_driver_id=data.get("assignedDriverId"),
        current_route_id=data.get("currentRouteId"),
        tenant_id=str(data.get("tenantId") or "default"),
    )


def _driver_from_doc(doc_id: str, data: dict[str, Any]) -> DriverOut:
    return DriverOut(
        id=doc_id,
        user_id=str(data.get("userId") or doc_id),
        name=str(data.get("name") or ""),
        email=data.get("email"),
        phone=data.get("phone"),
        license_no=str(data.get("licenseNo") or ""),
        assigned_bus_id=data.get("assignedBusId"),
        is_active=bool(data.get("isActive", True)),
        tenant_id=str(data.get("tenantId") or "default"),
    )


def _stop_from_doc(doc_id: str, data: dict[str, Any]) -> StopOut:
    return StopOut(
        id=doc_id,
        name=str(data.get("name") or ""),
        lat=float(data.get("lat") or 0.0),
        lng=float(data.get("lng") or 0.0),
        geohash=str(data.get("geohash") or ""),
        radius_meters=float(data.get("radiusMeters") or 50.0),
        tenant_id=str(data.get("tenantId") or "default"),
    )


def _route_from_doc(doc_id: str, data: dict[str, Any]) -> RouteOut:
    return RouteOut(
        id=doc_id,
        name=str(data.get("name") or ""),
        code=str(data.get("code") or "R1"),
        color=str(data.get("color") or "#1D4ED8"),
        stop_ids=list(data.get("stopIds") or []),
        polyline=str(data.get("polyline") or ""),
        distance_meters=float(data.get("distanceMeters") or 0.0),
        is_active=bool(data.get("isActive", True)),
        tenant_id=str(data.get("tenantId") or "default"),
    )


def _schedule_from_doc(doc_id: str, data: dict[str, Any]) -> ScheduleOut:
    return ScheduleOut(
        id=doc_id,
        route_id=str(data.get("routeId") or ""),
        bus_id=str(data.get("busId") or ""),
        driver_id=str(data.get("driverId") or ""),
        days_of_week=[int(d) for d in (data.get("daysOfWeek") or [])],
        start_time=str(data.get("startTime") or "08:00"),
        end_time=str(data.get("endTime") or "09:00"),
        is_active=bool(data.get("isActive", True)),
        tenant_id=str(data.get("tenantId") or "default"),
    )


def _sync_driver_bus_claims(
    driver_uid: str,
    bus_id: str | None,
    tenant_id: str,
) -> None:
    """Keep Firebase Auth custom claims aligned with driver's assigned bus."""
    auth_client = get_auth_client()
    claims: dict[str, Any] = {"role": "driver", "tenantId": tenant_id}
    if bus_id:
        claims["assignedBusId"] = bus_id
    auth_client.set_custom_user_claims(driver_uid, claims)


# ---------------- BUSES ----------------


@router.get("/buses", response_model=PaginatedResponse[BusOut])
async def list_buses(
    user: AuthDep,
    limit: int = Query(default=50, ge=1, le=200),
    offset: int = Query(default=0, ge=0),
) -> PaginatedResponse[BusOut]:
    rows, total = _list_collection("buses", user.tenant_id, limit, offset)
    return PaginatedResponse(
        items=[_bus_from_doc(doc_id, data) for doc_id, data in rows],
        total=total,
        limit=limit,
        offset=offset,
    )


@router.get("/buses/{bus_id}", response_model=BusOut)
async def get_bus(bus_id: str, _: AuthDep) -> BusOut:
    snap = get_firestore_client().collection("buses").document(bus_id).get()
    if not snap.exists:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Bus not found.")
    return _bus_from_doc(snap.id, snap.to_dict() or {})


@router.post("/buses", response_model=BusOut, status_code=status.HTTP_201_CREATED)
async def create_bus(payload: BusCreate, admin: AdminDep) -> BusOut:
    db = get_firestore_client()
    doc_ref = db.collection("buses").document()
    data = {
        "plateNumber": payload.plate_number.strip(),
        "busCode": payload.bus_code.strip(),
        "capacity": payload.capacity,
        "model": payload.model.strip(),
        "imageUrl": payload.image_url,
        "status": payload.status,
        "assignedDriverId": payload.assigned_driver_id,
        "currentRouteId": payload.current_route_id,
        "tenantId": admin.tenant_id,
    }
    doc_ref.set(data)
    return _bus_from_doc(doc_ref.id, data)


@router.put("/buses/{bus_id}", response_model=BusOut)
async def update_bus(bus_id: str, payload: BusUpdate, admin: AdminDep) -> BusOut:
    db = get_firestore_client()
    doc_ref = db.collection("buses").document(bus_id)
    if not doc_ref.get().exists:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Bus not found.")
    updates: dict[str, Any] = {}
    field_map = {
        "plate_number": "plateNumber",
        "bus_code": "busCode",
        "capacity": "capacity",
        "model": "model",
        "image_url": "imageUrl",
        "status": "status",
        "assigned_driver_id": "assignedDriverId",
        "current_route_id": "currentRouteId",
    }
    raw = payload.model_dump(exclude_unset=True)
    for k, target in field_map.items():
        if k in raw:
            updates[target] = raw[k]
    if updates:
        doc_ref.update(updates)
        if "assignedDriverId" in updates and updates["assignedDriverId"]:
            driver_uid = str(updates["assignedDriverId"])
            _sync_driver_bus_claims(driver_uid, bus_id, admin.tenant_id)
    snap = doc_ref.get()
    return _bus_from_doc(snap.id, snap.to_dict() or {})


@router.delete("/buses/{bus_id}", status_code=status.HTTP_204_NO_CONTENT)
async def delete_bus(bus_id: str, _: AdminDep) -> None:
    doc_ref = get_firestore_client().collection("buses").document(bus_id)
    if not doc_ref.get().exists:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Bus not found.")
    doc_ref.delete()


# ---------------- DRIVERS ----------------


@router.get("/drivers", response_model=PaginatedResponse[DriverOut])
async def list_drivers(
    user: AuthDep,
    limit: int = Query(default=50, ge=1, le=200),
    offset: int = Query(default=0, ge=0),
) -> PaginatedResponse[DriverOut]:
    rows, total = _list_collection("drivers", user.tenant_id, limit, offset)
    return PaginatedResponse(
        items=[_driver_from_doc(doc_id, data) for doc_id, data in rows],
        total=total,
        limit=limit,
        offset=offset,
    )


@router.post("/admin/drivers", response_model=DriverOut, status_code=status.HTTP_201_CREATED)
async def create_driver_account(payload: DriverCreate, admin: AdminDep) -> DriverOut:
    """Provision a Firebase Auth user + driver custom claims + Firestore driver & user docs."""
    auth_client = get_auth_client()
    db = get_firestore_client()

    try:
        user_record = auth_client.create_user(
            email=payload.email,
            password=payload.password,
            display_name=payload.name.strip(),
            phone_number=payload.phone.strip() if payload.phone.startswith("+") else None,
        )
    except Exception as exc:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=f"Could not create driver account: {exc}",
        ) from exc

    uid = str(user_record.uid)
    _sync_driver_bus_claims(uid, payload.assigned_bus_id, admin.tenant_id)

    now_iso = datetime.now(UTC).isoformat()
    db.collection("users").document(uid).set(
        {
            "name": payload.name.strip(),
            "phone": payload.phone.strip(),
            "email": payload.email,
            "role": "driver",
            "fcmTokens": [],
            "favorites": {"routes": [], "stops": []},
            "language": "en",
            "tenantId": admin.tenant_id,
            "createdAt": now_iso,
        }
    )

    driver_data = {
        "userId": uid,
        "name": payload.name.strip(),
        "email": payload.email,
        "phone": payload.phone.strip(),
        "licenseNo": payload.license_no.strip(),
        "assignedBusId": payload.assigned_bus_id,
        "isActive": payload.is_active,
        "tenantId": admin.tenant_id,
    }
    db.collection("drivers").document(uid).set(driver_data)

    if payload.assigned_bus_id:
        bus_ref = db.collection("buses").document(payload.assigned_bus_id)
        if bus_ref.get().exists:
            bus_ref.update({"assignedDriverId": uid})

    return _driver_from_doc(uid, driver_data)


@router.put("/drivers/{driver_id}", response_model=DriverOut)
async def update_driver(driver_id: str, payload: DriverUpdate, admin: AdminDep) -> DriverOut:
    db = get_firestore_client()
    doc_ref = db.collection("drivers").document(driver_id)
    snap = doc_ref.get()
    if not snap.exists:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Driver not found.")

    updates: dict[str, Any] = {}
    raw = payload.model_dump(exclude_unset=True)
    field_map = {
        "name": "name",
        "phone": "phone",
        "license_no": "licenseNo",
        "assigned_bus_id": "assignedBusId",
        "is_active": "isActive",
    }
    for k, target in field_map.items():
        if k in raw:
            updates[target] = raw[k]
    if updates:
        doc_ref.update(updates)
        if "assignedBusId" in updates:
            existing = snap.to_dict() or {}
            uid = str(existing.get("userId") or driver_id)
            _sync_driver_bus_claims(uid, updates["assignedBusId"], admin.tenant_id)
            if updates["assignedBusId"]:
                bus_ref = db.collection("buses").document(str(updates["assignedBusId"]))
                if bus_ref.get().exists:
                    bus_ref.update({"assignedDriverId": uid})
    updated = doc_ref.get()
    return _driver_from_doc(updated.id, updated.to_dict() or {})


@router.delete("/drivers/{driver_id}", status_code=status.HTTP_204_NO_CONTENT)
async def delete_driver(driver_id: str, _: AdminDep) -> None:
    db = get_firestore_client()
    doc_ref = db.collection("drivers").document(driver_id)
    if not doc_ref.get().exists:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Driver not found.")
    doc_ref.delete()


# ---------------- STOPS ----------------


@router.get("/stops", response_model=PaginatedResponse[StopOut])
async def list_stops(
    user: AuthDep,
    limit: int = Query(default=100, ge=1, le=500),
    offset: int = Query(default=0, ge=0),
) -> PaginatedResponse[StopOut]:
    rows, total = _list_collection("stops", user.tenant_id, limit, offset)
    return PaginatedResponse(
        items=[_stop_from_doc(doc_id, data) for doc_id, data in rows],
        total=total,
        limit=limit,
        offset=offset,
    )


@router.post("/stops", response_model=StopOut, status_code=status.HTTP_201_CREATED)
async def create_stop(payload: StopCreate, admin: AdminDep) -> StopOut:
    db = get_firestore_client()
    doc_ref = db.collection("stops").document()
    data = {
        "name": payload.name.strip(),
        "lat": payload.lat,
        "lng": payload.lng,
        "geohash": encode_geohash(payload.lat, payload.lng),
        "radiusMeters": payload.radius_meters,
        "tenantId": admin.tenant_id,
    }
    doc_ref.set(data)
    return _stop_from_doc(doc_ref.id, data)


@router.put("/stops/{stop_id}", response_model=StopOut)
async def update_stop(stop_id: str, payload: StopUpdate, _: AdminDep) -> StopOut:
    db = get_firestore_client()
    doc_ref = db.collection("stops").document(stop_id)
    snap = doc_ref.get()
    if not snap.exists:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Stop not found.")
    existing = snap.to_dict() or {}
    raw = payload.model_dump(exclude_unset=True)
    updates: dict[str, Any] = {}
    if "name" in raw:
        updates["name"] = str(raw["name"]).strip()
    if "lat" in raw:
        updates["lat"] = raw["lat"]
    if "lng" in raw:
        updates["lng"] = raw["lng"]
    if "radius_meters" in raw:
        updates["radiusMeters"] = raw["radius_meters"]
    if "lat" in updates or "lng" in updates:
        lat = float(updates.get("lat", existing.get("lat", 0.0)))
        lng = float(updates.get("lng", existing.get("lng", 0.0)))
        updates["geohash"] = encode_geohash(lat, lng)
    if updates:
        doc_ref.update(updates)
    updated = doc_ref.get()
    return _stop_from_doc(updated.id, updated.to_dict() or {})


@router.delete("/stops/{stop_id}", status_code=status.HTTP_204_NO_CONTENT)
async def delete_stop(stop_id: str, _: AdminDep) -> None:
    doc_ref = get_firestore_client().collection("stops").document(stop_id)
    if not doc_ref.get().exists:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Stop not found.")
    doc_ref.delete()


# ---------------- ROUTES ----------------


@router.get("/routes", response_model=PaginatedResponse[RouteOut])
async def list_routes(
    user: AuthDep,
    limit: int = Query(default=50, ge=1, le=200),
    offset: int = Query(default=0, ge=0),
) -> PaginatedResponse[RouteOut]:
    rows, total = _list_collection("routes", user.tenant_id, limit, offset)
    return PaginatedResponse(
        items=[_route_from_doc(doc_id, data) for doc_id, data in rows],
        total=total,
        limit=limit,
        offset=offset,
    )


@router.get("/routes/{route_id}", response_model=RouteOut)
async def get_route(route_id: str, _: AuthDep) -> RouteOut:
    snap = get_firestore_client().collection("routes").document(route_id).get()
    if not snap.exists:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Route not found.")
    return _route_from_doc(snap.id, snap.to_dict() or {})


@router.post("/routes", response_model=RouteOut, status_code=status.HTTP_201_CREATED)
async def create_route(payload: RouteCreate, admin: AdminDep) -> RouteOut:
    db = get_firestore_client()
    doc_ref = db.collection("routes").document()
    data = {
        "name": payload.name.strip(),
        "code": payload.code.strip(),
        "color": payload.color,
        "stopIds": payload.stop_ids,
        "polyline": payload.polyline,
        "distanceMeters": payload.distance_meters,
        "isActive": payload.is_active,
        "tenantId": admin.tenant_id,
    }
    doc_ref.set(data)
    return _route_from_doc(doc_ref.id, data)


@router.put("/routes/{route_id}", response_model=RouteOut)
async def update_route(route_id: str, payload: RouteUpdate, _: AdminDep) -> RouteOut:
    db = get_firestore_client()
    doc_ref = db.collection("routes").document(route_id)
    if not doc_ref.get().exists:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Route not found.")
    raw = payload.model_dump(exclude_unset=True)
    updates: dict[str, Any] = {}
    field_map = {
        "name": "name",
        "code": "code",
        "color": "color",
        "stop_ids": "stopIds",
        "polyline": "polyline",
        "distance_meters": "distanceMeters",
        "is_active": "isActive",
    }
    for k, target in field_map.items():
        if k in raw:
            updates[target] = raw[k]
    if updates:
        doc_ref.update(updates)
    updated = doc_ref.get()
    return _route_from_doc(updated.id, updated.to_dict() or {})


@router.delete("/routes/{route_id}", status_code=status.HTTP_204_NO_CONTENT)
async def delete_route(route_id: str, _: AdminDep) -> None:
    doc_ref = get_firestore_client().collection("routes").document(route_id)
    if not doc_ref.get().exists:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Route not found.")
    doc_ref.delete()


@router.post("/routes/{route_id}/build-polyline", response_model=BuildPolylineResult)
async def build_route_polyline_endpoint(
    route_id: str,
    _: AdminDep,
) -> BuildPolylineResult:
    """Fetch ordered stops for a route, compute road-following polyline via OSRM, and persist."""
    db = get_firestore_client()
    route_ref = db.collection("routes").document(route_id)
    route_snap = route_ref.get()
    if not route_snap.exists:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Route not found.")

    route_data = route_snap.to_dict() or {}
    stop_ids = list(route_data.get("stopIds") or [])
    if len(stop_ids) < 2:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Route must contain at least 2 stops to build a polyline.",
        )

    coords: list[tuple[float, float]] = []
    for sid in stop_ids:
        stop_snap = db.collection("stops").document(sid).get()
        if not stop_snap.exists:
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail=f"Stop '{sid}' referenced by route does not exist.",
            )
        stop_data = stop_snap.to_dict() or {}
        coords.append((float(stop_data["lat"]), float(stop_data["lng"])))

    encoded, dist_m, dur_s, source, decoded = await build_route_polyline(coords)
    route_ref.update({"polyline": encoded, "distanceMeters": dist_m})

    return BuildPolylineResult(
        route_id=route_id,
        polyline=encoded,
        distance_meters=dist_m,
        duration_seconds=dur_s,
        source=source,
        coordinates=decoded,
    )


# ---------------- SCHEDULES ----------------


@router.get("/schedules", response_model=PaginatedResponse[ScheduleOut])
async def list_schedules(
    user: AuthDep,
    limit: int = Query(default=50, ge=1, le=200),
    offset: int = Query(default=0, ge=0),
) -> PaginatedResponse[ScheduleOut]:
    rows, total = _list_collection("schedules", user.tenant_id, limit, offset)
    return PaginatedResponse(
        items=[_schedule_from_doc(doc_id, data) for doc_id, data in rows],
        total=total,
        limit=limit,
        offset=offset,
    )


@router.post("/schedules", response_model=ScheduleOut, status_code=status.HTTP_201_CREATED)
async def create_schedule(payload: ScheduleCreate, admin: AdminDep) -> ScheduleOut:
    db = get_firestore_client()
    doc_ref = db.collection("schedules").document()
    data = {
        "routeId": payload.route_id,
        "busId": payload.bus_id,
        "driverId": payload.driver_id,
        "daysOfWeek": payload.days_of_week,
        "startTime": payload.start_time,
        "endTime": payload.end_time,
        "isActive": payload.is_active,
        "tenantId": admin.tenant_id,
    }
    doc_ref.set(data)
    return _schedule_from_doc(doc_ref.id, data)


@router.put("/schedules/{schedule_id}", response_model=ScheduleOut)
async def update_schedule(
    schedule_id: str,
    payload: ScheduleUpdate,
    _: AdminDep,
) -> ScheduleOut:
    db = get_firestore_client()
    doc_ref = db.collection("schedules").document(schedule_id)
    if not doc_ref.get().exists:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Schedule not found.")
    raw = payload.model_dump(exclude_unset=True)
    updates: dict[str, Any] = {}
    field_map = {
        "route_id": "routeId",
        "bus_id": "busId",
        "driver_id": "driverId",
        "days_of_week": "daysOfWeek",
        "start_time": "startTime",
        "end_time": "endTime",
        "is_active": "isActive",
    }
    for k, target in field_map.items():
        if k in raw:
            updates[target] = raw[k]
    if updates:
        doc_ref.update(updates)
    updated = doc_ref.get()
    return _schedule_from_doc(updated.id, updated.to_dict() or {})


@router.delete("/schedules/{schedule_id}", status_code=status.HTTP_204_NO_CONTENT)
async def delete_schedule(schedule_id: str, _: AdminDep) -> None:
    doc_ref = get_firestore_client().collection("schedules").document(schedule_id)
    if not doc_ref.get().exists:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Schedule not found.")
    doc_ref.delete()
