from __future__ import annotations

from typing import Literal

from pydantic import BaseModel, EmailStr, Field

BusStatus = Literal["active", "maintenance", "inactive"]


class BusCreate(BaseModel):
    plate_number: str = Field(min_length=2, max_length=32)
    bus_code: str = Field(min_length=1, max_length=16)
    capacity: int = Field(ge=5, le=150, default=45)
    model: str = Field(min_length=1, max_length=80, default="Standard Transit")
    image_url: str | None = Field(default=None, max_length=512)
    status: BusStatus = "active"
    assigned_driver_id: str | None = None
    current_route_id: str | None = None


class BusUpdate(BaseModel):
    plate_number: str | None = Field(default=None, min_length=2, max_length=32)
    bus_code: str | None = Field(default=None, min_length=1, max_length=16)
    capacity: int | None = Field(default=None, ge=5, le=150)
    model: str | None = Field(default=None, min_length=1, max_length=80)
    image_url: str | None = Field(default=None, max_length=512)
    status: BusStatus | None = None
    assigned_driver_id: str | None = None
    current_route_id: str | None = None


class BusOut(BaseModel):
    id: str
    plate_number: str
    bus_code: str
    capacity: int
    model: str
    image_url: str | None = None
    status: BusStatus = "active"
    assigned_driver_id: str | None = None
    current_route_id: str | None = None
    tenant_id: str = "default"


class DriverCreate(BaseModel):
    name: str = Field(min_length=2, max_length=120)
    email: EmailStr
    password: str = Field(min_length=6, max_length=128)
    phone: str = Field(min_length=6, max_length=32)
    license_no: str = Field(min_length=3, max_length=40)
    assigned_bus_id: str | None = None
    is_active: bool = True


class DriverUpdate(BaseModel):
    name: str | None = Field(default=None, min_length=2, max_length=120)
    phone: str | None = Field(default=None, min_length=6, max_length=32)
    license_no: str | None = Field(default=None, min_length=3, max_length=40)
    assigned_bus_id: str | None = None
    is_active: bool | None = None


class DriverOut(BaseModel):
    id: str
    user_id: str
    name: str
    email: str | None = None
    phone: str | None = None
    license_no: str
    assigned_bus_id: str | None = None
    is_active: bool = True
    tenant_id: str = "default"


class StopCreate(BaseModel):
    name: str = Field(min_length=2, max_length=120)
    lat: float = Field(ge=-90.0, le=90.0)
    lng: float = Field(ge=-180.0, le=180.0)
    radius_meters: float = Field(ge=15.0, le=500.0, default=50.0)


class StopUpdate(BaseModel):
    name: str | None = Field(default=None, min_length=2, max_length=120)
    lat: float | None = Field(default=None, ge=-90.0, le=90.0)
    lng: float | None = Field(default=None, ge=-180.0, le=180.0)
    radius_meters: float | None = Field(default=None, ge=15.0, le=500.0)


class StopOut(BaseModel):
    id: str
    name: str
    lat: float
    lng: float
    geohash: str
    radius_meters: float = 50.0
    tenant_id: str = "default"


class RouteCreate(BaseModel):
    name: str = Field(min_length=2, max_length=120)
    code: str = Field(min_length=1, max_length=24, default="R1")
    color: str = Field(pattern=r"^#[0-9A-Fa-f]{6}$", default="#1D4ED8")
    stop_ids: list[str] = Field(default_factory=list)
    polyline: str = ""
    distance_meters: float = Field(ge=0.0, default=0.0)
    is_active: bool = True


class RouteUpdate(BaseModel):
    name: str | None = Field(default=None, min_length=2, max_length=120)
    code: str | None = Field(default=None, min_length=1, max_length=24)
    color: str | None = Field(default=None, pattern=r"^#[0-9A-Fa-f]{6}$")
    stop_ids: list[str] | None = None
    polyline: str | None = None
    distance_meters: float | None = Field(default=None, ge=0.0)
    is_active: bool | None = None


class RouteOut(BaseModel):
    id: str
    name: str
    code: str = "R1"
    color: str = "#1D4ED8"
    stop_ids: list[str] = Field(default_factory=list)
    polyline: str = ""
    distance_meters: float = 0.0
    is_active: bool = True
    tenant_id: str = "default"


class ScheduleCreate(BaseModel):
    route_id: str = Field(min_length=1)
    bus_id: str = Field(min_length=1)
    driver_id: str = Field(min_length=1)
    days_of_week: list[int] = Field(min_length=1, max_length=7)
    start_time: str = Field(pattern=r"^\d{2}:\d{2}$")
    end_time: str = Field(pattern=r"^\d{2}:\d{2}$")
    is_active: bool = True


class ScheduleUpdate(BaseModel):
    route_id: str | None = None
    bus_id: str | None = None
    driver_id: str | None = None
    days_of_week: list[int] | None = None
    start_time: str | None = Field(default=None, pattern=r"^\d{2}:\d{2}$")
    end_time: str | None = Field(default=None, pattern=r"^\d{2}:\d{2}$")
    is_active: bool | None = None


class ScheduleOut(BaseModel):
    id: str
    route_id: str
    bus_id: str
    driver_id: str
    days_of_week: list[int] = Field(default_factory=list)
    start_time: str
    end_time: str
    is_active: bool = True
    tenant_id: str = "default"


class BuildPolylineResult(BaseModel):
    route_id: str
    polyline: str
    distance_meters: float
    duration_seconds: float
    source: Literal["osrm", "fallback"]
    coordinates: list[tuple[float, float]]
