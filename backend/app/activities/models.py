"""
NeuraAI Activity Database Models
Maps strictly to database_schema.md Phase 4 tables: activities.
"""
import enum
from sqlalchemy import Column, String, Text, Boolean, Enum
from sqlalchemy.dialects.postgresql import ARRAY
from app.common.base_model import BaseModel


class ActivityDifficulty(str, enum.Enum):
    EASY = "easy"
    MEDIUM = "medium"
    HARD = "hard"


class Activity(BaseModel):
    __tablename__ = "activities"

    name = Column(String, nullable=False)
    category = Column(String, nullable=False)
    difficulty = Column(Enum(ActivityDifficulty, name="activity_difficulty"), nullable=False)
    description = Column(Text, nullable=False)
    instructions = Column(Text, nullable=False)
    required_objects = Column(ARRAY(String), nullable=False, default=list)
    image_url = Column(String, nullable=True)
    video_url = Column(String, nullable=True)
    is_active = Column(Boolean, default=True, nullable=False)
