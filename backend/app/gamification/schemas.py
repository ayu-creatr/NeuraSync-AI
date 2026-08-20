"""
NeuraAI Gamification Schemas Module
Pydantic validation schemas for XP, Level Progression, Badges, Streaks, and Rewards.
"""
import uuid
from datetime import datetime
from typing import List, Optional
from pydantic import BaseModel, Field
from app.ai_habit.schemas import AIHABITEvaluationResult


class BadgeResponse(BaseModel):
    id: uuid.UUID
    name: str
    description: str
    icon_url: str
    earned: bool = False
    earned_at: Optional[datetime] = None

    class Config:
        from_attributes = True


class GamificationProfileResponse(BaseModel):
    id: uuid.UUID
    patient_id: uuid.UUID
    xp: int
    level: int
    current_streak_days: int
    longest_streak_days: int
    badges: List[BadgeResponse] = []


class LeaderboardEntryResponse(BaseModel):
    rank: int
    patient_name: str
    xp: int
    streak_days: int


class GamificationAwardRequest(BaseModel):
    """Payload for awarding gamification rewards after an AI-HABIT session."""
    patient_id: uuid.UUID = Field(..., description="Patient UUID")
    session_id: Optional[uuid.UUID] = Field(None, description="Completed session UUID")
    activity_id: str = Field(..., description="Activity ID")
    ai_habit_result: AIHABITEvaluationResult = Field(..., description="AI-HABIT session evaluation output")


class GamificationAwardResponse(BaseModel):
    """Output summary after processing gamification rewards."""
    xp_earned: int = Field(..., description="XP earned from this session")
    total_xp: int = Field(..., description="Patient total accumulated XP")
    old_level: int = Field(..., description="Level before session")
    new_level: int = Field(..., description="Level after session")
    level_up_occurred: bool = Field(..., description="True if patient leveled up")
    current_streak_days: int = Field(..., description="Current consecutive day streak")
    longest_streak_days: int = Field(..., description="Longest streak achieved")
    unlocked_badges: List[BadgeResponse] = Field(default_factory=list, description="Badges unlocked by this session")
