"""
NeuraAI Therapist Portal Service Module
Phase 15: Handles business logic for therapist patient roster management,
clinical dossier aggregation, and SOAP visit note processing.
"""
import uuid
from datetime import datetime, timezone
from typing import List, Optional
from app.therapist.schemas import (
    TherapistPatientListItem,
    TherapistPatientDossier,
    ClinicalNoteCreate,
    ClinicalNoteResponse,
    NonUseRiskLevel,
)
from app.therapist.models import StoredClinicalNote, _CLINICAL_NOTES_REGISTRY
from app.reports.clinical_intelligence import generate_longitudinal_intelligence


class TherapistService:
    async def get_patient_roster(
        self,
        therapist_id: uuid.UUID,
        search_query: Optional[str] = None,
        risk_filter: Optional[str] = None
    ) -> List[TherapistPatientListItem]:
        """Retrieves assigned patient roster for a therapist with optional search & risk filters."""
        demo_patients = [
            TherapistPatientListItem(
                patient_id=uuid.UUID("00000000-0000-0000-0000-000000000000"),
                patient_name="Eleanor Vance",
                age=64,
                gender="Female",
                primary_diagnosis="Post-Stroke Right Hemiparesis",
                affected_side="Right",
                compliance_pct=88.5,
                learned_nonuse_risk=NonUseRiskLevel.MODERATE,
                last_session_date="2026-08-11",
                unread_alerts_count=2,
                assigned_therapist_id=therapist_id
            ),
            TherapistPatientListItem(
                patient_id=uuid.UUID("11111111-1111-1111-1111-111111111111"),
                patient_name="Marcus Brody",
                age=58,
                gender="Male",
                primary_diagnosis="Ischemic Stroke Left Upper Extremity",
                affected_side="Left",
                compliance_pct=94.0,
                learned_nonuse_risk=NonUseRiskLevel.LOW,
                last_session_date="2026-08-12",
                unread_alerts_count=0,
                assigned_therapist_id=therapist_id
            ),
            TherapistPatientListItem(
                patient_id=uuid.UUID("22222222-2222-2222-2222-222222222222"),
                patient_name="Clara Oswald",
                age=71,
                gender="Female",
                primary_diagnosis="Hemorrhagic Stroke Right Arm Weakness",
                affected_side="Right",
                compliance_pct=62.0,
                learned_nonuse_risk=NonUseRiskLevel.HIGH,
                last_session_date="2026-08-08",
                unread_alerts_count=3,
                assigned_therapist_id=therapist_id
            ),
        ]

        filtered = demo_patients
        if search_query:
            q = search_query.lower()
            filtered = [p for p in filtered if q in p.patient_name.lower() or q in p.primary_diagnosis.lower()]

        if risk_filter and risk_filter.upper() in ("LOW", "MODERATE", "HIGH"):
            filtered = [p for p in filtered if p.learned_nonuse_risk.value == risk_filter.upper()]

        return filtered

    async def get_patient_dossier(
        self,
        therapist_id: uuid.UUID,
        patient_id: uuid.UUID
    ) -> TherapistPatientDossier:
        """Aggregates comprehensive patient clinical dossier integrating Phase 14 intelligence."""
        longitudinal_intel = generate_longitudinal_intelligence(patient_id, window_weeks=8)
        notes = await self.get_patient_notes(patient_id)

        return TherapistPatientDossier(
            patient_id=patient_id,
            patient_name="Eleanor Vance",
            age=64,
            gender="Female",
            primary_diagnosis="Post-Stroke Right Hemiparesis",
            affected_side="Right",
            assigned_therapist_name="Dr. Sarah Jenkins, PT",
            adherence_pct=88.5,
            learned_nonuse_risk=NonUseRiskLevel.MODERATE,
            longitudinal_intelligence=longitudinal_intel,
            avg_habit_score_30d=84.2,
            avg_cimt_daily_active_hours=5.4,
            recent_notes=notes
        )

    async def add_clinical_note(
        self,
        therapist_id: uuid.UUID,
        patient_id: uuid.UUID,
        req: ClinicalNoteCreate
    ) -> ClinicalNoteResponse:
        """Saves a therapist SOAP clinical visit note."""
        note_id = uuid.uuid4()
        now_str = datetime.now(timezone.utc).isoformat()

        stored = StoredClinicalNote(
            note_id=note_id,
            patient_id=patient_id,
            therapist_id=therapist_id,
            therapist_name="Dr. Sarah Jenkins, PT",
            subjective=req.subjective,
            objective=req.objective,
            assessment=req.assessment,
            plan=req.plan,
            created_at=now_str
        )

        _CLINICAL_NOTES_REGISTRY.setdefault(patient_id, []).insert(0, stored)

        return ClinicalNoteResponse(
            note_id=stored.note_id,
            patient_id=stored.patient_id,
            therapist_id=stored.therapist_id,
            therapist_name=stored.therapist_name,
            subjective=stored.subjective,
            objective=stored.objective,
            assessment=stored.assessment,
            plan=stored.plan,
            created_at=stored.created_at
        )

    async def get_patient_notes(self, patient_id: uuid.UUID) -> List[ClinicalNoteResponse]:
        """Retrieves history of SOAP notes for a patient."""
        stored_list = _CLINICAL_NOTES_REGISTRY.get(patient_id, [])
        if not stored_list:
            # Seed default initial note for demo
            initial = StoredClinicalNote(
                note_id=uuid.uuid4(),
                patient_id=patient_id,
                therapist_id=uuid.uuid4(),
                therapist_name="Dr. Sarah Jenkins, PT",
                subjective="Patient reports reduced shoulder stiffness during morning bimanual activities.",
                objective="Shoulder Flexion ROM: 102 deg (AI), Pain score: 4/10. Adherence: 88%.",
                assessment="Steady progress in active range of motion. Minimal trunk compensation observed.",
                plan="Continue AI-HABIT towel fold & cup reach bimanual tasks 5x weekly.",
                created_at="2026-08-10T14:30:00Z"
            )
            _CLINICAL_NOTES_REGISTRY[patient_id] = [initial]
            stored_list = [initial]

        return [
            ClinicalNoteResponse(
                note_id=n.note_id,
                patient_id=n.patient_id,
                therapist_id=n.therapist_id,
                therapist_name=n.therapist_name,
                subjective=n.subjective,
                objective=n.objective,
                assessment=n.assessment,
                plan=n.plan,
                created_at=n.created_at
            ) for n in stored_list
        ]
