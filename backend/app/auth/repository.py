"""
NeuraAI Authentication Repository Module
Performs database operations for User, Patient, Therapist, and Caregiver entities.
Per folder_structure.md: Repositories are the only files allowed to touch database models.
"""
from typing import Optional, Any
from sqlalchemy.future import select
from sqlalchemy.orm import selectinload
from sqlalchemy.ext.asyncio import AsyncSession
from app.auth.models import User, Patient, Therapist, Caregiver, UserRole


class AuthRepository:
    def __init__(self, db: AsyncSession):
        self.db = db

    async def get_by_email(self, email: str) -> Optional[User]:
        query = select(User).where(User.email == email.lower())
        result = await self.db.execute(query)
        return result.scalars().first()

    async def get_by_id(self, user_id: str) -> Optional[User]:
        query = (
            select(User)
            .options(
                selectinload(User.patient_profile),
                selectinload(User.therapist_profile),
                selectinload(User.caregiver_profile),
            )
            .where(User.id == user_id)
        )
        result = await self.db.execute(query)
        return result.scalars().first()

    async def create_user(
        self,
        email: str,
        password_hash: str,
        role: UserRole,
        full_name: str,
        hospital: Optional[str] = None,
        relationship_to_patient: Optional[str] = None,
        diagnosis: Optional[str] = None,
        affected_arm: Optional[Any] = None,
    ) -> User:
        user = User(
            email=email.lower(),
            password_hash=password_hash,
            role=role,
            is_active=True
        )
        self.db.add(user)
        await self.db.flush()

        if role == UserRole.PATIENT:
            patient = Patient(
                user_id=user.id,
                full_name=full_name,
                diagnosis=diagnosis,
                affected_arm=affected_arm
            )
            self.db.add(patient)
        elif role == UserRole.THERAPIST:
            therapist = Therapist(
                user_id=user.id,
                full_name=full_name,
                hospital=hospital or "General Hospital"
            )
            self.db.add(therapist)
        elif role == UserRole.CAREGIVER:
            caregiver = Caregiver(
                user_id=user.id,
                full_name=full_name,
                relationship_to_patient=relationship_to_patient or "Caregiver"
            )
            self.db.add(caregiver)

        await self.db.commit()
        await self.db.refresh(user)
        return user

    async def update_refresh_token(self, user_id: str, refresh_token: Optional[str]) -> None:
        user = await self.get_by_id(user_id)
        if user:
            user.refresh_token = refresh_token
            await self.db.commit()
