"""
NeuraAI Gamification Database Models
Maps strictly to database_schema.md Phase 12 tables: gamification_profiles, badges, patient_badges.
"""
from sqlalchemy import Column, String, Integer, DateTime, ForeignKey
from sqlalchemy.orm import relationship
from datetime import datetime, timezone
from app.common.base_model import BaseModel


class GamificationProfile(BaseModel):
    __tablename__ = "gamification_profiles"

    patient_id = Column(ForeignKey("patients.id"), unique=True, nullable=False)
    xp = Column(Integer, default=0, nullable=False)
    current_streak_days = Column(Integer, default=0, nullable=False)
    longest_streak_days = Column(Integer, default=0, nullable=False)


class Badge(BaseModel):
    __tablename__ = "badges"

    name = Column(String, nullable=False)
    description = Column(String, nullable=False)
    icon_url = Column(String, nullable=False)


class PatientBadge(BaseModel):
    __tablename__ = "patient_badges"

    patient_id = Column(ForeignKey("patients.id"), nullable=False)
    badge_id = Column(ForeignKey("badges.id"), nullable=False)
    earned_at = Column(DateTime(timezone=True), default=lambda: datetime.now(timezone.utc), nullable=False)

    badge = relationship("Badge")
