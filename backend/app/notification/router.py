"""
NeuraAI Notification Router Module
Phase 17: Exposes REST API endpoints for FCM device token registration,
inbox message retrieval, mark-as-read, preference settings, and push test dispatcher.
"""
import uuid
from typing import List
from fastapi import APIRouter, Depends, HTTPException, status
from app.notification.schemas import (
    DeviceTokenRegister,
    NotificationSendRequest,
    NotificationResponse,
    NotificationPreferencesUpdate,
    NotificationPreferencesResponse,
    NotificationInboxSummary,
)
from app.notification.service import NotificationService
from app.auth.dependencies import get_current_token_payload
from app.common.response import APIResponse

notification_router = APIRouter()
notification_service = NotificationService()


@notification_router.post("/tokens/register", response_model=APIResponse[dict])
async def register_device_token(
    req: DeviceTokenRegister,
    payload: dict = Depends(get_current_token_payload)
):
    """
    Phase 17: Registers or refreshes push notification device token (FCM/APNs).
    """
    try:
        user_id = uuid.UUID(payload.get("sub", "00000000-0000-0000-0000-000000000000"))
        notification_service.register_device_token(user_id, req)
        return APIResponse.success_response(
            message="Device token registered successfully.",
            data={"registered": True, "platform": req.platform}
        )
    except Exception as e:
        return APIResponse.error_response(
            message=f"Failed to register token: {str(e)}"
        )


@notification_router.get("/inbox", response_model=APIResponse[NotificationInboxSummary])
async def get_notification_inbox(
    payload: dict = Depends(get_current_token_payload)
):
    """
    Phase 17: Retrieves in-app notification inbox and unread counter.
    """
    try:
        user_id = uuid.UUID(payload.get("sub", "00000000-0000-0000-0000-000000000000"))
        summary = await notification_service.get_inbox_summary(user_id)
        return APIResponse.success_response(
            message="Notification inbox retrieved.",
            data=summary
        )
    except Exception as e:
        return APIResponse.error_response(
            message=f"Failed to fetch notification inbox: {str(e)}"
        )


@notification_router.patch("/inbox/{notification_id}/read", response_model=APIResponse[dict])
async def mark_notification_read(
    notification_id: uuid.UUID,
    payload: dict = Depends(get_current_token_payload)
):
    """
    Phase 17: Marks a specific notification as read.
    """
    try:
        user_id = uuid.UUID(payload.get("sub", "00000000-0000-0000-0000-000000000000"))
        ok = await notification_service.mark_as_read(user_id, notification_id)
        if not ok:
            raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Notification not found")
        return APIResponse.success_response(
            message="Notification marked as read.",
            data={"notification_id": str(notification_id), "is_read": True}
        )
    except HTTPException:
        raise
    except Exception as e:
        return APIResponse.error_response(
            message=f"Failed to mark notification read: {str(e)}"
        )


@notification_router.post("/inbox/read-all", response_model=APIResponse[dict])
async def mark_all_notifications_read(
    payload: dict = Depends(get_current_token_payload)
):
    """
    Phase 17: Marks all notifications as read for current user.
    """
    try:
        user_id = uuid.UUID(payload.get("sub", "00000000-0000-0000-0000-000000000000"))
        count = await notification_service.mark_all_as_read(user_id)
        return APIResponse.success_response(
            message=f"{count} notifications marked as read.",
            data={"marked_count": count}
        )
    except Exception as e:
        return APIResponse.error_response(
            message=f"Failed to mark all notifications read: {str(e)}"
        )


@notification_router.get("/preferences", response_model=APIResponse[NotificationPreferencesResponse])
async def get_notification_preferences(
    payload: dict = Depends(get_current_token_payload)
):
    """
    Phase 17: Retrieves notification opt-in preferences and quiet hours.
    """
    try:
        user_id = uuid.UUID(payload.get("sub", "00000000-0000-0000-0000-000000000000"))
        pref = notification_service.get_preferences(user_id)
        return APIResponse.success_response(
            message="Notification preferences retrieved.",
            data=pref
        )
    except Exception as e:
        return APIResponse.error_response(
            message=f"Failed to fetch preferences: {str(e)}"
        )


@notification_router.put("/preferences", response_model=APIResponse[NotificationPreferencesResponse])
async def update_notification_preferences(
    req: NotificationPreferencesUpdate,
    payload: dict = Depends(get_current_token_payload)
):
    """
    Phase 17: Updates notification opt-in preferences.
    """
    try:
        user_id = uuid.UUID(payload.get("sub", "00000000-0000-0000-0000-000000000000"))
        updated = notification_service.update_preferences(user_id, req)
        return APIResponse.success_response(
            message="Notification preferences updated.",
            data=updated
        )
    except Exception as e:
        return APIResponse.error_response(
            message=f"Failed to update preferences: {str(e)}"
        )


@notification_router.post("/test-dispatch", response_model=APIResponse[NotificationResponse])
async def test_dispatch_notification(
    req: NotificationSendRequest,
    payload: dict = Depends(get_current_token_payload)
):
    """
    Phase 17: Dispatches a simulated or real push alert into target user inbox.
    """
    try:
        res = await notification_service.dispatch_notification(req)
        return APIResponse.success_response(
            message="Notification dispatched successfully.",
            data=res
        )
    except Exception as e:
        return APIResponse.error_response(
            message=f"Failed to dispatch notification: {str(e)}"
        )