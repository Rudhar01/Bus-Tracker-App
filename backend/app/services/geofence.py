from __future__ import annotations

from dataclasses import dataclass

from app.services.routing import haversine_meters


@dataclass(frozen=True)
class StopGeofence:
    stop_id: str
    name: str
    lat: float
    lng: float
    radius_meters: float = 50.0


def evaluate_stop_arrival(
    lat: float,
    lng: float,
    ordered_stops: list[StopGeofence],
    arrived_stop_ids: set[str],
    default_radius_meters: float = 50.0,
) -> StopGeofence | None:
    """Return the first unvisited stop on the route whose geofence contains (lat, lng)."""
    for stop in ordered_stops:
        if stop.stop_id in arrived_stop_ids:
            continue
        radius = stop.radius_meters if stop.radius_meters > 0 else default_radius_meters
        if haversine_meters(lat, lng, stop.lat, stop.lng) <= radius:
            return stop
    return None


def find_next_unvisited_stop(
    ordered_stops: list[StopGeofence],
    arrived_stop_ids: set[str],
) -> StopGeofence | None:
    """Return the next stop in route order that has not yet been visited."""
    for stop in ordered_stops:
        if stop.stop_id not in arrived_stop_ids:
            return stop
    return None
