"""
NeuraAI Authentication Schemas Module
Defines Pydantic request & response validation DTOs.
"""
import uuid
from datetime import date, datetime
from typing import Optional
from pydantic import BaseModel, EmailStr, Field
from app.auth.models import UserRole, Gender, AffectedArm


class UserRegisterRequest(BaseModel):
    email: EmailStr
    password: str = Field(..., min_length=8)
    role: UserRole
    full_name: str = Field(..., min_length=2)
    # Role-specific fields
    hospital: Optional[str] = None  # Therapist
    relationship_to_patient: Optional[str] = None  # Caregiver
    diagnosis: Optional[str] = None  # Patient
    affected_arm: Optional[AffectedArm] = None  # Patient


class UserLoginRequest(BaseModel):
    email: EmailStr
    password: str


class RefreshTokenRequest(BaseModel):
    refresh_token: str


class TokenResponse(BaseModel):
    access_token: str
    refresh_token: str
    token_type: str = "bearer"
    user_id: uuid.UUID
    role: UserRole


class UserProfileResponse(BaseModel):
    id: uuid.UUID
    email: EmailStr
    role: UserRole
    is_active: bool
    full_name: str
    created_at: datetime

    class Config:
        from_attributes = True
