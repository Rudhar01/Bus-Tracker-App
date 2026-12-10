from __future__ import annotations

import math
from typing import Literal

import httpx
import polyline as poly

from app.core.config import get_settings
from app.core.logging import get_logger

logger = get_logger(__name__)

_BASE32 = "0123456789bcdefghjkmnpqrstuvwxyz"


def encode_geohash(lat: float, lng: float, precision: int = 8) -> str:
    """Encode latitude/longitude into a base32 geohash string."""
    lat_interval = [-90.0, 90.0]
    lng_interval = [-180.0, 180.0]
    geohash_chars: list[str] = []
    bits = [16, 8, 4, 2, 1]
    bit = 0
    ch = 0
    even = True

    while len(geohash_chars) < precision:
        if even:
            mid = (lng_interval[0] + lng_interval[1]) / 2.0
            if lng >= mid:
                ch |= bits[bit]
                lng_interval[0] = mid
            else:
                lng_interval[1] = mid
        else:
            mid = (lat_interval[0] + lat_interval[1]) / 2.0
            if lat >= mid:
                ch |= bits[bit]
                lat_interval[0] = mid
            else:
                lat_interval[1] = mid

        even = not even
        if bit < 4:
            bit += 1
        else:
            geohash_chars.append(_BASE32[ch])
            bit = 0
            ch = 0
    return "".join(geohash_chars)


def haversine_meters(lat1: float, lng1: float, lat2: float, lng2: float) -> float:
    """Calculate great-circle distance between two coordinates in meters."""
    earth_radius = 6_371_000.0
    phi1 = math.radians(lat1)
    phi2 = math.radians(lat2)
    d_phi = math.radians(lat2 - lat1)
    d_lambda = math.radians(lng2 - lng1)

    a = (
        math.sin(d_phi / 2.0) ** 2
        + math.cos(phi1) * math.cos(phi2) * math.sin(d_lambda / 2.0) ** 2
    )
    c = 2.0 * math.atan2(math.sqrt(a), math.sqrt(1.0 - a))
    return earth_radius * c


def total_path_meters(coords: list[tuple[float, float]]) -> float:
    """Compute cumulative haversine distance in meters along a sequence of (lat, lng)."""
    if len(coords) < 2:
        return 0.0
    return sum(
        haversine_meters(coords[i][0], coords[i][1], coords[i + 1][0], coords[i + 1][1])
        for i in range(len(coords) - 1)
    )


async def build_route_polyline(
    stops_coords: list[tuple[float, float]],
) -> tuple[str, float, float, Literal["osrm", "fallback"], list[tuple[float, float]]]:
    """Compute road-following polyline, distance (m), and duration (s) via OSRM with fallback."""
    if len(stops_coords) < 2:
        encoded = poly.encode(stops_coords) if stops_coords else ""
        return encoded, 0.0, 0.0, "fallback", stops_coords

    settings = get_settings()
    coord_str = ";".join(f"{lng:.6f},{lat:.6f}" for lat, lng in stops_coords)
    url = f"{settings.osrm_base_url.rstrip('/')}/route/v1/driving/{coord_str}"
    params = {"overview": "full", "geometries": "polyline"}

    try:
        async with httpx.AsyncClient(timeout=10.0) as client:
            resp = await client.get(url, params=params)
            resp.raise_for_status()
            payload = resp.json()

        routes = payload.get("routes") or []
        if payload.get("code") == "Ok" and routes:
            best = routes[0]
            encoded_poly = str(best["geometry"])
            distance_m = float(best.get("distance") or 0.0)
            duration_s = float(best.get("duration") or 0.0)
            decoded = [(float(lat), float(lng)) for lat, lng in poly.decode(encoded_poly)]
            return encoded_poly, distance_m, duration_s, "osrm", decoded
    except Exception as exc:  # noqa: BLE001
        logger.warning("osrm_polyline_fallback", error=str(exc))

    # Straight-line fallback using configured average urban bus speed.
    dist_m = total_path_meters(stops_coords)
    avg_speed_mps = max(settings.default_avg_speed_kmh, 5.0) * 1000.0 / 3600.0
    duration_s = dist_m / avg_speed_mps
    encoded_fallback = poly.encode(stops_coords)
    return encoded_fallback, round(dist_m, 2), round(duration_s, 1), "fallback", stops_coords
