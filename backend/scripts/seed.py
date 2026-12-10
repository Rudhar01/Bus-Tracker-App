"""Seed script for BusTrack demo environment.

Creates:
- 1 demo admin (`admin@bustrack.app` / `Admin@12345`)
- 2 demo drivers (`driver1@bustrack.app`, `driver2@bustrack.app` / `Driver@12345`)
- 1 demo passenger (`passenger@bustrack.app` / `Passenger@12345`)
- 5 buses (1207, 1208, 2704, 0822, 4511)
- 3 routes with realistic stops and OSRM/fallback road polylines
- Active schedules linking routes, buses, and drivers
"""

from __future__ import annotations

import asyncio
import sys
from datetime import UTC, datetime
from pathlib import Path

# Allow running directly as `python scripts/seed.py` from backend/
sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

from app.core.config import get_settings
from app.core.firebase import get_auth_client, get_firestore_client, init_firebase
from app.services.routing import build_route_polyline, encode_geohash

STOPS_DATA = [
    {"id": "stop-central", "name": "Central Station", "lat": 30.7333, "lng": 76.7794},
    {"id": "stop-market", "name": "Market Square", "lat": 30.7385, "lng": 76.7858},
    {"id": "stop-cityhall", "name": "City Hall", "lat": 30.7438, "lng": 76.7912},
    {"id": "stop-museum", "name": "Museum Quarter", "lat": 30.7489, "lng": 76.7975},
    {"id": "stop-riverside", "name": "Riverside Park", "lat": 30.7536, "lng": 76.8032},
    {"id": "stop-oldtown", "name": "Old Town Gate", "lat": 30.7582, "lng": 76.8089},
    {"id": "stop-harbor", "name": "Harbor Terminal", "lat": 30.7634, "lng": 76.8150},
    {"id": "stop-stadium", "name": "Stadium Hub", "lat": 30.7280, "lng": 76.7705},
    {"id": "stop-campus", "name": "Campus East", "lat": 30.7521, "lng": 76.7680},
    {"id": "stop-sports", "name": "Sports Fields", "lat": 30.7440, "lng": 76.7615},
]

ROUTES_DATA = [
    {
        "id": "route-12",
        "name": "Riverside Express",
        "code": "12",
        "color": "#1D4ED8",
        "stopIds": [
            "stop-harbor",
            "stop-oldtown",
            "stop-riverside",
            "stop-museum",
            "stop-cityhall",
            "stop-market",
            "stop-central",
        ],
    },
    {
        "id": "route-27",
        "name": "Airport Line",
        "code": "27",
        "color": "#0D9488",
        "stopIds": ["stop-stadium", "stop-central", "stop-market", "stop-cityhall"],
    },
    {
        "id": "route-08",
        "name": "University Loop",
        "code": "8",
        "color": "#F59E0B",
        "stopIds": ["stop-sports", "stop-campus", "stop-museum", "stop-central"],
    },
]

BUSES_DATA = [
    {
        "id": "bus-1207",
        "busCode": "1207",
        "plateNumber": "PB-65-BT-1207",
        "capacity": 48,
        "model": "Tata Starbus Electric",
        "status": "active",
        "currentRouteId": "route-12",
    },
    {
        "id": "bus-1208",
        "busCode": "1208",
        "plateNumber": "PB-65-BT-1208",
        "capacity": 48,
        "model": "Tata Starbus Electric",
        "status": "active",
        "currentRouteId": "route-12",
    },
    {
        "id": "bus-2704",
        "busCode": "2704",
        "plateNumber": "PB-65-BT-2704",
        "capacity": 42,
        "model": "Ashok Leyland Metro",
        "status": "active",
        "currentRouteId": "route-27",
    },
    {
        "id": "bus-0822",
        "busCode": "0822",
        "plateNumber": "PB-65-BT-0822",
        "capacity": 36,
        "model": "Eicher Skyline Pro",
        "status": "active",
        "currentRouteId": "route-08",
    },
    {
        "id": "bus-4511",
        "busCode": "4511",
        "plateNumber": "PB-65-BT-4511",
        "capacity": 40,
        "model": "Eicher Skyline Pro",
        "status": "maintenance",
        "currentRouteId": "route-08",
    },
]


def ensure_auth_user(
    email: str,
    password: str,
    name: str,
    phone: str | None,
    role: str,
    assigned_bus_id: str | None = None,
) -> str:
    auth_client = get_auth_client()
    try:
        user = auth_client.get_user_by_email(email)
    except Exception:
        user = auth_client.create_user(
            email=email,
            password=password,
            display_name=name,
            phone_number=phone,
        )

    claims = {"role": role, "tenantId": "default"}
    if assigned_bus_id:
        claims["assignedBusId"] = assigned_bus_id
    auth_client.set_custom_user_claims(user.uid, claims)

    db = get_firestore_client()
    db.collection("users").document(user.uid).set(
        {
            "name": name,
            "phone": phone,
            "email": email,
            "role": role,
            "fcmTokens": [],
            "favorites": {"routes": ["route-12"], "stops": ["stop-museum"]},
            "language": "en",
            "tenantId": "default",
            "createdAt": datetime.now(UTC).isoformat(),
        },
        merge=True,
    )
    return str(user.uid)


