"""
NeuraAI Report Storage Layer
Phase 14: Handles secure document storage, file retrieval, and patient document vault management.
"""
import os
import uuid
from datetime import datetime, timezone
from typing import Dict, List, Optional
from app.reports.models import StoredReport
from app.reports.schemas import ReportType, ParsedReportData, ReportVaultEntry

# In-memory document vault storage registry (keyed by report_id)
_REPORT_VAULT: Dict[uuid.UUID, StoredReport] = {}
UPLOAD_DIR = os.path.join(os.path.dirname(os.path.dirname(os.path.dirname(__file__))), "uploads", "reports")


def ensure_upload_dir(patient_id: uuid.UUID) -> str:
    patient_dir = os.path.join(UPLOAD_DIR, str(patient_id))
    os.makedirs(patient_dir, exist_ok=True)
    return patient_dir


def store_report_file(
    patient_id: uuid.UUID,
    file_name: str,
    file_bytes: bytes,
    file_type: str,
    parsed_data: ParsedReportData
) -> StoredReport:
    """Saves report file to disk and registers metadata entry in vault."""
    patient_dir = ensure_upload_dir(patient_id)
    report_id = uuid.uuid4()
    
    file_extension = os.path.splitext(file_name)[1]
    safe_filename = f"{report_id}{file_extension}"
    file_path = os.path.join(patient_dir, safe_filename)

    with open(file_path, "wb") as f:
        f.write(file_bytes)

    now_iso = datetime.now(timezone.utc).isoformat()

    stored = StoredReport(
        report_id=report_id,
        patient_id=patient_id,
        file_name=file_name,
        file_path=file_path,
        file_type=file_type,
        file_size=len(file_bytes),
        report_type=parsed_data.report_type,
        report_date=parsed_data.report_date,
        uploaded_at=now_iso,
        parsed_data=parsed_data
    )

    _REPORT_VAULT[report_id] = stored
    return stored


def get_report_by_id(report_id: uuid.UUID) -> Optional[StoredReport]:
    return _REPORT_VAULT.get(report_id)


def get_patient_vault(patient_id: uuid.UUID) -> List[ReportVaultEntry]:
    entries = []
    for r in _REPORT_VAULT.values():
        if r.patient_id == patient_id:
            entries.append(
                ReportVaultEntry(
                    report_id=r.report_id,
                    patient_id=r.patient_id,
                    file_name=r.file_name,
                    file_type=r.file_type,
                    file_size=r.file_size,
                    report_type=r.report_type,
                    report_date=r.report_date,
                    uploaded_at=r.uploaded_at,
                    summary_snippet=r.parsed_data.summary[:140] + "..." if len(r.parsed_data.summary) > 140 else r.parsed_data.summary,
                    extracted_metrics_count=len(r.parsed_data.extracted_metrics)
                )
            )
    entries.sort(key=lambda x: x.uploaded_at, reverse=True)
    return entries
