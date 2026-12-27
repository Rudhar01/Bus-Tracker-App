"""On-demand in-process demo bus simulator for always-on cloud deployments.

Runs inside FastAPI when `ENABLE_DEMO_SIMULATOR=true`, stays active while real
users are calling API/WebSocket endpoints, and automatically parks simulated
buses (`status: "not_started"`) after `DEMO_SIMULATOR_IDLE_SECONDS` of zero
user traffic so Firebase Spark free-tier quotas are never wasted overnight.
"""

from __future__ import annotations

import asyncio
import contextlib
import math
import time
from dataclasses import dataclass, field
from datetime import UTC, datetime
from typing import Any

import polyline as poly
from google.api_core.exceptions import ResourceExhausted

from app.core.config import get_settings
from app.core.firebase import get_firestore_client, get_rtdb_ref, is_firebase_ready
from app.core.logging import get_logger
from app.services.cache import firestore_cache
from app.services.geofence import (
    StopGeofence,
    evaluate_stop_arrival,
    find_next_unvisited_stop,
)

logger = get_logger(__name__)

_STATIC_CACHE_TTL = 600.0
_QUOTA_BACKOFF_SECONDS = 900.0


@dataclass
class _SimBusState:
    bus_id: str
    bus_code: str
    route_id: str
    trip_id: str
    path: list[tuple[float, float]]
    cursor: int
    stops: list[StopGeofence]
    status: str
    occupancy: str
    visited: set[str] = field(default_factory=set)


_task: asyncio.Task[None] | None = None
_wake_event: asyncio.Event | None = None
_active_until: float = 0.0
_backoff_until: float = 0.0
_sim_buses: list[_SimBusState] = []
_parked: bool = False


def bearing_degrees(lat1: float, lng1: float, lat2: float, lng2: float) -> float:
    """Return compass bearing in degrees [0, 360) from point 1 to point 2."""
    phi1 = math.radians(lat1)
    phi2 = math.radians(lat2)
    d_lambda = math.radians(lng2 - lng1)
    y = math.sin(d_lambda) * math.cos(phi2)
    x = math.cos(phi1) * math.sin(phi2) - math.sin(phi1) * math.cos(phi2) * math.cos(d_lambda)
    return (math.degrees(math.atan2(y, x)) + 360.0) % 360.0


def densify_path(
    coords: list[tuple[float, float]],
    steps_per_segment: int = 6,
) -> list[tuple[float, float]]:
    """Subdivide each polyline segment into smooth intermediate waypoints."""
    if len(coords) < 2:
        return coords
    dense: list[tuple[float, float]] = []
    for i in range(len(coords) - 1):
        lat1, lng1 = coords[i]
        lat2, lng2 = coords[i + 1]
        for s in range(steps_per_segment):
            t = s / steps_per_segment
            dense.append((lat1 + (lat2 - lat1) * t, lng1 + (lng2 - lng1) * t))
    dense.append(coords[-1])
    return dense


def mark_demo_simulator_activity() -> None:
    """Extend the active demo window and wake a sleeping simulator immediately."""
    global _active_until
    settings = get_settings()
    if not settings.enable_demo_simulator:
        return
    _active_until = time.monotonic() + float(settings.demo_simulator_idle_seconds)
    if _wake_event is not None:
        _wake_event.set()


def get_demo_simulator_status() -> dict[str, Any]:
    """Return lightweight status metadata for /api/v1/simulator/status."""
    settings = get_settings()
    remaining = max(0, int(_active_until - time.monotonic()))
    return {
        "enabled": settings.enable_demo_simulator,
        "running": _task is not None and not _task.done() and remaining > 0,
        "parked": _parked,
        "active_for_seconds": remaining,
        "bus_count": len(_sim_buses),
    }


