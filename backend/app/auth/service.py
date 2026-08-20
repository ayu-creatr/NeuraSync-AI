"""
NeuraAI Authentication Service Module
Contains business logic for registration, authentication, JWT generation, and profile fetching.
"""
from typing import Tuple
from app.auth.models import User, UserRole
from app.auth.repository import AuthRepository
from app.auth.schemas import UserRegisterRequest, UserLoginRequest, TokenResponse, UserProfileResponse
from app.core.security import hash_password, verify_password, create_access_token, create_refresh_token, decode_token
from app.core.exceptions import NeuraException, UnauthorizedException, ForbiddenException
from fastapi import status


class AuthService:
    def __init__(self, repo: AuthRepository):
        self.repo = repo

    async def register_user(self, req: UserRegisterRequest) -> TokenResponse:
        existing_user = await self.repo.get_by_email(req.email)
        if existing_user:
            raise NeuraException(
                message="User with this email already exists.",
                status_code=status.HTTP_400_BAD_REQUEST
            )

        hashed_pwd = hash_password(req.password)
        user = await self.repo.create_user(
            email=req.email,
            password_hash=hashed_pwd,
            role=req.role,
            full_name=req.full_name,
            hospital=req.hospital,
            relationship_to_patient=req.relationship_to_patient,
            diagnosis=req.diagnosis,
            affected_arm=req.affected_arm,
        )

        access_token = create_access_token(subject=user.id, role=user.role.value)
        refresh_token = create_refresh_token(subject=user.id)
        await self.repo.update_refresh_token(str(user.id), refresh_token)

        return TokenResponse(
            access_token=access_token,
            refresh_token=refresh_token,
            user_id=user.id,
            role=user.role
        )

    async def authenticate_user(self, req: UserLoginRequest) -> TokenResponse:
        user = await self.repo.get_by_email(req.email)
        if not user or not verify_password(req.password, user.password_hash):
            raise UnauthorizedException(message="Invalid email or password.")

        if not user.is_active:
            raise ForbiddenException(message="User account is deactivated.")

        access_token = create_access_token(subject=user.id, role=user.role.value)
        refresh_token = create_refresh_token(subject=user.id)
        await self.repo.update_refresh_token(str(user.id), refresh_token)

        return TokenResponse(
            access_token=access_token,
            refresh_token=refresh_token,
            user_id=user.id,
            role=user.role
        )

    async def refresh_tokens(self, refresh_token_str: str) -> TokenResponse:
        payload = decode_token(refresh_token_str)
        if payload.get("type") != "refresh":
            raise UnauthorizedException(message="Invalid token type.")

        user_id = payload.get("sub")
        user = await self.repo.get_by_id(user_id)
        if not user or user.refresh_token != refresh_token_str:
            raise UnauthorizedException(message="Invalid refresh token.")

        access_token = create_access_token(subject=user.id, role=user.role.value)
        new_refresh_token = create_refresh_token(subject=user.id)
        await self.repo.update_refresh_token(str(user.id), new_refresh_token)

        return TokenResponse(
            access_token=access_token,
            refresh_token=new_refresh_token,
            user_id=user.id,
            role=user.role
        )

    async def get_user_profile(self, user_id: str) -> UserProfileResponse:
        user = await self.repo.get_by_id(user_id)
        if not user:
            raise UnauthorizedException(message="User not found.")

        full_name = ""
        if user.role == UserRole.PATIENT and user.patient_profile:
            full_name = user.patient_profile.full_name
        elif user.role == UserRole.THERAPIST and user.therapist_profile:
            full_name = user.therapist_profile.full_name
        elif user.role == UserRole.CAREGIVER and user.caregiver_profile:
            full_name = user.caregiver_profile.full_name

        return UserProfileResponse(
            id=user.id,
            email=user.email,
            role=user.role,
            is_active=user.is_active,
            full_name=full_name,
            created_at=user.created_at
        )
