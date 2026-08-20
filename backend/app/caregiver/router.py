"""
NeuraAI Caregiver Router Module
Phase 16: Exposes caregiver-scoped API endpoints for linked patient overview,
daily mission checklist, compliance summary, and reminder management.
Protected with server-side role guard middleware.
"""
import uuid
from typing import List
from fastapi import APIRouter, Depends, HTTPException, status
from app.caregiver.schemas import (
    CaregiverOverviewResponse,
    CaregiverMissionItem,
    CaregiverComplianceSummary,
    ReminderCreate,
    ReminderUpdate,
    ReminderResponse,
)
from app.caregiver.service import CaregiverService
from app.auth.dependencies import role_guard
from app.auth.models import UserRole
from app.common.response import APIResponse

caregiver_router = APIRouter()
caregiver_service = CaregiverService()

# Server-side role guard rejecting non-caregiver tokens
caregiver_guard = role_guard([UserRole.CAREGIVER])


@caregiver_router.get("/overview", response_model=APIResponse[CaregiverOverviewResponse])
async def get_caregiver_overview(
    payload: dict = Depends(caregiver_guard)
):
    """
    Phase 16: Retrieves high-level daily dashboard for caregiver.
    Role-guarded: Only accessible by users with role='caregiver'.
    """
    try:
        caregiver_id = uuid.UUID(payload.get("sub", "00000000-0000-0000-0000-000000000000"))
        overview = await caregiver_service.get_caregiver_overview(caregiver_id)
        return APIResponse.success_response(
            message="Caregiver overview retrieved.",
            data=overview
        )
    except Exception as e:
        return APIResponse.error_response(
            message=f"Failed to fetch caregiver overview: {str(e)}"
        )


@caregiver_router.get("/missions", response_model=APIResponse[List[CaregiverMissionItem]])
async def get_patient_missions(
    payload: dict = Depends(caregiver_guard)
):
    """
    Phase 16: Retrieves today's rehabilitation missions for the linked patient.
    """
    try:
        missions = await caregiver_service.get_patient_missions(CaregiverService.DEFAULT_PATIENT_ID)
        return APIResponse.success_response(
            message="Patient missions retrieved.",
            data=missions
        )
    except Exception as e:
        return APIResponse.error_response(
            message=f"Failed to fetch patient missions: {str(e)}"
        )


@caregiver_router.get("/compliance", response_model=APIResponse[CaregiverComplianceSummary])
async def get_compliance_summary(
    payload: dict = Depends(caregiver_guard)
):
    """
    Phase 16: Retrieves simplified non-clinical compliance & streak trends.
    """
    try:
        summary = await caregiver_service.get_compliance_summary(CaregiverService.DEFAULT_PATIENT_ID)
        return APIResponse.success_response(
            message="Compliance summary retrieved.",
            data=summary
        )
    except Exception as e:
        return APIResponse.error_response(
            message=f"Failed to fetch compliance summary: {str(e)}"
        )


@caregiver_router.get("/reminders", response_model=APIResponse[List[ReminderResponse]])
async def get_reminders(
    payload: dict = Depends(caregiver_guard)
):
    """
    Phase 16: Retrieves scheduled routine reminders for the caregiver.
    """
    try:
        caregiver_id = uuid.UUID(payload.get("sub", "00000000-0000-0000-0000-000000000000"))
        reminders = await caregiver_service.get_reminders(caregiver_id)
        return APIResponse.success_response(
            message="Reminders retrieved.",
            data=reminders
        )
    except Exception as e:
        return APIResponse.error_response(
            message=f"Failed to fetch reminders: {str(e)}"
        )


@caregiver_router.post("/reminders", response_model=APIResponse[ReminderResponse], status_code=status.HTTP_201_CREATED)
async def create_reminder(
    req: ReminderCreate,
    payload: dict = Depends(caregiver_guard)
):
    """
    Phase 16: Creates a new routine / therapy reminder.
    """
    try:
        caregiver_id = uuid.UUID(payload.get("sub", "00000000-0000-0000-0000-000000000000"))
        saved = await caregiver_service.create_reminder(caregiver_id, req)
        return APIResponse.success_response(
            message="Reminder created successfully.",
            data=saved
        )
    except Exception as e:
        return APIResponse.error_response(
            message=f"Failed to create reminder: {str(e)}"
        )


@caregiver_router.patch("/reminders/{reminder_id}", response_model=APIResponse[ReminderResponse])
async def update_reminder(
    reminder_id: uuid.UUID,
    req: ReminderUpdate,
    payload: dict = Depends(caregiver_guard)
):
    """
    Phase 16: Updates or toggles an existing routine reminder.
    """
    try:
        caregiver_id = uuid.UUID(payload.get("sub", "00000000-0000-0000-0000-000000000000"))
        updated = await caregiver_service.update_reminder(caregiver_id, reminder_id, req)
        if not updated:
            raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Reminder not found")
        return APIResponse.success_response(
            message="Reminder updated successfully.",
            data=updated
        )
    except HTTPException:
        raise
    except Exception as e:
        return APIResponse.error_response(
            message=f"Failed to update reminder: {str(e)}"
        )


@caregiver_router.delete("/reminders/{reminder_id}", response_model=APIResponse[dict])
async def delete_reminder(
    reminder_id: uuid.UUID,
    payload: dict = Depends(caregiver_guard)
):
    """
    Phase 16: Deletes a routine reminder.
    """
    try:
        caregiver_id = uuid.UUID(payload.get("sub", "00000000-0000-0000-0000-000000000000"))
        deleted = await caregiver_service.delete_reminder(caregiver_id, reminder_id)
        if not deleted:
            raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Reminder not found")
        return APIResponse.success_response(
            message="Reminder deleted successfully.",
            data={"deleted": True, "reminder_id": str(reminder_id)}
        )
    except HTTPException:
        raise
    except Exception as e:
        return APIResponse.error_response(
            message=f"Failed to delete reminder: {str(e)}"
        )
