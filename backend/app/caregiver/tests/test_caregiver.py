"""
NeuraAI Caregiver Module Unit Tests
Phase 16: Tests for Caregiver Service, Role Guard, Overview, Missions, and Reminder CRUD.
"""
import uuid
import pytest
from app.caregiver.service import CaregiverService
from app.caregiver.schemas import (
    ReminderCreate,
    ReminderUpdate,
    ReminderCategory,
    ReminderRepeatFrequency,
)
from app.caregiver.models import _CAREGIVER_REMINDERS_REGISTRY


@pytest.fixture
def caregiver_service():
    service = CaregiverService()
    # Reset in-memory registry before test
    _CAREGIVER_REMINDERS_REGISTRY.clear()
    return service


@pytest.mark.asyncio
async def test_get_caregiver_overview(caregiver_service):
    caregiver_id = uuid.uuid4()
    overview = await caregiver_service.get_caregiver_overview(caregiver_id, caregiver_name="Mary Vance")

    assert overview.caregiver_id == caregiver_id
    assert overview.caregiver_name == "Mary Vance"
    assert overview.patient.patient_name == "Eleanor Vance"
    assert overview.today_missions_total > 0
    assert overview.today_missions_completed >= 0
    assert 0.0 <= overview.daily_progress_pct <= 100.0
    assert overview.current_streak_days == 5
    assert overview.active_reminders_count > 0


@pytest.mark.asyncio
async def test_get_patient_missions(caregiver_service):
    patient_id = uuid.uuid4()
    missions = await caregiver_service.get_patient_missions(patient_id)

    assert len(missions) >= 3
    assert any(m.category.startswith("AI-HABIT") for m in missions)
    assert any(m.category.startswith("AI-CIMT") for m in missions)


@pytest.mark.asyncio
async def test_get_compliance_summary(caregiver_service):
    patient_id = uuid.uuid4()
    compliance = await caregiver_service.get_compliance_summary(patient_id)

    assert compliance.current_streak_days == 5
    assert compliance.weekly_adherence_pct == 88.5
    assert len(compliance.weekly_history) == 7


@pytest.mark.asyncio
async def test_reminder_crud_lifecycle(caregiver_service):
    caregiver_id = uuid.uuid4()

    # 1. List initial default reminders
    reminders = await caregiver_service.get_reminders(caregiver_id)
    initial_count = len(reminders)
    assert initial_count > 0

    # 2. Create a new reminder
    create_req = ReminderCreate(
        title="Afternoon Arm Stretching & Range of Motion",
        category=ReminderCategory.EXERCISE,
        scheduled_time="03:30 PM",
        repeat=ReminderRepeatFrequency.DAILY,
        notes="Help Eleanor position arm comfortably on pillow."
    )
    created = await caregiver_service.create_reminder(caregiver_id, create_req)
    assert created.title == "Afternoon Arm Stretching & Range of Motion"
    assert created.is_active is True

    # 3. Update reminder (toggle active and update notes)
    update_req = ReminderUpdate(
        is_active=False,
        notes="Updated: rescheduled to 4 PM"
    )
    updated = await caregiver_service.update_reminder(caregiver_id, created.reminder_id, update_req)
    assert updated is not None
    assert updated.is_active is False
    assert updated.notes == "Updated: rescheduled to 4 PM"

    # 4. Delete reminder
    deleted = await caregiver_service.delete_reminder(caregiver_id, created.reminder_id)
    assert deleted is True

    # Verify not in list
    current_reminders = await caregiver_service.get_reminders(caregiver_id)
    assert not any(r.reminder_id == created.reminder_id for r in current_reminders)