def _init_sim_state_sync() -> list[_SimBusState]:
    """Load routes/stops/buses via TTL cache and build initial simulation state."""
    db = get_firestore_client()

    def _load(name: str) -> dict[str, dict[str, Any]]:
        return {d.id: (d.to_dict() or {}) for d in db.collection(name).stream()}

    stops_map: dict[str, dict[str, Any]] = firestore_cache.get_or_load(
        "stops", _STATIC_CACHE_TTL, lambda: _load("stops")
    )
    routes_map: dict[str, dict[str, Any]] = firestore_cache.get_or_load(
        "routes", _STATIC_CACHE_TTL, lambda: _load("routes")
    )
    buses_map: dict[str, dict[str, Any]] = firestore_cache.get_or_load(
        "buses", _STATIC_CACHE_TTL, lambda: _load("buses")
    )

    states: list[_SimBusState] = []
    active_buses = [
        (bid, bdata)
        for bid, bdata in sorted(buses_map.items())
        if bdata.get("status") == "active"
    ]

    for idx, (bus_id, bdata) in enumerate(active_buses):
        route_id = str(bdata.get("currentRouteId") or "")
        rdata = routes_map.get(route_id)
        if not rdata:
            continue

        encoded = str(rdata.get("polyline") or "")
        raw_coords = (
            [(float(a), float(b)) for a, b in poly.decode(encoded)]
            if encoded
            else [
                (float(stops_map[sid]["lat"]), float(stops_map[sid]["lng"]))
                for sid in (rdata.get("stopIds") or [])
                if sid in stops_map
            ]
        )
        path = densify_path(raw_coords, steps_per_segment=6)
        if len(path) < 2:
            continue

        ordered_stops = [
            StopGeofence(
                stop_id=sid,
                name=str(stops_map[sid]["name"]),
                lat=float(stops_map[sid]["lat"]),
                lng=float(stops_map[sid]["lng"]),
                radius_meters=float(stops_map[sid].get("radiusMeters", 50.0)),
            )
            for sid in (rdata.get("stopIds") or [])
            if sid in stops_map
        ]

        # Reuse deterministic trip ID so restarts never accumulate orphaned trip docs.
        trip_id = f"sim-trip-{bus_id}"
        trip_ref = db.collection("trips").document(trip_id)
        if not trip_ref.get().exists:
            trip_ref.set(
                {
                    "scheduleId": None,
                    "busId": bus_id,
                    "driverId": bdata.get("assignedDriverId") or "sim-driver",
                    "routeId": route_id,
                    "status": "running",
                    "startedAt": datetime.now(UTC).isoformat(),
                    "endedAt": None,
                    "stopArrivals": [],
                    "delayMinutes": 2 if idx % 3 == 2 else 0,
                    "tenantId": bdata.get("tenantId") or "default",
                },
                merge=True,
            )

        states.append(
            _SimBusState(
                bus_id=bus_id,
                bus_code=str(bdata.get("busCode") or bus_id),
                route_id=route_id,
                trip_id=trip_id,
                path=path,
                cursor=(idx * 7) % len(path),
                stops=ordered_stops,
                status="delayed" if idx % 3 == 2 else "running",
                occupancy="medium" if idx % 2 == 0 else "low",
            )
        )
    return states


def _is_real_driver_active(entry: Any, now_ms: int, timeout_seconds: int) -> bool:
    """Return True when a live RTDB node belongs to an active non-simulated driver."""
    if not isinstance(entry, dict):
        return False
    if entry.get("simulated") is True:
        return False
    status_val = str(entry.get("status") or "")
    if status_val not in ("running", "delayed"):
        return False
    ts = int(entry.get("ts") or 0)
    return ts > 0 and (now_ms - ts) <= timeout_seconds * 1000


def _step_once_sync(states: list[_SimBusState]) -> int:
    """Advance simulated buses one step in RTDB `/live`, yielding to real drivers."""
    settings = get_settings()
    now_ms = int(datetime.now(UTC).timestamp() * 1000)
    live_raw = get_rtdb_ref("/live").get()
    live_map = live_raw if isinstance(live_raw, dict) else {}

    updated = 0
    for st in states:
        if _is_real_driver_active(
            live_map.get(st.bus_id), now_ms, settings.offline_bus_timeout_seconds
        ):
            continue

        next_cursor = (st.cursor + 1) % len(st.path)
        if next_cursor == 0:
            st.visited.clear()

        lat1, lng1 = st.path[st.cursor]
        lat2, lng2 = st.path[next_cursor]
        heading = bearing_degrees(lat1, lng1, lat2, lng2)
        st.cursor = next_cursor

        hit = evaluate_stop_arrival(lat2, lng2, st.stops, st.visited)
        if hit is not None:
            st.visited.add(hit.stop_id)

        next_stop = find_next_unvisited_stop(st.stops, st.visited)
        get_rtdb_ref(f"/live/{st.bus_id}").set(
            {
                "lat": lat2,
                "lng": lng2,
                "speed": 9.2,
                "heading": round(heading, 1),
                "accuracy": 6.0,
                "tripId": st.trip_id,
                "routeId": st.route_id,
                "nextStopId": next_stop.stop_id if next_stop else None,
                "occupancy": st.occupancy,
                "status": st.status,
                "simulated": True,
                "ts": now_ms,
            }
        )
        updated += 1
    return updated


