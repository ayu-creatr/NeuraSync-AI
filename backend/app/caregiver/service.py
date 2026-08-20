"""
NeuraAI Caregiver Service Module
Phase 16: Business logic for Caregiver Portal - Patient overview, mission checklist,
compliance trends, and caregiver routine reminder scheduling.
"""
import uuid
from datetime import datetime, timezone
from typing import List, Optional
from app.caregiver.models import (
    StoredReminder,
    ReminderCategory,
    ReminderRepeatFrequency,
    _CAREGIVER_REMINDERS_REGISTRY,
)
from app.caregiver.schemas import (
    LinkedPatientProfile,
    CaregiverMissionItem,
    CaregiverComplianceSummary,
    DayCompliance,
    ReminderCreate,
    ReminderUpdate,
    ReminderResponse,
    CaregiverOverviewResponse,
)


class CaregiverService:
    DEFAULT_PATIENT_ID = uuid.UUID("00000000-0000-0000-0000-000000000000")

    def _get_default_patient_profile(self, patient_id: Optional[uuid.UUID] = None) -> LinkedPatientProfile:
        return LinkedPatientProfile(
            patient_id=patient_id or self.DEFAULT_PATIENT_ID,
            patient_name="Eleanor Vance",
            age=64,
            gender="Female",
            primary_diagnosis="Post-Stroke Right Hemiparesis",
            affected_side="Right",
            assigned_therapist_name="Dr. Sarah Jenkins, PT",
            relationship="Family Caregiver (Daughter)"
        )

    def _init_default_reminders_if_empty(self, caregiver_id: uuid.UUID, patient_id: uuid.UUID):
        if caregiver_id not in _CAREGIVER_REMINDERS_REGISTRY:
            _CAREGIVER_REMINDERS_REGISTRY[caregiver_id] = [
                StoredReminder(
                    reminder_id=uuid.uuid4(),
                    caregiver_id=caregiver_id,
                    patient_id=patient_id,
                    title="Morning AI-HABIT Bimanual Reach Session",
                    category=ReminderCategory.EXERCISE,
                    scheduled_time="09:30 AM",
                    repeat=ReminderRepeatFrequency.DAILY,
                    is_active=True,
                    notes="Ensure comfortable seating with good lighting for camera tracking.",
                    created_at="2026-08-10T08:00:00Z"
                ),
                StoredReminder(
                    reminder_id=uuid.uuid4(),
                    caregiver_id=caregiver_id,
                    patient_id=patient_id,
                    title="Mid-day Hydration & Upper Arm Stretch",
                    category=ReminderCategory.HYDRATION,
                    scheduled_time="01:00 PM",
                    repeat=ReminderRepeatFrequency.DAILY,
                    is_active=True,
                    notes="Offer 250ml water and 5 gentle shoulder rotations.",
                    created_at="2026-08-10T08:00:00Z"
                ),
                StoredReminder(
                    reminder_id=uuid.uuid4(),
                    caregiver_id=caregiver_id,
                    patient_id=patient_id,
                    title="Evening AI-CIMT Wearable Check & Sync",
                    category=ReminderCategory.BREAK,
                    scheduled_time="07:00 PM",
                    repeat=ReminderRepeatFrequency.DAILY,
                    is_active=True,
                    notes="Check wrist sensor battery and sync daily IMU activity.",
                    created_at="2026-08-10T08:00:00Z"
                )
            ]

    async def get_caregiver_overview(
        self,
        caregiver_id: uuid.UUID,
        caregiver_name: str = "Mary Vance"
    ) -> CaregiverOverviewResponse:
        """Aggregates high-level daily overview for caregiver dashboard."""
        patient_profile = self._get_default_patient_profile()
        self._init_default_reminders_if_empty(caregiver_id, patient_profile.patient_id)
        
        reminders = _CAREGIVER_REMINDERS_REGISTRY.get(caregiver_id, [])
        active_reminders = [r for r in reminders if r.is_active]

        missions = await self.get_patient_missions(patient_profile.patient_id)
        completed = sum(1 for m in missions if m.is_completed)
        total = len(missions)
        progress_pct = round((completed / total * 100.0), 1) if total > 0 else 0.0

        return CaregiverOverviewResponse(
            caregiver_id=caregiver_id,
            caregiver_name=caregiver_name,
            patient=patient_profile,
            today_missions_completed=completed,
            today_missions_total=total,
            daily_progress_pct=progress_pct,
            current_streak_days=5,
            weekly_adherence_pct=88.5,
            active_reminders_count=len(active_reminders),
            needs_assistance_alert=False,
            encouragement_tip="Eleanor is doing great! She is only 1 exercise away from completing today's target."
        )

    async def get_patient_missions(
        self,
        patient_id: uuid.UUID
    ) -> List[CaregiverMissionItem]:
        """Returns today's rehabilitation missions for the linked patient."""
        return [
            CaregiverMissionItem(
                mission_id=uuid.UUID("33333333-3333-3333-3333-333333333333"),
                title="Towel Folding Bilateral Symmetry",
                category="AI-HABIT (Bimanual)",
                difficulty="Moderate",
                target_repetitions=8,
                completed_repetitions=8,
                is_completed=True,
                score=88.0,
                estimated_minutes=15,
                scheduled_slot="Morning"
            ),
            CaregiverMissionItem(
                mission_id=uuid.UUID("44444444-4444-4444-4444-444444444444"),
                title="Cup Reach & Grasp Coordination",
                category="AI-HABIT (Reach)",
                difficulty="Easy",
                target_repetitions=10,
                completed_repetitions=10,
                is_completed=True,
                score=92.5,
                estimated_minutes=10,
                scheduled_slot="Morning"
            ),
            CaregiverMissionItem(
                mission_id=uuid.UUID("55555555-5555-5555-5555-555555555555"),
                title="Drawer Opening Bimanual Assist",
                category="AI-HABIT (Functional)",
                difficulty="Moderate",
                target_repetitions=6,
                completed_repetitions=2,
                is_completed=False,
                score=None,
                estimated_minutes=12,
                scheduled_slot="Afternoon"
            ),
            CaregiverMissionItem(
                mission_id=uuid.UUID("66666666-6666-6666-6666-666666666666"),
                title="Daily Continuous Arm Usage (AI-CIMT)",
                category="AI-CIMT Monitoring",
                difficulty="Daily Passive",
                target_repetitions=360, # 6 hours active
                completed_repetitions=320,
                is_completed=False,
                score=None,
                estimated_minutes=360,
                scheduled_slot="Full Day"
            )
        ]

    async def get_compliance_summary(
        self,
        patient_id: uuid.UUID
    ) -> CaregiverComplianceSummary:
        """Returns non-clinical weekly compliance and streak summary."""
        weekly_history = [
            DayCompliance(day="Mon", date="2026-08-11", completed_count=3, target_count=3, is_met=True),
            DayCompliance(day="Tue", date="2026-08-12", completed_count=3, target_count=3, is_met=True),
            DayCompliance(day="Wed", date="2026-08-13", completed_count=2, target_count=3, is_met=False),
            DayCompliance(day="Thu", date="2026-08-14", completed_count=3, target_count=3, is_met=True),
            DayCompliance(day="Fri", date="2026-08-15", completed_count=3, target_count=3, is_met=True),
            DayCompliance(day="Sat", date="2026-08-16", completed_count=3, target_count=3, is_met=True),
            DayCompliance(day="Sun", date="2026-08-17", completed_count=2, target_count=3, is_met=False),
        ]

        return CaregiverComplianceSummary(
            current_streak_days=5,
            best_streak_days=14,
            weekly_adherence_pct=88.5,
            monthly_adherence_pct=84.0,
            total_completed_missions_this_week=19,
            weekly_history=weekly_history,
            encouragement_message="5-Day Streak Active! Consistent engagement is significantly accelerating recovery."
        )

    async def get_reminders(self, caregiver_id: uuid.UUID) -> List[ReminderResponse]:
        """Retrieves list of scheduled caregiver routine reminders."""
        self._init_default_reminders_if_empty(caregiver_id, self.DEFAULT_PATIENT_ID)
        stored_list = _CAREGIVER_REMINDERS_REGISTRY.get(caregiver_id, [])
        return [
            ReminderResponse(
                reminder_id=r.reminder_id,
                caregiver_id=r.caregiver_id,
                patient_id=r.patient_id,
                title=r.title,
                category=r.category,
                scheduled_time=r.scheduled_time,
                repeat=r.repeat,
                is_active=r.is_active,
                notes=r.notes,
                created_at=r.created_at
            ) for r in stored_list
        ]

    async def create_reminder(
        self,
        caregiver_id: uuid.UUID,
        req: ReminderCreate
    ) -> ReminderResponse:
        """Creates a new routine reminder."""
        self._init_default_reminders_if_empty(caregiver_id, self.DEFAULT_PATIENT_ID)
        
        new_reminder = StoredReminder(
            reminder_id=uuid.uuid4(),
            caregiver_id=caregiver_id,
            patient_id=self.DEFAULT_PATIENT_ID,
            title=req.title,
            category=req.category,
            scheduled_time=req.scheduled_time,
            repeat=req.repeat,
            is_active=True,
            notes=req.notes,
            created_at=datetime.now(timezone.utc).isoformat()
        )
        
        _CAREGIVER_REMINDERS_REGISTRY[caregiver_id].insert(0, new_reminder)
        
        return ReminderResponse(
            reminder_id=new_reminder.reminder_id,
            caregiver_id=new_reminder.caregiver_id,
            patient_id=new_reminder.patient_id,
            title=new_reminder.title,
            category=new_reminder.category,
            scheduled_time=new_reminder.scheduled_time,
            repeat=new_reminder.repeat,
            is_active=new_reminder.is_active,
            notes=new_reminder.notes,
            created_at=new_reminder.created_at
        )

    async def update_reminder(
        self,
        caregiver_id: uuid.UUID,
        reminder_id: uuid.UUID,
        req: ReminderUpdate
    ) -> Optional[ReminderResponse]:
        """Updates or toggles an existing reminder."""
        self._init_default_reminders_if_empty(caregiver_id, self.DEFAULT_PATIENT_ID)
        reminders = _CAREGIVER_REMINDERS_REGISTRY.get(caregiver_id, [])
        
        target = next((r for r in reminders if r.reminder_id == reminder_id), None)
        if not target:
            return None
        
        if req.title is not None:
            target.title = req.title
        if req.category is not None:
            target.category = req.category
        if req.scheduled_time is not None:
            target.scheduled_time = req.scheduled_time
        if req.repeat is not None:
            target.repeat = req.repeat
        if req.is_active is not None:
            target.is_active = req.is_active
        if req.notes is not None:
            target.notes = req.notes

        return ReminderResponse(
            reminder_id=target.reminder_id,
            caregiver_id=target.caregiver_id,
            patient_id=target.patient_id,
            title=target.title,
            category=target.category,
            scheduled_time=target.scheduled_time,
            repeat=target.repeat,
            is_active=target.is_active,
            notes=target.notes,
            created_at=target.created_at
        )

    async def delete_reminder(
        self,
        caregiver_id: uuid.UUID,
        reminder_id: uuid.UUID
    ) -> bool:
        """Deletes a reminder from registry."""
        self._init_default_reminders_if_empty(caregiver_id, self.DEFAULT_PATIENT_ID)
        reminders = _CAREGIVER_REMINDERS_REGISTRY.get(caregiver_id, [])
        initial_len = len(reminders)
        _CAREGIVER_REMINDERS_REGISTRY[caregiver_id] = [r for r in reminders if r.reminder_id != reminder_id]
        return len(_CAREGIVER_REMINDERS_REGISTRY[caregiver_id]) < initial_len
