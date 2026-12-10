from __future__ import annotations

from fastapi import APIRouter

from app.core.config import get_settings
from app.core.firebase import is_firebase_ready
from app.schemas.common import HealthResponse

router = APIRouter(tags=["Health"])


@router.get("/health", response_model=HealthResponse, summary="Backend health check")
async def health_check() -> HealthResponse:
    """Return service status and Firebase Admin SDK readiness."""
    settings = get_settings()
    return HealthResponse(
        status="ok",
        environment=settings.app_env,
        firebase_ready=is_firebase_ready(),
    )
