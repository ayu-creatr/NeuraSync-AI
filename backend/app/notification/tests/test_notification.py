"""
NeuraAI Notification Tests
Phase 17: Tests for Device Token Registration, Dispatcher, Inbox, Preferences, and Mark-Read.
"""
import uuid
import pytest
from app.notification.service import NotificationService
from app.notification.schemas import (
    DeviceTokenRegister,
    NotificationSendRequest,
    NotificationType,
    NotificationPriority,
    NotificationPreferencesUpdate,
)
from app.notification.models import _NOTIFICATION_INBOX, _DEVICE_TOKENS, _NOTIFICATION_PREFERENCES


@pytest.fixture
def notif_service():
    service = NotificationService()
    _NOTIFICATION_INBOX.clear()
    _DEVICE_TOKENS.clear()
    _NOTIFICATION_PREFERENCES.clear()
    return service


@pytest.mark.asyncio
async def test_token_registration(notif_service):
    user_id = uuid.uuid4()
    req = DeviceTokenRegister(token="fcm_sample_token_1234567890_xyz", platform="android")
    ok = notif_service.register_device_token(user_id, req)
    assert ok is True
    assert len(_DEVICE_TOKENS[user_id]) == 1
    assert _DEVICE_TOKENS[user_id][0].token == "fcm_sample_token_1234567890_xyz"


@pytest.mark.asyncio
async def test_dispatch_and_inbox_lifecycle(notif_service):
    user_id = uuid.uuid4()
    
    # 1. Dispatch achievement alert
    req = NotificationSendRequest(
        target_user_id=user_id,
        title="Streak Extended!",
        body="You reached a 7-day streak.",
        type=NotificationType.ACHIEVEMENT,
        priority=NotificationPriority.NORMAL,
        data={"streak": "7"}
    )
    dispatched = await notif_service.dispatch_notification(req)
    assert dispatched.title == "Streak Extended!"
    assert dispatched.is_read is False

    # 2. Get inbox summary
    inbox = await notif_service.get_inbox_summary(user_id)
    assert inbox.total_count == 1
    assert inbox.unread_count == 1

    # 3. Mark single as read
    marked = await notif_service.mark_as_read(user_id, dispatched.notification_id)
    assert marked is True
    inbox_after = await notif_service.get_inbox_summary(user_id)
    assert inbox_after.unread_count == 0


@pytest.mark.asyncio
async def test_preferences_update(notif_service):
    user_id = uuid.uuid4()
    pref = notif_service.get_preferences(user_id)
    assert pref.mission_reminders_enabled is True

    update_req = NotificationPreferencesUpdate(
        mission_reminders_enabled=False,
        quiet_hours_enabled=True,
        quiet_hours_start="23:00",
        quiet_hours_end="08:00"
    )
    updated = notif_service.update_preferences(user_id, update_req)
    assert updated.mission_reminders_enabled is False
    assert updated.quiet_hours_enabled is True
    assert updated.quiet_hours_start == "23:00"