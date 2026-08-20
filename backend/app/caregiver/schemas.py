"""
NeuraAI Caregiver Schemas Module
Phase 16: Pydantic schemas for Caregiver Portal - Patient overview, mission checklist,
compliance trends, and reminders CRUD.
"""
import uuid
from typing import List, Optional
from pydantic import BaseModel, Field
from app.caregiver.models import ReminderCategory, ReminderRepeatFrequency


class LinkedPatientProfile(BaseModel):
    patient_id: uuid.UUID
    patient_name: str
    age: int
    gender: str
    primary_diagnosis: str
    affected_side: str
    assigned_therapist_name: Optional[str] = None
    relationship: str = "Family Caregiver"


class CaregiverMissionItem(BaseModel):
    mission_id: uuid.UUID
    title: str
    category: str
    difficulty: str
    target_repetitions: int
    completed_repetitions: int
    is_completed: bool
    score: Optional[float] = None
    estimated_minutes: int
    scheduled_slot: str = "Morning" # "Morning", "Afternoon", "Evening"


class DayCompliance(BaseModel):
    day: str # "Mon", "Tue", "Wed", ...
    date: str # "2026-08-11"
    completed_count: int
    target_count: int
    is_met: bool


class CaregiverComplianceSummary(BaseModel):
    current_streak_days: int
    best_streak_days: int
    weekly_adherence_pct: float
    monthly_adherence_pct: float
    total_completed_missions_this_week: int
    weekly_history: List[DayCompliance]
    encouragement_message: str


class ReminderCreate(BaseModel):
    title: str = Field(..., min_length=2, max_length=120)
    category: ReminderCategory
    scheduled_time: str # e.g. "09:00 AM"
    repeat: ReminderRepeatFrequency = ReminderRepeatFrequency.DAILY
    notes: Optional[str] = None


class ReminderUpdate(BaseModel):
    title: Optional[str] = None
    category: Optional[ReminderCategory] = None
    scheduled_time: Optional[str] = None
    repeat: Optional[ReminderRepeatFrequency] = None
    is_active: Optional[bool] = None
    notes: Optional[str] = None


class ReminderResponse(BaseModel):
    reminder_id: uuid.UUID
    caregiver_id: uuid.UUID
    patient_id: uuid.UUID
    title: str
    category: ReminderCategory
    scheduled_time: str
    repeat: ReminderRepeatFrequency
    is_active: bool
    notes: Optional[str] = None
    created_at: str


class CaregiverOverviewResponse(BaseModel):
    caregiver_id: uuid.UUID
    caregiver_name: str
    patient: LinkedPatientProfile
    today_missions_completed: int
    today_missions_total: int
    daily_progress_pct: float
    current_streak_days: int
    weekly_adherence_pct: float
    active_reminders_count: int
    needs_assistance_alert: bool
    encouragement_tip: str