def _park_simulated_buses_sync(states: list[_SimBusState]) -> None:
    """Set simulated `/live` nodes to `not_started` when going idle so monitor won't alert."""
    if not is_firebase_ready() or not states:
        return
    live_raw = get_rtdb_ref("/live").get()
    if not isinstance(live_raw, dict):
        return
    now_ms = int(datetime.now(UTC).timestamp() * 1000)
    for st in states:
        entry = live_raw.get(st.bus_id)
        if isinstance(entry, dict) and entry.get("simulated") is True:
            get_rtdb_ref(f"/live/{st.bus_id}").update(
                {"status": "not_started", "speed": 0.0, "ts": now_ms}
            )


async def _simulator_loop() -> None:
    """Background loop that moves buses only while active user traffic is recent."""
    global _backoff_until, _parked, _sim_buses
    settings = get_settings()

    while True:
        try:
            now = time.monotonic()
            if now >= _active_until:
                if not _parked and _sim_buses:
                    await asyncio.to_thread(_park_simulated_buses_sync, _sim_buses)
                    _parked = True
                    logger.info("demo_simulator_parked_idle", bus_count=len(_sim_buses))
                if _wake_event is None:
                    break
                _wake_event.clear()
                # Re-check in case activity occurred just before clear().
                if time.monotonic() < _active_until:
                    continue
                await _wake_event.wait()
                continue

            if not is_firebase_ready() or now < _backoff_until:
                await asyncio.sleep(settings.demo_simulator_interval_seconds)
                continue

            _parked = False
            if not _sim_buses:
                try:
                    _sim_buses = await asyncio.to_thread(_init_sim_state_sync)
                    logger.info("demo_simulator_initialized", bus_count=len(_sim_buses))
                except ResourceExhausted:
                    _backoff_until = time.monotonic() + _QUOTA_BACKOFF_SECONDS
                    logger.warning("demo_simulator_quota_backoff")
                    await asyncio.sleep(settings.demo_simulator_interval_seconds)
                    continue

            if _sim_buses:
                await asyncio.to_thread(_step_once_sync, _sim_buses)

            await asyncio.sleep(settings.demo_simulator_interval_seconds)
        except asyncio.CancelledError:
            raise
        except Exception:
            logger.exception("demo_simulator_tick_failed")
            await asyncio.sleep(settings.demo_simulator_interval_seconds)


def start_demo_simulator() -> None:
    """Start the background demo simulator task if enabled."""
    global _active_until, _parked, _task, _wake_event
    settings = get_settings()
    if not settings.enable_demo_simulator or _task is not None:
        return
    _wake_event = asyncio.Event()
    _parked = False
    _active_until = time.monotonic() + float(settings.demo_simulator_idle_seconds)
    _task = asyncio.create_task(_simulator_loop())
    logger.info(
        "demo_simulator_started",
        interval_seconds=settings.demo_simulator_interval_seconds,
        idle_seconds=settings.demo_simulator_idle_seconds,
    )


async def stop_demo_simulator() -> None:
    """Cancel the simulator task and park simulated buses cleanly."""
    global _task, _wake_event
    if _task is not None:
        _task.cancel()
        with contextlib.suppress(asyncio.CancelledError):
            await _task
        _task = None
    _wake_event = None
    if _sim_buses:
        try:
            await asyncio.to_thread(_park_simulated_buses_sync, _sim_buses)
        except Exception:  # noqa: BLE001
            logger.warning("demo_simulator_park_on_stop_failed")
    logger.info("demo_simulator_stopped")
