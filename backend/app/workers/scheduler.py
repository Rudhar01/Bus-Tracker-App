from __future__ import annotations

import asyncio
import time
from datetime import UTC, datetime, timedelta, timezone
from typing import Any

import polyline as poly
from apscheduler.schedulers.asyncio import AsyncIOScheduler
from google.api_core.exceptions import ResourceExhausted

from app.core.config import get_settings
from app.core.firebase import get_firestore_client, get_rtdb_ref, is_firebase_ready
from app.core.logging import get_logger
from app.services.cache import firestore_cache
from app.services.eta import compute_eta
from app.services.geofence import (
    StopGeofence,
    evaluate_stop_arrival,
    find_next_unvisited_stop,
)
from app.services.notifications import (
    notify_admins,
    notify_route_subscribers,
    send_fcm_to_tokens,
)

logger = get_logger(__name__)

_scheduler: AsyncIOScheduler | None = None

# --- Free-tier protection -------------------------------------------------
STATIC_TTL = 600  # stops, routes, buses: reload at most every 10 minutes
DYNAMIC_TTL = 120  # running trips, subscriptions: reload at most every 2 minutes
QUOTA_BACKOFF_SECONDS = 900  # pause the monitor for 15 minutes on quota errors
_backoff_until: float = 0.0

# India has no daylight saving, so a fixed offset is safe and needs no tzdata.
IST = timezone(timedelta(hours=5, minutes=30))


def evaluate_offline_buses(
    live_map: dict[str, dict[str, Any]],
    now_ms: int,
    timeout_seconds: int = 60,
) -> list[str]:
    """Identify running/delayed buses whose telemetry timestamp is older than timeout_seconds."""
    stale: list[str] = []
    threshold_ms = timeout_seconds * 1000
    for bus_id, entry in live_map.items():
        if not isinstance(entry, dict):
            continue
        status_val = str(entry.get("status") or "")
        if status_val not in ("running", "delayed"):
            continue
        ts = int(entry.get("ts") or 0)
        if ts > 0 and (now_ms - ts) > threshold_ms:
            stale.append(bus_id)
    return stale


async def monitor_live_buses_job() -> None:
    """Run the blocking monitor in a worker thread, and pause on quota errors."""
    global _backoff_until
    if time.monotonic() < _backoff_until:
        return
    try:
        await asyncio.to_thread(_monitor_sync)
    except ResourceExhausted:
        _backoff_until = time.monotonic() + QUOTA_BACKOFF_SECONDS
        logger.warning("firestore_quota_exhausted_backing_off")
    except Exception:
        logger.exception("monitor_live_buses_failed")


