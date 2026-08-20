"""
NeuraAI Therapist Portal Router Module
Phase 15: Exposes clinician-scoped API endpoints for patient roster, clinical dossier,
and SOAP visit note management. Protected with server-side role guard middleware.
"""
import uuid
from typing import List, Optional
from fastapi import APIRouter, Depends, Query, HTTPException, status
from app.therapist.schemas import (
    TherapistPatientListItem,
    TherapistPatientDossier,
    ClinicalNoteCreate,
    ClinicalNoteResponse,
)
from app.therapist.service import TherapistService
from app.auth.dependencies import get_current_token_payload, role_guard
from app.auth.models import UserRole
from app.common.response import APIResponse

therapist_router = APIRouter()
therapist_service = TherapistService()

# Server-side role guard rejecting non-therapist role tokens per agent_rules.md
therapist_guard = role_guard([UserRole.THERAPIST])


@therapist_router.get("/patients", response_model=APIResponse[List[TherapistPatientListItem]])
async def get_therapist_patient_roster(
    search: Optional[str] = Query(None, description="Search query by patient name or diagnosis"),
    risk_level: Optional[str] = Query(None, description="Filter by risk level: LOW, MODERATE, HIGH"),
    payload: dict = Depends(therapist_guard)
):
    """
    Phase 15: Retrieves assigned patient roster for authenticated therapist.
    Role-guarded: Only accessible by users with role='therapist'.
    """
    try:
        therapist_id = uuid.UUID(payload.get("sub", "00000000-0000-0000-0000-000000000000"))
        roster = await therapist_service.get_patient_roster(therapist_id, search, risk_level)
        return APIResponse.success_response(
            message="Therapist patient roster retrieved.",
            data=roster
        )
    except Exception as e:
        return APIResponse.error_response(
            message=f"Failed to fetch patient roster: {str(e)}"
        )


@therapist_router.get("/patients/{patient_id}/dossier", response_model=APIResponse[TherapistPatientDossier])
async def get_patient_clinical_dossier(
    patient_id: uuid.UUID,
    payload: dict = Depends(therapist_guard)
):
    """
    Phase 15: Deep-dive clinical dossier for a patient.
    Aggregates Phase 14 longitudinal intelligence, AI telemetry, and clinical notes.
    """
    try:
        therapist_id = uuid.UUID(payload.get("sub", "00000000-0000-0000-0000-000000000000"))
        dossier = await therapist_service.get_patient_dossier(therapist_id, patient_id)
        return APIResponse.success_response(
            message="Patient clinical dossier retrieved.",
            data=dossier
        )
    except Exception as e:
        return APIResponse.error_response(
            message=f"Failed to fetch patient dossier: {str(e)}"
        )


@therapist_router.get("/patients/{patient_id}/notes", response_model=APIResponse[List[ClinicalNoteResponse]])
async def get_patient_clinical_notes(
    patient_id: uuid.UUID,
    payload: dict = Depends(therapist_guard)
):
    """Retrieves list of therapist SOAP clinical visit notes for a patient."""
    try:
        notes = await therapist_service.get_patient_notes(patient_id)
        return APIResponse.success_response(
            message="Clinical visit notes retrieved.",
            data=notes
        )
    except Exception as e:
        return APIResponse.error_response(
            message=f"Failed to fetch clinical notes: {str(e)}"
        )


@therapist_router.post("/patients/{patient_id}/notes", response_model=APIResponse[ClinicalNoteResponse], status_code=status.HTTP_201_CREATED)
async def create_patient_clinical_note(
    patient_id: uuid.UUID,
    req: ClinicalNoteCreate,
    payload: dict = Depends(therapist_guard)
):
    """Saves a new SOAP clinical visit note for a patient."""
    try:
        therapist_id = uuid.UUID(payload.get("sub", "00000000-0000-0000-0000-000000000000"))
        saved = await therapist_service.add_clinical_note(therapist_id, patient_id, req)
        return APIResponse.success_response(
            message="Clinical visit note saved.",
            data=saved
        )
    except Exception as e:
        return APIResponse.error_response(
            message=f"Failed to save clinical note: {str(e)}"
        )
