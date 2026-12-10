from __future__ import annotations

from datetime import datetime
from typing import Literal

from pydantic import BaseModel, Field


class FavoritesSchema(BaseModel):
    """User's favorite route and stop IDs."""

    routes: list[str] = Field(default_factory=list)
    stops: list[str] = Field(default_factory=list)


class UserBootstrapRequest(BaseModel):
    """Payload for POST /api/v1/users/bootstrap."""

    name: str = Field(default="", max_length=120)
    language: Literal["en", "hi", "pa"] = "en"


class UserUpdateRequest(BaseModel):
    """Payload for PUT /api/v1/users/me (role cannot be updated by client)."""

    name: str | None = Field(default=None, min_length=1, max_length=120)
    phone: str | None = Field(default=None, max_length=32)
    language: Literal["en", "hi", "pa"] | None = None
    favorites: FavoritesSchema | None = None


class FcmTokenRequest(BaseModel):
    """Payload for registering an FCM device token."""

    token: str = Field(min_length=10, max_length=512)


class UserProfileResponse(BaseModel):
    """User profile returned by bootstrap and /users/me endpoints."""

    uid: str
    name: str
    phone: str | None = None
    email: str | None = None
    role: Literal["passenger", "driver", "admin"] = "passenger"
    fcm_tokens: list[str] = Field(default_factory=list)
    favorites: FavoritesSchema = Field(default_factory=FavoritesSchema)
    language: Literal["en", "hi", "pa"] = "en"
    tenant_id: str = "default"
    created_at: datetime | str | None = None
