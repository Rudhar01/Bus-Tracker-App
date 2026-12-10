"""Driver-location SIMULATOR script for BusTrack.

Smoothly advances seeded buses along their route polylines, computes heading,
writes live telemetry to RTDB `/live/{busId}` and `/history/{tripId}`, and
triggers stop arrival checks so you can test passenger tracking, ETAs, and alerts
without a physical phone.
"""

from __future__ import annotations

import argparse
import asyncio
import math
import sys
from datetime import UTC, datetime
from pathlib import Path

import polyline as poly

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

from app.core.config import get_settings
from app.core.firebase import get_firestore_client, get_rtdb_ref, init_firebase
from app.services.geofence import StopGeofence, evaluate_stop_arrival, find_next_unvisited_stop


def bearing_degrees(lat1: float, lng1: float, lat2: float, lng2: float) -> float:
    phi1 = math.radians(lat1)
    phi2 = math.radians(lat2)
    d_lambda = math.radians(lng2 - lng1)
    y = math.sin(d_lambda) * math.cos(phi2)
    x = math.cos(phi1) * math.sin(phi2) - math.sin(phi1) * math.cos(phi2) * math.cos(d_lambda)
    return (math.degrees(math.atan2(y, x)) + 360.0) % 360.0


def densify_path(
    coords: list[tuple[float, float]],
    steps_per_segment: int = 8,
) -> list[tuple[float, float]]:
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


async def run_simulator(interval_seconds: float, max_ticks: int | None) -> None:
    settings = get_settings()
    if not init_firebase(settings):
        raise SystemExit("Place service-account.json in backend/ before running simulator.")

    db = get_firestore_client()
    stops_map = {s.id: (s.to_dict() or {}) for s in db.collection("stops").stream()}
    routes_map = {r.id: (r.to_dict() or {}) for r in db.collection("routes").stream()}
    buses = [
        (b.id, b.to_dict() or {})
        for b in db.collection("buses").stream()
        if (b.to_dict() or {}).get("status") == "active"
    ]

    if not buses:
        raise SystemExit("No active buses found. Run `python scripts/seed.py` first.")

    sim_state: list[dict[str, object]] = []
    for idx, (bus_id, bdata) in enumerate(buses):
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

        trip_ref = db.collection("trips").document()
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
                "tenantId": "default",
            }
        )

        sim_state.append(
            {
                "bus_id": bus_id,
                "bus_code": bdata.get("busCode", bus_id),
                "route_id": route_id,
                "trip_id": trip_ref.id,
                "path": path,
                "cursor": (idx * 7) % len(path),
                "stops": ordered_stops,
                "visited": set(),
                "status": "delayed" if idx % 3 == 2 else "running",
                "occupancy": "medium" if idx % 2 == 0 else "low",
            }
        )

    print(f"Simulating {len(sim_state)} active buses every {interval_seconds}s. Ctrl+C to stop.")
    tick = 0
    while max_ticks is None or tick < max_ticks:
        now_ms = int(datetime.now(UTC).timestamp() * 1000)
        for st in sim_state:
            path = st["path"]  # type: ignore[assignment]
            cursor = int(st["cursor"])  # type: ignore[arg-type]
            next_cursor = (cursor + 1) % len(path)
            if next_cursor == 0:
                st["visited"] = set()

            lat1, lng1 = path[cursor]
            lat2, lng2 = path[next_cursor]
            heading = bearing_degrees(lat1, lng1, lat2, lng2)
            st["cursor"] = next_cursor

            bus_id = str(st["bus_id"])
            trip_id = str(st["trip_id"])
            stops = st["stops"]  # type: ignore[assignment]
            visited = st["visited"]  # type: ignore[assignment]

            hit = evaluate_stop_arrival(lat2, lng2, stops, visited)
            if hit is not None:
                visited.add(hit.stop_id)
                print(f"  [Geofence] Bus {st['bus_code']} arrived at {hit.name}")

            next_stop = find_next_unvisited_stop(stops, visited)
            get_rtdb_ref(f"/live/{bus_id}").set(
                {
                    "lat": lat2,
                    "lng": lng2,
                    "speed": 9.2,
                    "heading": round(heading, 1),
                    "accuracy": 6.0,
                    "tripId": trip_id,
                    "routeId": st["route_id"],
                    "nextStopId": next_stop.stop_id if next_stop else None,
                    "occupancy": st["occupancy"],
                    "status": st["status"],
                    "ts": now_ms,
                }
            )
            get_rtdb_ref(f"/history/{trip_id}").push(
                {
                    "lat": lat2,
                    "lng": lng2,
                    "speed": 9.2,
                    "heading": round(heading, 1),
                    "ts": now_ms,
                }
            )

        tick += 1
        await asyncio.sleep(interval_seconds)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description="BusTrack Live GPS Simulator")
    parser.add_argument("--interval", type=float, default=2.5)
    parser.add_argument("--ticks", type=int, default=None)
    args = parser.parse_args()
    asyncio.run(run_simulator(args.interval, args.ticks))
