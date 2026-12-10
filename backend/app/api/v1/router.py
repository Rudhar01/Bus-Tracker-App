from __future__ import annotations

from fastapi import APIRouter

from app.api.v1 import (
    admin_analytics,
    admin_master,
    health,
    passenger,
    trips,
    users,
    ws,
)

api_router = APIRouter(prefix="/api/v1")
api_router.include_router(health.router)
api_router.include_router(users.router)
api_router.include_router(admin_master.router)
api_router.include_router(trips.router)
api_router.include_router(passenger.router)
api_router.include_router(ws.router)
api_router.include_router(admin_analytics.router)
