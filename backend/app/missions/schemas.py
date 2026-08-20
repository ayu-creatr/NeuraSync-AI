"""
NeuraAI Missions Schemas Module
"""
import uuid
from datetime import date, datetime
from typing import Optional, List
from pydantic import BaseModel, Field
from app.missions.models import MissionStatus, MissionDifficulty, SessionStatus


class MissionSessionBase(BaseModel):
    status: SessionStatus = SessionStatus.ACTIVE


class MissionSessionCreate(BaseModel):
    mission_id: uuid.UUID


class MissionSessionComplete(BaseModel):
    score: float = Field(..., ge=0.0, le=100.0)


class MissionSessionResponse(MissionSessionBase):
    id: uuid.UUID
    mission_id: uuid.UUID
    started_at: datetime
    completed_at: Optional[datetime] = None
    score: Optional[float] = None

    class Config:
        from_attributes = True


class MissionBase(BaseModel):
    patient_id: uuid.UUID
    activity_id: uuid.UUID
    assigned_date: date
    status: MissionStatus = MissionStatus.PENDING
    difficulty: MissionDifficulty


class MissionResponse(MissionBase):
    id: uuid.UUID
    sessions: List[MissionSessionResponse] = []

    class Config:
        from_attributes = True
