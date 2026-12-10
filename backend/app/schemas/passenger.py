from __future__ import annotations

from typing import Literal

from pydantic import BaseModel, Field

from app.schemas.transit import RouteOut, StopOut


class EtaResponse(BaseModel):
    bus_id: str
    stop_id: str
    seconds: int
    minutes: int
    distance_meters: float
    speed_kmh: float
    confidence: Literal["high", "medium", "low"]


class ArrivingBusPreview(BaseModel):
    bus_id: str
    bus_code: str
    route_id: str
    route_code: str
    route_name: str
    eta_seconds: int
    eta_minutes: int
    status: str


class NearbyStopOut(BaseModel):
    stop: StopOut
    distance_meters: float
    arriving_buses: list[ArrivingBusPreview] = Field(default_factory=list)


class SearchResultsOut(BaseModel):
    routes: list[RouteOut] = Field(default_factory=list)
    stops: list[StopOut] = Field(default_factory=list)


class SubscriptionCreate(BaseModel):
    route_id: str = Field(min_length=1)
    stop_id: str = Field(min_length=1)
    minutes_before: int = Field(ge=1, le=60, default=5)


class SubscriptionOut(BaseModel):
    id: str
    user_id: str
    route_id: str
    stop_id: str
    minutes_before: int
    active: bool = True


class FeedbackCreate(BaseModel):
    message: str = Field(min_length=4, max_length=1000)
    category: Literal["bug", "route", "driver", "general"] = "general"


class FeedbackOut(BaseModel):
    id: str
    user_id: str
    message: str
    category: str = "general"
    created_at: str
    resolved: bool = False
