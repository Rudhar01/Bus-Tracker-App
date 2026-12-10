from __future__ import annotations

from typing import Literal

from pydantic import BaseModel, Field

TripStatus = Literal["scheduled", "running", "completed", "cancelled"]
OccupancyLevel = Literal["low", "medium", "high", "full"]


class StopArrivalSchema(BaseModel):
    stop_id: str
    arrived_at: str
    delay_seconds: int = 0


class TripStartRequest(BaseModel):
    schedule_id: str | None = None
    bus_id: str = Field(min_length=1)
    route_id: str = Field(min_length=1)
    lat: float | None = Field(default=None, ge=-90.0, le=90.0)
    lng: float | None = Field(default=None, ge=-180.0, le=180.0)


class TripEndRequest(BaseModel):
    status: Literal["completed", "cancelled"] = "completed"
    reason: str | None = Field(default=None, max_length=250)


class ArriveStopRequest(BaseModel):
    stop_id: str = Field(min_length=1)
    delay_seconds: int = 0
    manual_override: bool = False


class TripIssueRequest(BaseModel):
    type: Literal["delay", "breakdown"] = "delay"
    category: Literal["traffic", "breakdown", "accident", "other"] = "traffic"
    delay_minutes: int = Field(ge=0, le=240, default=10)
    message: str = Field(min_length=3, max_length=300)


class TripSosRequest(BaseModel):
    lat: float = Field(ge=-90.0, le=90.0)
    lng: float = Field(ge=-180.0, le=180.0)
    message: str = Field(default="Driver triggered SOS emergency alert.", max_length=300)


class TelemetryPoint(BaseModel):
    lat: float = Field(ge=-90.0, le=90.0)
    lng: float = Field(ge=-180.0, le=180.0)
    speed: float = Field(ge=0.0, default=0.0)
    heading: float = Field(ge=0.0, le=360.0, default=0.0)
    accuracy: float = Field(ge=0.0, default=10.0)
    occupancy: OccupancyLevel = "low"
    ts: int = Field(ge=0)


class TelemetryBatchRequest(BaseModel):
    points: list[TelemetryPoint] = Field(min_length=1, max_length=500)


class TripOut(BaseModel):
    id: str
    schedule_id: str | None = None
    bus_id: str
    driver_id: str
    route_id: str
    status: TripStatus
    started_at: str | None = None
    ended_at: str | None = None
    stop_arrivals: list[StopArrivalSchema] = Field(default_factory=list)
    delay_minutes: int = 0
    tenant_id: str = "default"


class AlertOut(BaseModel):
    id: str
    type: Literal["delay", "breakdown", "sos", "announcement", "offline"]
    trip_id: str | None = None
    bus_id: str | None = None
    route_id: str | None = None
    message: str
    created_at: str
    resolved: bool = False
    lat: float | None = None
    lng: float | None = None
