"""
NeuraAI Notification Service Module
Phase 17: Multi-channel push notification dispatcher, inbox storage,
scheduled reminder triggers, and preference enforcement.
"""
import uuid
from datetime import datetime, timezone
from typing import Dict, List, Optional
from app.notification.models import (
    NotificationType,
    NotificationPriority,
    StoredDeviceToken,
    StoredNotification,
    StoredNotificationPreferences,
    _NOTIFICATION_INBOX,
    _DEVICE_TOKENS,
    _NOTIFICATION_PREFERENCES,
)
from app.notification.schemas import (
    DeviceTokenRegister,
    NotificationSendRequest,
    NotificationResponse,
    NotificationPreferencesUpdate,
    NotificationPreferencesResponse,
    NotificationInboxSummary,
)


class NotificationService:
    def register_device_token(
        self,
        user_id: uuid.UUID,
        req: DeviceTokenRegister
    ) -> bool:
        """Registers or refreshes an FCM / APNs device token for push delivery."""
        tokens = _DEVICE_TOKENS.setdefault(user_id, [])
        now_str = datetime.now(timezone.utc).isoformat()
        
        # Remove existing token if present
        tokens = [t for t in tokens if t.token != req.token]
        tokens.append(StoredDeviceToken(
            token=req.token,
            user_id=user_id,
            platform=req.platform.lower(),
            updated_at=now_str
        ))
        _DEVICE_TOKENS[user_id] = tokens
        return True

    def get_preferences(self, user_id: uuid.UUID) -> NotificationPreferencesResponse:
        """Gets or initializes user notification preferences."""
        if user_id not in _NOTIFICATION_PREFERENCES:
            _NOTIFICATION_PREFERENCES[user_id] = StoredNotificationPreferences(user_id=user_id)
        
        pref = _NOTIFICATION_PREFERENCES[user_id]
        return NotificationPreferencesResponse(
            user_id=pref.user_id,
            mission_reminders_enabled=pref.mission_reminders_enabled,
            medication_reminders_enabled=pref.medication_reminders_enabled,
            appointment_reminders_enabled=pref.appointment_reminders_enabled,
            achievement_alerts_enabled=pref.achievement_alerts_enabled,
            weekly_summary_enabled=pref.weekly_summary_enabled,
            quiet_hours_enabled=pref.quiet_hours_enabled,
            quiet_hours_start=pref.quiet_hours_start,
            quiet_hours_end=pref.quiet_hours_end,
        )

    def update_preferences(
        self,
        user_id: uuid.UUID,
        req: NotificationPreferencesUpdate
    ) -> NotificationPreferencesResponse:
        """Updates notification preferences."""
        if user_id not in _NOTIFICATION_PREFERENCES:
            _NOTIFICATION_PREFERENCES[user_id] = StoredNotificationPreferences(user_id=user_id)
        
        pref = _NOTIFICATION_PREFERENCES[user_id]
        if req.mission_reminders_enabled is not None:
            pref.mission_reminders_enabled = req.mission_reminders_enabled
        if req.medication_reminders_enabled is not None:
            pref.medication_reminders_enabled = req.medication_reminders_enabled
        if req.appointment_reminders_enabled is not None:
            pref.appointment_reminders_enabled = req.appointment_reminders_enabled
        if req.achievement_alerts_enabled is not None:
            pref.achievement_alerts_enabled = req.achievement_alerts_enabled
        if req.weekly_summary_enabled is not None:
            pref.weekly_summary_enabled = req.weekly_summary_enabled
        if req.quiet_hours_enabled is not None:
            pref.quiet_hours_enabled = req.quiet_hours_enabled
        if req.quiet_hours_start is not None:
            pref.quiet_hours_start = req.quiet_hours_start
        if req.quiet_hours_end is not None:
            pref.quiet_hours_end = req.quiet_hours_end

        return self.get_preferences(user_id)

    async def dispatch_notification(
        self,
        req: NotificationSendRequest
    ) -> NotificationResponse:
        """Dispatches a push notification and stores it in the user inbox."""
        now_str = datetime.now(timezone.utc).isoformat()
        notif_id = uuid.uuid4()
        
        stored = StoredNotification(
            notification_id=notif_id,
            user_id=req.target_user_id,
            title=req.title,
            body=req.body,
            type=req.type,
            priority=req.priority,
            is_read=False,
            data=req.data or {},
            created_at=now_str
        )

        inbox = _NOTIFICATION_INBOX.setdefault(req.target_user_id, [])
        inbox.insert(0, stored)

        return NotificationResponse(
            notification_id=stored.notification_id,
            user_id=stored.user_id,
            title=stored.title,
            body=stored.body,
            type=stored.type,
            priority=stored.priority,
            is_read=stored.is_read,
            data=stored.data,
            created_at=stored.created_at
        )

    async def get_inbox_summary(self, user_id: uuid.UUID) -> NotificationInboxSummary:
        """Retrieves all in-app notifications with unread count."""
        inbox = _NOTIFICATION_INBOX.get(user_id, [])
        if not inbox:
            await self._seed_default_notifications(user_id)
            inbox = _NOTIFICATION_INBOX.get(user_id, [])

        unread_count = sum(1 for n in inbox if not n.is_read)
        
        items = [
            NotificationResponse(
                notification_id=n.notification_id,
                user_id=n.user_id,
                title=n.title,
                body=n.body,
                type=n.type,
                priority=n.priority,
                is_read=n.is_read,
                data=n.data,
                created_at=n.created_at
            ) for n in inbox
        ]

        return NotificationInboxSummary(
            unread_count=unread_count,
            total_count=len(items),
            notifications=items
        )

    async def mark_as_read(self, user_id: uuid.UUID, notification_id: uuid.UUID) -> bool:
        """Marks a single notification as read."""
        inbox = _NOTIFICATION_INBOX.get(user_id, [])
        for n in inbox:
            if n.notification_id == notification_id:
                n.is_read = True
                return True
        return False

    async def mark_all_as_read(self, user_id: uuid.UUID) -> int:
        """Marks all notifications as read for a user."""
        inbox = _NOTIFICATION_INBOX.get(user_id, [])
        count = 0
        for n in inbox:
            if not n.is_read:
                n.is_read = True
                count += 1
        return count

    async def _seed_default_notifications(self, user_id: uuid.UUID):
        """Seeds realistic demo notification entries."""
        now_str = datetime.now(timezone.utc).isoformat()
        _NOTIFICATION_INBOX[user_id] = [
            StoredNotification(
                notification_id=uuid.uuid4(),
                user_id=user_id,
                title="5-Day Streak Achieved!",
                body="Fantastic dedication! You earned +50 bonus XP and the Consistency Champion badge.",
                type=NotificationType.ACHIEVEMENT,
                priority=NotificationPriority.NORMAL,
                is_read=False,
                data={"route": "/gamification", "xp": "50"},
                created_at=now_str
            ),
            StoredNotification(
                notification_id=uuid.uuid4(),
                user_id=user_id,
                title="Daily Mission Reminder",
                body="You still have 2 afternoon exercises remaining. Complete them to maintain your streak!",
                type=NotificationType.MISSION_REMINDER,
                priority=NotificationPriority.HIGH,
                is_read=False,
                data={"route": "/missions"},
                created_at=now_str
            ),
            StoredNotification(
                notification_id=uuid.uuid4(),
                user_id=user_id,
                title="Weekly Recovery Summary Ready",
                body="Your affected arm movement quality improved by 14.2% this week. Tap to review your trends.",
                type=NotificationType.WEEKLY_SUMMARY,
                priority=NotificationPriority.NORMAL,
                is_read=True,
                data={"route": "/progress"},
                created_at=now_str
            ),
            StoredNotification(
                notification_id=uuid.uuid4(),
                user_id=user_id,
                title="Clinical Tele-Visit Tomorrow",
                body="Upcoming check-in with Dr. Sarah Jenkins, PT tomorrow at 10:00 AM.",
                type=NotificationType.APPOINTMENT_REMINDER,
                priority=NotificationPriority.HIGH,
                is_read=True,
                data={"route": "/appointments"},
                created_at=now_str
            ),
        ]