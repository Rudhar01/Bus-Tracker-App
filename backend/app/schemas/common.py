from __future__ import annotations

from typing import Any, Generic, TypeVar

from pydantic import BaseModel, Field

T = TypeVar("T")


class ErrorBody(BaseModel):
    """Standardized error payload returned across all API errors."""

    code: str
    message: str
    details: Any = None
    request_id: str | None = None


class ErrorResponse(BaseModel):
    """Top-level error envelope."""

    error: ErrorBody


class HealthResponse(BaseModel):
    """Service health check payload."""

    status: str = "ok"
    environment: str
    firebase_ready: bool
    version: str = "0.1.0"


class PaginatedResponse(BaseModel, Generic[T]):
    """Generic paginated collection response."""

    items: list[T]
    total: int
    limit: int = Field(ge=1)
    offset: int = Field(ge=0)
