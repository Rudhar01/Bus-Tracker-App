from __future__ import annotations

from fastapi import APIRouter, Response

from app.core.config import get_settings
from app.core.firebase import is_firebase_ready
from app.schemas.common import HealthResponse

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