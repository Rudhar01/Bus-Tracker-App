from __future__ import annotations

from dataclasses import dataclass
from typing import Literal

from app.services.routing import haversine_meters


@dataclass(frozen=True)
class EtaEstimate:
    seconds: int
    distance_meters: float
    speed_kmh: float
    confidence: Literal["high", "medium", "low"]


def _nearest_vertex_index(
    lat: float,
    lng: float,
    coords: list[tuple[float, float]],
) -> tuple[int, float]:
    best_idx = 0
    best_dist = float("inf")
    for idx, (c_lat, c_lng) in enumerate(coords):
        d = haversine_meters(lat, lng, c_lat, c_lng)
        if d < best_dist:
            best_dist = d
            best_idx = idx
    return best_idx, best_dist


def remaining_polyline_meters(
    bus_lat: float,
    bus_lng: float,
    stop_lat: float,
    stop_lng: float,
    polyline_coords: list[tuple[float, float]],
) -> tuple[float, bool]:
    """Return remaining distance (m) along polyline from bus to stop, and whether polyline used."""
    if len(polyline_coords) < 2:
        return haversine_meters(bus_lat, bus_lng, stop_lat, stop_lng), False

    bus_idx, bus_off_route = _nearest_vertex_index(bus_lat, bus_lng, polyline_coords)
    stop_idx, _ = _nearest_vertex_index(stop_lat, stop_lng, polyline_coords)

    # If bus is far off-route (> 500 m) or stop is behind bus index, fallback to direct distance.
    if bus_off_route > 500.0 or stop_idx < bus_idx:
        return haversine_meters(bus_lat, bus_lng, stop_lat, stop_lng), False

    dist = haversine_meters(
        bus_lat,
        bus_lng,
        polyline_coords[bus_idx][0],
        polyline_coords[bus_idx][1],
    )
    for i in range(bus_idx, stop_idx):
        dist += haversine_meters(
            polyline_coords[i][0],
            polyline_coords[i][1],
            polyline_coords[i + 1][0],
            polyline_coords[i + 1][1],
        )
    dist += haversine_meters(
        polyline_coords[stop_idx][0],
        polyline_coords[stop_idx][1],
        stop_lat,
        stop_lng,
    )
    return dist, True


def compute_eta(
    bus_lat: float,
    bus_lng: float,
    live_speed_mps: float,
    stop_lat: float,
    stop_lng: float,
    polyline_coords: list[tuple[float, float]] | None = None,
    historical_avg_kmh: float = 28.0,
) -> EtaEstimate:
    """Compute ETA in seconds using polyline distance and smoothed live + historical speed."""
    hist_kmh = max(historical_avg_kmh, 8.0)
    hist_mps = hist_kmh * 1000.0 / 3600.0

    used_poly = False
    if polyline_coords and len(polyline_coords) >= 2:
        distance_m, used_poly = remaining_polyline_meters(
            bus_lat, bus_lng, stop_lat, stop_lng, polyline_coords
        )
    else:
        distance_m = haversine_meters(bus_lat, bus_lng, stop_lat, stop_lng)

    # Smooth live speed with historical average; ignore GPS noise < 1.0 m/s.
    if live_speed_mps >= 1.5:
        blended_mps = 0.65 * min(live_speed_mps, 28.0) + 0.35 * hist_mps
        confidence: Literal["high", "medium", "low"] = "high" if used_poly else "medium"
    elif live_speed_mps > 0.2:
        blended_mps = 0.30 * live_speed_mps + 0.70 * hist_mps
        confidence = "medium" if used_poly else "low"
    else:
        blended_mps = hist_mps
        confidence = "medium" if used_poly else "low"

    seconds = max(0, int(round(distance_m / max(blended_mps, 2.0))))
    return EtaEstimate(
        seconds=seconds,
        distance_meters=round(distance_m, 1),
        speed_kmh=round(blended_mps * 3.6, 1),
        confidence=confidence,
    )
