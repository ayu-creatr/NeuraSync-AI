"""
NeuraAI Gamification Repository Module
Performs database interactions for gamification profiles and badges.
"""
from typing import List, Optional
from sqlalchemy.future import select
from sqlalchemy.orm import selectinload
from sqlalchemy.ext.asyncio import AsyncSession
from app.gamification.models import GamificationProfile, Badge, PatientBadge


class GamificationRepository:
    def __init__(self, db: AsyncSession):
        self.db = db

    async def get_profile_by_patient_id(self, patient_id: str) -> Optional[GamificationProfile]:
        query = select(GamificationProfile).where(GamificationProfile.patient_id == patient_id)
        result = await self.db.execute(query)
        return result.scalars().first()

    async def get_all_badges(self) -> List[Badge]:
        query = select(Badge)
        result = await self.db.execute(query)
        return list(result.scalars().all())

    async def get_patient_badges(self, patient_id: str) -> List[PatientBadge]:
        query = select(PatientBadge).options(selectinload(PatientBadge.badge)).where(PatientBadge.patient_id == patient_id)
        result = await self.db.execute(query)
        return list(result.scalars().all())
