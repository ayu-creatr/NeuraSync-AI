"""
NeuraAI Missions Repository Module
Performs database interactions for missions and sessions.
"""
import uuid
from typing import List, Optional
from datetime import date
from sqlalchemy.future import select
from sqlalchemy.orm import selectinload
from sqlalchemy.ext.asyncio import AsyncSession
from app.missions.models import Mission, MissionSession, MissionStatus


class MissionRepository:
    def __init__(self, db: AsyncSession):
        self.db = db

    async def get_by_id(self, mission_id: uuid.UUID) -> Optional[Mission]:
        query = select(Mission).options(selectinload(Mission.sessions)).where(Mission.id == mission_id)
        result = await self.db.execute(query)
        return result.scalars().first()

    async def get_today_missions(self, patient_id: uuid.UUID, today_date: date) -> List[Mission]:
        query = (
            select(Mission)
            .options(selectinload(Mission.sessions))
            .where(Mission.patient_id == patient_id)
            .where(Mission.assigned_date == today_date)
        )
        result = await self.db.execute(query)
        return list(result.scalars().all())

    async def get_session_by_id(self, session_id: uuid.UUID) -> Optional[MissionSession]:
        query = select(MissionSession).options(selectinload(MissionSession.mission)).where(MissionSession.id == session_id)
        result = await self.db.execute(query)
        return result.scalars().first()

    async def create_mission(self, mission: Mission) -> Mission:
        self.db.add(mission)
        await self.db.commit()
        await self.db.refresh(mission)
        return mission

    async def create_session(self, session: MissionSession) -> MissionSession:
        self.db.add(session)
        await self.db.commit()
        await self.db.refresh(session)
        return session

    async def update(self) -> None:
        await self.db.commit()
