"""
NeuraAI Activity Schemas Module
Pydantic validation schemas for activities.
"""
import uuid
from typing import List, Optional
from pydantic import BaseModel, Field
from app.activities.models import ActivityDifficulty


class ActivityBase(BaseModel):
    name: str = Field(..., min_length=1, max_length=100)
    category: str = Field(..., min_length=1, max_length=50)
    difficulty: ActivityDifficulty
    description: str
    instructions: str
    required_objects: List[str] = Field(default_factory=list)
    image_url: Optional[str] = None
    video_url: Optional[str] = None
    is_active: bool = True


class ActivityCreate(ActivityBase):
    pass


class ActivityUpdate(BaseModel):
    name: Optional[str] = None
    category: Optional[str] = None
    difficulty: Optional[ActivityDifficulty] = None
    description: Optional[str] = None
    instructions: Optional[str] = None
    required_objects: Optional[List[str]] = None
    image_url: Optional[str] = None
    video_url: Optional[str] = None
    is_active: Optional[bool] = None


class ActivityResponse(ActivityBase):
    id: uuid.UUID

    class Config:
        from_attributes = True
