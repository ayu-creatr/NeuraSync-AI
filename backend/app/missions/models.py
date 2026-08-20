"""
NeuraAI Missions Database Models
Maps strictly to database_schema.md Phase 5 tables.
"""
import enum
from sqlalchemy import Column, String, Date, ForeignKey, Enum, Float, DateTime
from sqlalchemy.orm import relationship
from datetime import datetime, timezone
from app.common.base_model import BaseModel


class MissionStatus(str, enum.Enum):
    PENDING = "pending"
    IN_PROGRESS = "in_progress"
    COMPLETED = "completed"
    SKIPPED = "skipped"


class MissionDifficulty(str, enum.Enum):
    EASY = "easy"
    MEDIUM = "medium"
    HARD = "hard"


class SessionStatus(str, enum.Enum):
    ACTIVE = "active"
    COMPLETED = "completed"
    ABORTED = "aborted"


class Mission(BaseModel):
    __tablename__ = "missions"

    patient_id = Column(ForeignKey("patients.id"), nullable=False)
    activity_id = Column(ForeignKey("activities.id"), nullable=False)
    assigned_date = Column(Date, nullable=False)
    status = Column(Enum(MissionStatus, name="mission_status"), default=MissionStatus.PENDING, nullable=False)
    difficulty = Column(Enum(MissionDifficulty, name="mission_difficulty"), nullable=False)

    # Relationships
    sessions = relationship("MissionSession", back_populates="mission", cascade="all, delete-orphan")


class MissionSession(BaseModel):
    __tablename__ = "mission_sessions"

    mission_id = Column(ForeignKey("missions.id"), nullable=False)
    started_at = Column(DateTime(timezone=True), default=lambda: datetime.now(timezone.utc), nullable=False)
    completed_at = Column(DateTime(timezone=True), nullable=True)
    score = Column(Float, nullable=True)
    status = Column(Enum(SessionStatus, name="session_status"), default=SessionStatus.ACTIVE, nullable=False)

    # Relationships
    mission = relationship("Mission", back_populates="sessions")
