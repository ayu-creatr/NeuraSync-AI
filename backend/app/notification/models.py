"""
NeuraAI Notification Models Module
Phase 17: Notification Types, Priorities, Device Tokens, and In-Memory Registry.
"""
import uuid
import enum
from dataclasses import dataclass, field
from typing import List, Dict, Optional


class NotificationType(str, enum.Enum):
    MISSION_REMINDER = "MISSION_REMINDER"
    MEDICATION_REMINDER = "MEDICATION_REMINDER"
    APPOINTMENT_REMINDER = "APPOINTMENT_REMINDER"
    ACHIEVEMENT = "ACHIEVEMENT"
    WEEKLY_SUMMARY = "WEEKLY_SUMMARY"
    SYSTEM_ALERT = "SYSTEM_ALERT"


class NotificationPriority(str, enum.Enum):
    LOW = "LOW"
    NORMAL = "NORMAL"
    HIGH = "HIGH"
    URGENT = "URGENT"


@dataclass
class StoredDeviceToken:
    token: str
    user_id: uuid.UUID
    platform: str # "android", "ios", "web"
    updated_at: str


@dataclass
class StoredNotification:
    notification_id: uuid.UUID
    user_id: uuid.UUID
    title: str
    body: str
    type: NotificationType
    priority: NotificationPriority
    is_read: bool
    data: Dict[str, str] = field(default_factory=dict)
    created_at: str = ""


@dataclass
class StoredNotificationPreferences:
    user_id: uuid.UUID
    mission_reminders_enabled: bool = True
    medication_reminders_enabled: bool = True
    appointment_reminders_enabled: bool = True
    achievement_alerts_enabled: bool = True
    weekly_summary_enabled: bool = True
    quiet_hours_enabled: bool = False
    quiet_hours_start: str = "22:00"
    quiet_hours_end: str = "07:00"


# In-memory registries for notification subsystem
_NOTIFICATION_INBOX: Dict[uuid.UUID, List[StoredNotification]] = {}
_DEVICE_TOKENS: Dict[uuid.UUID, List[StoredDeviceToken]] = {}
_NOTIFICATION_PREFERENCES: Dict[uuid.UUID, StoredNotificationPreferences] = {}