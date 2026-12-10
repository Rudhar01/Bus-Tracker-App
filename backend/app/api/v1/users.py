from __future__ import annotations

from datetime import UTC, datetime
from typing import Annotated, Any, Literal, cast

from fastapi import APIRouter, Depends, HTTPException, status

from app.core.firebase import get_auth_client, get_firestore_client
from app.core.security import AuthenticatedUser, get_current_user
from app.schemas.user import (
    FavoritesSchema,
    FcmTokenRequest,
    UserBootstrapRequest,
    UserProfileResponse,
    UserUpdateRequest,
)

router = APIRouter(prefix="/users", tags=["Users"])

RoleLiteral = Literal["passenger", "driver", "admin"]


def _normalize_role(raw: str) -> RoleLiteral:
    if raw == "admin":
        return "admin"
    if raw == "driver":
        return "driver"
    return "passenger"


def _doc_to_profile(uid: str, data: dict[str, Any], role: str) -> UserProfileResponse:
    fav_raw = data.get("favorites") or {}
    lang_raw = str(data.get("language") or "en")
    language: Literal["en", "hi", "pa"] = (
        cast(Literal["en", "hi", "pa"], lang_raw) if lang_raw in ("en", "hi", "pa") else "en"
    )
    return UserProfileResponse(
        uid=uid,
        name=str(data.get("name") or ""),
        phone=data.get("phone"),
        email=data.get("email"),
        role=_normalize_role(role),
        fcm_tokens=list(data.get("fcmTokens") or []),
        favorites=FavoritesSchema(
            routes=list(fav_raw.get("routes") or []),
            stops=list(fav_raw.get("stops") or []),
        ),
        language=language,
        tenant_id=str(data.get("tenantId") or "default"),
        created_at=data.get("createdAt"),
    )


@router.post("/bootstrap", response_model=UserProfileResponse, summary="Bootstrap user profile")
async def bootstrap_user(
    payload: UserBootstrapRequest,
    current_user: Annotated[AuthenticatedUser, Depends(get_current_user)],
) -> UserProfileResponse:
    """Ensure Firestore profile and default custom claim exist for the signed-in Firebase user."""
    db = get_firestore_client()
    auth_client = get_auth_client()

    doc_ref = db.collection("users").document(current_user.uid)
    snap = doc_ref.get()

    role = current_user.role.value
    if not current_user.claims.get("role"):
        auth_client.set_custom_user_claims(
            current_user.uid,
            {
                "role": "passenger",
                "tenantId": current_user.tenant_id,
            },
        )
        role = "passenger"

    if snap.exists:
        data = snap.to_dict() or {}
        if payload.name and not data.get("name"):
            doc_ref.update({"name": payload.name})
            data["name"] = payload.name
        return _doc_to_profile(current_user.uid, data, role)

    now_iso = datetime.now(UTC).isoformat()
    fallback_name = current_user.email or current_user.phone_number or "BusTrack User"
    profile_data: dict[str, Any] = {
        "name": payload.name or fallback_name,
        "phone": current_user.phone_number,
        "email": current_user.email,
        "role": role,
        "fcmTokens": [],
        "favorites": {"routes": [], "stops": []},
        "language": payload.language,
        "tenantId": current_user.tenant_id,
        "createdAt": now_iso,
    }
    doc_ref.set(profile_data)
    return _doc_to_profile(current_user.uid, profile_data, role)


@router.get("/me", response_model=UserProfileResponse, summary="Get current user profile")
async def get_me(
    current_user: Annotated[AuthenticatedUser, Depends(get_current_user)],
) -> UserProfileResponse:
    """Return the authenticated user's profile."""
    db = get_firestore_client()
    snap = db.collection("users").document(current_user.uid).get()
    if not snap.exists:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="User profile not found. Call /users/bootstrap first.",
        )
    return _doc_to_profile(current_user.uid, snap.to_dict() or {}, current_user.role.value)


@router.put("/me", response_model=UserProfileResponse, summary="Update current user profile")
async def update_me(
    payload: UserUpdateRequest,
    current_user: Annotated[AuthenticatedUser, Depends(get_current_user)],
) -> UserProfileResponse:
    """Update editable fields of the authenticated user's profile."""
    db = get_firestore_client()
    doc_ref = db.collection("users").document(current_user.uid)
    snap = doc_ref.get()
    if not snap.exists:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="User profile not found.",
        )

    updates: dict[str, Any] = {}
    if payload.name is not None:
        updates["name"] = payload.name.strip()
    if payload.phone is not None:
        updates["phone"] = payload.phone.strip()
    if payload.language is not None:
        updates["language"] = payload.language
    if payload.favorites is not None:
        updates["favorites"] = payload.favorites.model_dump()

    if updates:
        doc_ref.update(updates)
    updated_snap = doc_ref.get()
    return _doc_to_profile(
        current_user.uid, updated_snap.to_dict() or {}, current_user.role.value
    )


@router.post("/fcm-token", status_code=status.HTTP_204_NO_CONTENT, summary="Register FCM token")
async def register_fcm_token(
    payload: FcmTokenRequest,
    current_user: Annotated[AuthenticatedUser, Depends(get_current_user)],
) -> None:
    """Attach an FCM device token to the current user's profile."""
    db = get_firestore_client()
    doc_ref = db.collection("users").document(current_user.uid)
    snap = doc_ref.get()
    if not snap.exists:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="User profile not found.")
    data = snap.to_dict() or {}
    tokens = list(data.get("fcmTokens") or [])
    if payload.token not in tokens:
        tokens.append(payload.token)
        doc_ref.update({"fcmTokens": tokens[-10:]})