def _monitor_sync() -> None:
    """Watch RTDB /live for offline buses, 50m geofence arrivals, and proximity FCM alerts."""
    if not is_firebase_ready():
        return

    settings = get_settings()
    db = get_firestore_client()  # creating the client costs no reads
    live_raw = get_rtdb_ref("/live").get()
    if not isinstance(live_raw, dict):
        return

    now = datetime.now(UTC)
    now_ms = int(now.timestamp() * 1000)

    # 1) Offline detection (> timeout seconds stale)
    stale_bus_ids = evaluate_offline_buses(
        live_raw, now_ms, timeout_seconds=settings.offline_bus_timeout_seconds
    )
    for bus_id in stale_bus_ids:
        entry = live_raw.get(bus_id) or {}
        trip_id = entry.get("tripId")
        route_id = entry.get("routeId")
        get_rtdb_ref(f"/live/{bus_id}").update({"status": "offline"})
        db.collection("alerts").document().set(
            {
                "type": "offline",
                "tripId": trip_id,
                "busId": bus_id,
                "routeId": route_id,
                "message": (
                    f"Bus {bus_id} went offline "
                    f"(no GPS update for > {settings.offline_bus_timeout_seconds}s)."
                ),
                "createdAt": now.isoformat(),
                "resolved": False,
                "tenantId": "default",
            }
        )
        notify_admins(
            title=f"Bus {bus_id} Offline",
            body=(
                "No GPS telemetry received for over "
                f"{settings.offline_bus_timeout_seconds} seconds."
            ),
            data={"type": "offline", "busId": bus_id},
        )

    # Stop here when nothing is moving: no Firestore reads at all.
    active_ids = [
        bus_id
        for bus_id, entry in live_raw.items()
        if isinstance(entry, dict)
        and bus_id not in stale_bus_ids
        and entry.get("status") in ("running", "delayed")
    ]
    if not active_ids:
        return

    def _load(name: str) -> dict[str, dict[str, Any]]:
        return {d.id: (d.to_dict() or {}) for d in db.collection(name).stream()}

    # Rarely-changing data is cached; admin writes call firestore_cache.invalidate(...)
    stops_map = firestore_cache.get_or_load("stops", STATIC_TTL, lambda: _load("stops"))
    routes_map = firestore_cache.get_or_load("routes", STATIC_TTL, lambda: _load("routes"))
    buses_map = firestore_cache.get_or_load("buses", STATIC_TTL, lambda: _load("buses"))
    active_trips = firestore_cache.get_or_load(
        "running_trips",
        DYNAMIC_TTL,
        lambda: {
            t.id: (t.to_dict() or {})
            for t in db.collection("trips").where("status", "==", "running").stream()
        },
    )
    subs = firestore_cache.get_or_load(
        "active_subs",
        DYNAMIC_TTL,
        lambda: [
            (s.id, s.to_dict() or {})
            for s in db.collection("subscriptions").where("active", "==", True).stream()
        ],
    )

    for bus_id, entry in live_raw.items():
        if not isinstance(entry, dict) or bus_id in stale_bus_ids:
            continue
        if entry.get("status") not in ("running", "delayed"):
            continue
        trip_id = str(entry.get("tripId") or "")
        route_id = str(entry.get("routeId") or "")
        if not trip_id or trip_id not in active_trips or route_id not in routes_map:
            continue

        rdata = routes_map[route_id]
        stop_ids = [sid for sid in (rdata.get("stopIds") or []) if sid in stops_map]
        geofences = [
            StopGeofence(
                stop_id=sid,
                name=str(stops_map[sid].get("name") or sid),
                lat=float(stops_map[sid]["lat"]),
                lng=float(stops_map[sid]["lng"]),
                radius_meters=float(
                    stops_map[sid].get("radiusMeters") or settings.geofence_radius_meters
                ),
            )
            for sid in stop_ids
        ]

        trip_data = active_trips[trip_id]
        arrivals = list(trip_data.get("stopArrivals") or [])
        arrived_ids = {str(a.get("stopId")) for a in arrivals}

        lat = float(entry.get("lat") or 0.0)
        lng = float(entry.get("lng") or 0.0)
        speed = float(entry.get("speed") or 0.0)
        bus_code = str((buses_map.get(bus_id) or {}).get("busCode") or bus_id)

        # 2) Geofence arrival check
        hit = evaluate_stop_arrival(
            lat, lng, geofences, arrived_ids, settings.geofence_radius_meters
        )
        if hit is not None:
            arrivals.append(
                {
                    "stopId": hit.stop_id,
                    "arrivedAt": now.isoformat(),
                    "delaySeconds": int(trip_data.get("delayMinutes") or 0) * 60,
                }
            )
            arrived_ids.add(hit.stop_id)
            trip_data["stopArrivals"] = arrivals  # keep the cached copy current
            next_stop = find_next_unvisited_stop(geofences, arrived_ids)
            db.collection("trips").document(trip_id).update({"stopArrivals": arrivals})
            get_rtdb_ref(f"/live/{bus_id}").update(
                {"nextStopId": next_stop.stop_id if next_stop else None}
            )
            notify_route_subscribers(
                route_id=route_id,
                stop_id=hit.stop_id,
                title=f"Bus {bus_code} arrived",
                body=f"Bus {bus_code} has arrived at {hit.name}.",
                data={"type": "bus_arrived", "busId": bus_id, "stopId": hit.stop_id},
            )

        # 3) Proximity ETA alerts for subscribed stops
        encoded_poly = str(rdata.get("polyline") or "")
        poly_coords = (
            [(float(a), float(b)) for a, b in poly.decode(encoded_poly)]
            if encoded_poly
            else []
        )

        for sub_id, sdata in subs:
            if sdata.get("routeId") != route_id:
                continue
            if sdata.get("lastNotifiedTripId") == trip_id:
                continue
            target_sid = str(sdata.get("stopId") or "")
            if target_sid in arrived_ids or target_sid not in stops_map:
                continue
            target_stop = stops_map[target_sid]
            est = compute_eta(
                bus_lat=lat,
                bus_lng=lng,
                live_speed_mps=speed,
                stop_lat=float(target_stop["lat"]),
                stop_lng=float(target_stop["lng"]),
                polyline_coords=poly_coords,
                historical_avg_kmh=settings.default_avg_speed_kmh,
            )
            mins_before = int(sdata.get("minutesBefore") or 5)
            if est.seconds <= mins_before * 60:
                uid = str(sdata.get("userId") or "")
                usnap = db.collection("users").document(uid).get()
                tokens = (
                    list((usnap.to_dict() or {}).get("fcmTokens") or [])
                    if usnap.exists
                    else []
                )
                eta_min = max(1, (est.seconds + 59) // 60)
                stop_label = target_stop.get("name", target_sid)
                send_fcm_to_tokens(
                    tokens,
                    title=f"Bus {bus_code} is {eta_min} min away",
                    body=f"Bus {bus_code} is {eta_min} minutes away from {stop_label}.",
                    data={"type": "proximity", "busId": bus_id, "stopId": target_sid},
                )
                db.collection("subscriptions").document(sub_id).update(
                    {"lastNotifiedTripId": trip_id}
                )
                sdata["lastNotifiedTripId"] = trip_id  # keep the cached copy current


async def generate_daily_scheduled_trips_job() -> None:
    """Create today's scheduled trips for active recurring schedules (idempotent)."""
    if not is_firebase_ready():
        return
    try:
        await asyncio.to_thread(_generate_trips_sync)
    except ResourceExhausted:
        logger.warning("firestore_quota_exhausted_trip_generation_skipped")
    except Exception:
        logger.exception("generate_daily_trips_failed")


def _generate_trips_sync() -> None:
    db = get_firestore_client()
    now = datetime.now(IST)  # local date, so trips are not made for the wrong day
    weekday = now.isoweekday()  # 1=Mon .. 7=Sun
    today_key = now.strftime("%Y-%m-%d")

    created = False
    for snap in db.collection("schedules").where("isActive", "==", True).stream():
        sdata = snap.to_dict() or {}
        if weekday not in (sdata.get("daysOfWeek") or []):
            continue
        doc_id = f"sched_{snap.id}_{today_key}"
        trip_ref = db.collection("trips").document(doc_id)
        if not trip_ref.get().exists:
            trip_ref.set(
                {
                    "scheduleId": snap.id,
                    "busId": sdata.get("busId"),
                    "driverId": sdata.get("driverId"),
                    "routeId": sdata.get("routeId"),
                    "status": "scheduled",
                    "startedAt": None,
                    "endedAt": None,
                    "stopArrivals": [],
                    "delayMinutes": 0,
                    "tenantId": sdata.get("tenantId", "default"),
                    "scheduledDate": today_key,
                }
            )
            created = True
    if created:
        firestore_cache.invalidate("running_trips")


async def cleanup_old_history_job() -> None:
    """Purge RTDB /history points older than HISTORY_TTL_DAYS."""
    if not is_firebase_ready():
        return
    try:
        await asyncio.to_thread(_cleanup_history_sync)
    except Exception:
        logger.exception("cleanup_old_history_failed")


def _cleanup_history_sync() -> None:
    settings = get_settings()
    cutoff_dt = datetime.now(UTC) - timedelta(days=settings.history_ttl_days)
    cutoff_ms = int(cutoff_dt.timestamp() * 1000)
    history_root = get_rtdb_ref("/history")
    all_trips = history_root.get()
    if not isinstance(all_trips, dict):
        return
    for trip_id, points in all_trips.items():
        if not isinstance(points, dict):
            continue
        timestamps = [int(p.get("ts") or 0) for p in points.values() if isinstance(p, dict)]
        if timestamps and max(timestamps) < cutoff_ms:
            get_rtdb_ref(f"/history/{trip_id}").delete()
            logger.info("history_ttl_purged", trip_id=trip_id)


def start_background_workers() -> None:
    """Start APScheduler background jobs if enabled."""
    global _scheduler
    settings = get_settings()
    if not settings.enable_background_workers or _scheduler is not None:
        return
    _scheduler = AsyncIOScheduler()
    _scheduler.add_job(monitor_live_buses_job, "interval", seconds=30, id="monitor_live_buses")
    _scheduler.add_job(
        generate_daily_scheduled_trips_job,
        "interval",
        minutes=60,
        id="daily_scheduled_trips",
    )
    _scheduler.add_job(cleanup_old_history_job, "interval", hours=24, id="cleanup_history")
    _scheduler.start()
    logger.info("background_workers_started")


def stop_background_workers() -> None:
    """Shut down APScheduler cleanly."""
    global _scheduler
    if _scheduler is not None:
        _scheduler.shutdown(wait=False)
        _scheduler = None
        logger.info("background_workers_stopped")