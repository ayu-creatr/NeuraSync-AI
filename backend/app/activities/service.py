"""
NeuraAI Activity Service Module
Handles business logic for activities.
"""
import uuid
from typing import List, Optional
from app.activities.repository import ActivityRepository
from app.activities.models import Activity, ActivityDifficulty
from app.activities.schemas import ActivityCreate, ActivityUpdate


class ActivityService:
    def __init__(self, repo: ActivityRepository):
        self.repo = repo

    async def get_activity(self, activity_id: uuid.UUID) -> Optional[Activity]:
        return await self.repo.get_by_id(activity_id)

    async def list_activities(
        self,
        search: Optional[str] = None,
        category: Optional[str] = None,
        difficulty: Optional[ActivityDifficulty] = None
    ) -> List[Activity]:
        return await self.repo.list_activities(
            search=search,
            category=category,
            difficulty=difficulty
        )

    async def create_activity(self, data: ActivityCreate) -> Activity:
        activity = Activity(
            name=data.name,
            category=data.category,
            difficulty=data.difficulty,
            description=data.description,
            instructions=data.instructions,
            required_objects=data.required_objects,
            image_url=data.image_url,
            video_url=data.video_url,
            is_active=data.is_active
        )
        return await self.repo.create(activity)

    async def update_activity(self, activity_id: uuid.UUID, data: ActivityUpdate) -> Optional[Activity]:
        activity = await self.repo.get_by_id(activity_id)
        if not activity:
            return None
            
        update_data = data.model_dump(exclude_unset=True)
        for key, value in update_data.items():
            setattr(activity, key, value)
            
        await self.repo.update()
        return activity

    async def delete_activity(self, activity_id: uuid.UUID, hard: bool = False) -> bool:
        activity = await self.repo.get_by_id(activity_id)
        if not activity:
            return False
        await self.repo.delete(activity, hard=hard)
        return True
