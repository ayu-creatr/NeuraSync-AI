"""
NeuraAI Therapist Portal Schemas Module
Phase 15: Defines request and response models for therapist patient roster,
clinical dossier, telemetry summaries, and SOAP clinical visit notes.
"""
import uuid
from datetime import datetime
from enum import Enum
from typing import List, Optional, Dict, Any
from pydantic import BaseModel, Field
from app.reports.schemas import LongitudinalIntelligenceResponse, DiscrepancyAlert, AttentionFlag


class NonUseRiskLevel(str, Enum):
    LOW = "LOW"
    MODERATE = "MODERATE"
    HIGH = "HIGH"


class TherapistPatientListItem(BaseModel):
    """Patient summary item displayed on therapist roster."""
    patient_id: uuid.UUID
    patient_name: str
    age: int
    gender: str
    primary_diagnosis: str
    affected_side: str = Field(default="Right", description="'Left' or 'Right'")
    compliance_pct: float = Field(..., description="Missions completion percentage (0.0 to 100.0)")
    learned_nonuse_risk: NonUseRiskLevel = NonUseRiskLevel.LOW
    last_session_date: str = Field(..., description="ISO date YYYY-MM-DD")
    unread_alerts_count: int = 0
    assigned_therapist_id: uuid.UUID


class ClinicalNoteCreate(BaseModel):
    """Payload for creating a therapist clinical visit note (SOAP format)."""
    subjective: str = Field(..., description="Patient reported symptoms and subjective observations")
    objective: str = Field(..., description="Clinician objective measurements, ROM, and session scores")
    assessment: str = Field(..., description="Clinical assessment of recovery progress or plateaus")
    plan: str = Field(..., description="Next steps, therapy adjustments, or home protocol instructions")


class ClinicalNoteResponse(BaseModel):
    """Response model for a saved therapist clinical visit note."""
    note_id: uuid.UUID
    patient_id: uuid.UUID
    therapist_id: uuid.UUID
    therapist_name: str
    subjective: str
    objective: str
    assessment: str
    plan: str
    created_at: str


class TherapistPatientDossier(BaseModel):
    """Complete aggregated patient dossier for therapist deep-dive clinical review."""
    patient_id: uuid.UUID
    patient_name: str
    age: int
    gender: str
    primary_diagnosis: str
    affected_side: str
    assigned_therapist_name: str
    adherence_pct: float
    learned_nonuse_risk: NonUseRiskLevel
    
    # Phase 14 Longitudinal Clinical Intelligence Integration
    longitudinal_intelligence: LongitudinalIntelligenceResponse
    
    # Quick Telemetry Snapshot
    avg_habit_score_30d: float
    avg_cimt_daily_active_hours: float
    recent_notes: List[ClinicalNoteResponse] = Field(default_factory=list)
