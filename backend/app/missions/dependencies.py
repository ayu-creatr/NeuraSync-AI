"""
NeuraAI Missions Dependencies Module
"""
from fastapi import Depends
from sqlalchemy.ext.asyncio import AsyncSession
from app.missions.repository import MissionRepository
from app.missions.service import MissionService


async def get_mission_repository(db: AsyncSession) -> MissionRepository:
    return MissionRepository(db)


async def get_mission_service(repo: MissionRepository = Depends(get_mission_repository)) -> MissionService:
    return MissionService(repo)
