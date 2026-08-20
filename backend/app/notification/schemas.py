"""
NeuraAI Notification Schemas Module
Phase 17: Schemas for Device Token registration, Push Dispatch, Inbox, and Preferences.
"""
import uuid
from typing import Dict, List, Optional
from pydantic import BaseModel, Field
from app.notification.models import NotificationType, NotificationPriority


class DeviceTokenRegister(BaseModel):
    token: str = Field(..., min_length=10)
    platform: str = Field(default="android") # "android", "ios", "web"


class NotificationSendRequest(BaseModel):
    target_user_id: uuid.UUID
    title: str = Field(..., min_length=2, max_length=120)
    body: str = Field(..., min_length=2, max_length=500)
    type: NotificationType
    priority: NotificationPriority = NotificationPriority.NORMAL
    data: Optional[Dict[str, str]] = None


class NotificationResponse(BaseModel):
    notification_id: uuid.UUID
    user_id: uuid.UUID
    title: str
    body: str
    type: NotificationType
    priority: NotificationPriority
    is_read: bool
    data: Dict[str, str]
    created_at: str


class NotificationPreferencesUpdate(BaseModel):
    mission_reminders_enabled: Optional[bool] = None
    medication_reminders_enabled: Optional[bool] = None
    appointment_reminders_enabled: Optional[bool] = None
    achievement_alerts_enabled: Optional[bool] = None
    weekly_summary_enabled: Optional[bool] = None
    quiet_hours_enabled: Optional[bool] = None
    quiet_hours_start: Optional[str] = None
    quiet_hours_end: Optional[str] = None


class NotificationPreferencesResponse(BaseModel):
    user_id: uuid.UUID
    mission_reminders_enabled: bool
    medication_reminders_enabled: bool
    appointment_reminders_enabled: bool
    achievement_alerts_enabled: bool
    weekly_summary_enabled: bool
    quiet_hours_enabled: bool
    quiet_hours_start: str
    quiet_hours_end: str


class NotificationInboxSummary(BaseModel):
    unread_count: int
    total_count: int
    notifications: List[NotificationResponse]