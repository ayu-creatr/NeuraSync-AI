"""
NeuraAI Activity Dependencies Module
"""
from fastapi import Depends
from sqlalchemy.ext.asyncio import AsyncSession
from app.activities.repository import ActivityRepository
from app.activities.service import ActivityService


async def get_activity_repository(db: AsyncSession) -> ActivityRepository:
    return ActivityRepository(db)


async def get_activity_service(repo: ActivityRepository = Depends(get_activity_repository)) -> ActivityService:
    return ActivityService(repo)