async def run_seed() -> None:
    settings = get_settings()
    if not init_firebase(settings):
        raise SystemExit(
            "Firebase credentials missing! Place service-account.json in backend/ first."
        )

    db = get_firestore_client()
    stop_lookup = {s["id"]: s for s in STOPS_DATA}

    print("Seeding stops...")
    for s in STOPS_DATA:
        db.collection("stops").document(s["id"]).set(
            {
                "name": s["name"],
                "lat": s["lat"],
                "lng": s["lng"],
                "geohash": encode_geohash(s["lat"], s["lng"]),
                "radiusMeters": 50.0,
                "tenantId": "default",
            }
        )

    print("Seeding routes & building OSRM polylines...")
    for r in ROUTES_DATA:
        coords = [(stop_lookup[sid]["lat"], stop_lookup[sid]["lng"]) for sid in r["stopIds"]]
        encoded, dist_m, _, source, _ = await build_route_polyline(coords)
        print(f"  Route {r['code']} ({r['name']}): {dist_m:.0f} m via {source}")
        db.collection("routes").document(r["id"]).set(
            {
                "name": r["name"],
                "code": r["code"],
                "color": r["color"],
                "stopIds": r["stopIds"],
                "polyline": encoded,
                "distanceMeters": dist_m,
                "isActive": True,
                "tenantId": "default",
            }
        )

    print("Seeding demo accounts...")
    admin_uid = ensure_auth_user(
        "admin@bustrack.app",
        "Admin@12345",
        "Fleet Admin",
        "+919876500001",
        "admin",
    )
    d1_uid = ensure_auth_user(
        "driver1@bustrack.app",
        "Driver@12345",
        "Harpreet Singh",
        "+919876500011",
        "driver",
        assigned_bus_id="bus-1207",
    )
    d2_uid = ensure_auth_user(
        "driver2@bustrack.app",
        "Driver@12345",
        "Rajesh Kumar",
        "+919876500012",
        "driver",
        assigned_bus_id="bus-2704",
    )
    passenger_uid = ensure_auth_user(
        "passenger@bustrack.app",
        "Passenger@12345",
        "Ananya Sharma",
        "+919876500021",
        "passenger",
    )

    driver_map = {
        "bus-1207": d1_uid,
        "bus-2704": d2_uid,
    }

    print("Seeding buses & drivers...")
    for b in BUSES_DATA:
        db.collection("buses").document(b["id"]).set(
            {
                "busCode": b["busCode"],
                "plateNumber": b["plateNumber"],
                "capacity": b["capacity"],
                "model": b["model"],
                "imageUrl": None,
                "status": b["status"],
                "assignedDriverId": driver_map.get(b["id"]),
                "currentRouteId": b["currentRouteId"],
                "tenantId": "default",
            }
        )

    db.collection("drivers").document(d1_uid).set(
        {
            "userId": d1_uid,
            "name": "Harpreet Singh",
            "email": "driver1@bustrack.app",
            "phone": "+919876500011",
            "licenseNo": "PB-65-2021-88912",
            "assignedBusId": "bus-1207",
            "isActive": True,
            "tenantId": "default",
        }
    )
    db.collection("drivers").document(d2_uid).set(
        {
            "userId": d2_uid,
            "name": "Rajesh Kumar",
            "email": "driver2@bustrack.app",
            "phone": "+919876500012",
            "licenseNo": "PB-65-2020-55109",
            "assignedBusId": "bus-2704",
            "isActive": True,
            "tenantId": "default",
        }
    )

    print("Seeding schedules...")
    schedules = [
        {
            "id": "sched-1",
            "routeId": "route-12",
            "busId": "bus-1207",
            "driverId": d1_uid,
            "daysOfWeek": [1, 2, 3, 4, 5, 6, 7],
            "startTime": "07:30",
            "endTime": "10:30",
            "isActive": True,
        },
        {
            "id": "sched-2",
            "routeId": "route-27",
            "busId": "bus-2704",
            "driverId": d2_uid,
            "daysOfWeek": [1, 2, 3, 4, 5, 6, 7],
            "startTime": "08:00",
            "endTime": "11:00",
            "isActive": True,
        },
    ]
    for sc in schedules:
        db.collection("schedules").document(sc["id"]).set(
            {
                "routeId": sc["routeId"],
                "busId": sc["busId"],
                "driverId": sc["driverId"],
                "daysOfWeek": sc["daysOfWeek"],
                "startTime": sc["startTime"],
                "endTime": sc["endTime"],
                "isActive": sc["isActive"],
                "tenantId": "default",
            }
        )

    print(
        f"Seed complete! Admin={admin_uid}, Driver1={d1_uid}, "
        f"Driver2={d2_uid}, Passenger={passenger_uid}"
    )


if __name__ == "__main__":
    asyncio.run(run_seed())
