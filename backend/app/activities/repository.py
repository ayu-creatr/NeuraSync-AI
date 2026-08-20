"""
NeuraAI Activity Repository Module
Performs database interactions for activities.
"""
import uuid
from typing import List, Optional
from sqlalchemy.future import select
from sqlalchemy import or_
from sqlalchemy.ext.asyncio import AsyncSession
from app.activities.models import Activity, ActivityDifficulty


class ActivityRepository:
    def __init__(self, db: AsyncSession):
        self.db = db

    async def get_by_id(self, activity_id: uuid.UUID) -> Optional[Activity]:
        query = select(Activity).where(Activity.id == activity_id)
        result = await self.db.execute(query)
        return result.scalars().first()

    async def list_activities(
        self,
        search: Optional[str] = None,
        category: Optional[str] = None,
        difficulty: Optional[ActivityDifficulty] = None,
        include_inactive: bool = False
    ) -> List[Activity]:
        query = select(Activity)
        
        if not include_inactive:
            query = query.where(Activity.is_active == True)
            
        if category:
            query = query.where(Activity.category == category)
            
        if difficulty:
            query = query.where(Activity.difficulty == difficulty)
            
        if search:
            search_pattern = f"%{search}%"
            query = query.where(
                or_(
                    Activity.name.ilike(search_pattern),
                    Activity.description.ilike(search_pattern)
                )
            )
            
        result = await self.db.execute(query)
        return list(result.scalars().all())

    async def create(self, activity: Activity) -> Activity:
        self.db.add(activity)
        await self.db.commit()
        await self.db.refresh(activity)
        return activity

    async def update(self) -> None:
        await self.db.commit()

    async def delete(self, activity: Activity, hard: bool = False) -> None:
        if hard:
            await self.db.delete(activity)
        else:
            activity.is_active = False
        await self.db.commit()
