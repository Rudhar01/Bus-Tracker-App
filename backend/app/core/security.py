from __future__ import annotations

from enum import StrEnum
from typing import Annotated, Any

from fastapi import Depends, HTTPException, Request, status
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer
from pydantic import BaseModel, Field

from app.core.firebase import get_auth_client, is_firebase_ready
from app.core.logging import get_logger

logger = get_logger(__name__)

bearer_scheme = HTTPBearer(auto_error=False)


class UserRole(StrEnum):
    """Supported application roles enforced via Firebase custom claims."""

    PASSENGER = "passenger"
    DRIVER = "driver"
    ADMIN = "admin"


class AuthenticatedUser(BaseModel):
    """Verified identity extracted from a Firebase ID token."""

    uid: str
    email: str | None = None
    phone_number: str | None = None
    role: UserRole = UserRole.PASSENGER
    assigned_bus_id: str | None = None
    tenant_id: str = "default"
    claims: dict[str, Any] = Field(default_factory=dict)


def verify_firebase_token(token: str) -> AuthenticatedUser:
    """Verify a Firebase ID token string and map claims to AuthenticatedUser."""
    if not is_firebase_ready():
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail="Authentication service unavailable: Firebase credentials not configured.",
        )
    try:
        auth_client = get_auth_client()
        decoded: dict[str, Any] = auth_client.verify_id_token(token, check_revoked=False)
    except Exception as exc:
        logger.warning("firebase_token_invalid", error=str(exc))
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid or expired authentication token.",
            headers={"WWW-Authenticate": "Bearer"},
        ) from exc

    raw_role = str(decoded.get("role", UserRole.PASSENGER.value)).lower()
    try:
        role = UserRole(raw_role)
    except ValueError:
        role = UserRole.PASSENGER

    return AuthenticatedUser(
        uid=str(decoded["uid"]),
        email=decoded.get("email"),
        phone_number=decoded.get("phone_number"),
        role=role,
        assigned_bus_id=decoded.get("assignedBusId"),
        tenant_id=str(decoded.get("tenantId", "default")),
        claims=decoded,
    )


async def get_current_user(
    request: Request,
    credentials: Annotated[HTTPAuthorizationCredentials | None, Depends(bearer_scheme)],
) -> AuthenticatedUser:
    """FastAPI dependency that verifies Bearer Firebase ID token on protected routes."""
    if credentials is None or not credentials.credentials:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Missing authentication credentials.",
            headers={"WWW-Authenticate": "Bearer"},
        )
    user = verify_firebase_token(credentials.credentials)
    request.state.user_uid = user.uid
    request.state.user_role = user.role.value
    return user


def require_roles(*allowed_roles: UserRole):
    """Dependency factory enforcing that the authenticated user holds one of allowed_roles."""

    async def _guard(
        user: Annotated[AuthenticatedUser, Depends(get_current_user)],
    ) -> AuthenticatedUser:
        if user.role not in allowed_roles:
            logger.warning(
                "role_access_denied",
                uid=user.uid,
                user_role=user.role.value,
                required=[r.value for r in allowed_roles],
            )
            raise HTTPException(
                status_code=status.HTTP_403_FORBIDDEN,
                detail="Insufficient permissions for this operation.",
            )
        return user

    return _guard
