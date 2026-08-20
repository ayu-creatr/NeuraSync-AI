"""
NeuraAI Therapist Portal Models Module
Phase 15: Internal data classes for clinical notes and patient assignment registry.
"""
import uuid
from datetime import datetime, timezone
from dataclasses import dataclass, field
from typing import List, Optional, Dict

@dataclass
class StoredClinicalNote:
    """Internal model for saved therapist SOAP clinical visit notes."""
    note_id: uuid.UUID
    patient_id: uuid.UUID
    therapist_id: uuid.UUID
    therapist_name: str
    subjective: str
    objective: str
    assessment: str
    plan: str
    created_at: str

# In-memory storage registry for clinical notes (keyed by patient_id)
_CLINICAL_NOTES_REGISTRY: Dict[uuid.UUID, List[StoredClinicalNote]] = {}
