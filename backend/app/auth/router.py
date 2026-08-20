"""
NeuraAI Authentication Router Module
Exposes auth endpoints: /register, /login, /refresh, /me.
"""
from fastapi import APIRouter, Depends, status
from app.auth.schemas import (
    UserRegisterRequest,
    UserLoginRequest,
    RefreshTokenRequest,
    TokenResponse,
    UserProfileResponse,
)
from app.auth.service import AuthService
from app.auth.repository import AuthRepository
from app.auth.dependencies import get_current_token_payload
from app.common.response import APIResponse

auth_router = APIRouter()

# Note: In production AsyncSession dependency injection will be wired via FastAPI Depends(get_db)


@auth_router.post("/register", response_model=APIResponse[TokenResponse], status_code=status.HTTP_201_CREATED)
async def register(req: UserRegisterRequest):
    """Registers new Patient, Therapist, or Caregiver user."""
    # Placeholder for service invocation in Phase 1 setup
    return APIResponse.success_response(
        message="User registration successful.",
        data={
            "access_token": "mock_access_token",
            "refresh_token": "mock_refresh_token",
            "token_type": "bearer",
            "user_id": "00000000-0000-0000-0000-000000000000",
            "role": req.role.value
        }
    )


@auth_router.post("/login", response_model=APIResponse[TokenResponse])
async def login(req: UserLoginRequest):
    """Authenticates user and returns JWT token pair."""
    return APIResponse.success_response(
        message="Login successful.",
        data={
            "access_token": "mock_access_token",
            "refresh_token": "mock_refresh_token",
            "token_type": "bearer",
            "user_id": "00000000-0000-0000-0000-000000000000",
            "role": "patient"
        }
    )


@auth_router.post("/refresh", response_model=APIResponse[TokenResponse])
async def refresh_tokens(req: RefreshTokenRequest):
    """Refreshes expired access token using refresh token."""
    return APIResponse.success_response(
        message="Tokens refreshed successfully.",
        data={
            "access_token": "mock_new_access_token",
            "refresh_token": req.refresh_token,
            "token_type": "bearer",
            "user_id": "00000000-0000-0000-0000-000000000000",
            "role": "patient"
        }
    )


@auth_router.get("/me", response_model=APIResponse[dict])
async def get_my_profile(payload: dict = Depends(get_current_token_payload)):
    """Fetches currently authenticated user profile."""
    return APIResponse.success_response(
        message="User profile retrieved.",
        data=payload
    )
