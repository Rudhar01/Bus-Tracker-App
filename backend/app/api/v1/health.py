from __future__ import annotations

from typing import Any

from fastapi import APIRouter, Response

from app.core.config import get_settings
from app.core.firebase import is_firebase_ready
from app.schemas.common import HealthResponse
from app.services.demo_simulator import (
    get_demo_simulator_status,
    mark_demo_simulator_activity,
)

router = APIRouter(tags=["Health"])


@router.api_route(
    "/health",
    methods=["GET", "HEAD"],
    response_model=HealthResponse,
    summary="Backend health check",
)
async def health_check(response: Response) -> HealthResponse:
    """Return service status and Firebase Admin SDK readiness."""
    response.headers["Cache-Control"] = "no-store"
    settings = get_settings()
    return HealthResponse(
        status="ok",
        environment=settings.app_env,
        firebase_ready=is_firebase_ready(),
    )


@router.get(
    "/simulator/status",
    summary="In-process demo simulator status",
)
async def simulator_status(response: Response) -> dict[str, Any]:
    """Report whether the on-demand demo bus simulator is enabled, active, or parked."""
    response.headers["Cache-Control"] = "no-store"
    return get_demo_simulator_status()


@router.post(
    "/simulator/wake",
    summary="Wake the on-demand demo simulator",
)
async def simulator_wake() -> dict[str, Any]:
    """Wake the in-process demo simulator for a fresh idle window."""
    mark_demo_simulator_activity()
    return get_demo_simulator_status()