"""
NeuraAI Caregiver Models Module
Phase 16: Models for Caregiver Portal - Reminders, Routine Schedules, and In-Memory Registries.
"""
import uuid
import enum
from dataclasses import dataclass, field
from typing import List, Dict, Optional


class ReminderCategory(str, enum.Enum):
    EXERCISE = "EXERCISE"
    MEDICATION = "MEDICATION"
    HYDRATION = "HYDRATION"
    BREAK = "BREAK"
    APPOINTMENT = "APPOINTMENT"


class ReminderRepeatFrequency(str, enum.Enum):
    DAILY = "DAILY"
    WEEKDAYS = "WEEKDAYS"
    WEEKENDS = "WEEKENDS"
    ONCE = "ONCE"


@dataclass
class StoredReminder:
    reminder_id: uuid.UUID
    caregiver_id: uuid.UUID
    patient_id: uuid.UUID
    title: str
    category: ReminderCategory
    scheduled_time: str # "09:00 AM" or "14:30"
    repeat: ReminderRepeatFrequency
    is_active: bool
    notes: Optional[str] = None
    created_at: str = ""


# In-memory registry for Caregiver reminders (keyed by caregiver_id)
_CAREGIVER_REMINDERS_REGISTRY: Dict[uuid.UUID, List[StoredReminder]] = {}
