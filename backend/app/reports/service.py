"""
NeuraAI Reports & Longitudinal Clinical Intelligence Service Module
Phase 14: Business logic orchestration for report upload, vault retrieval,
document download, and pre-visit longitudinal clinical intelligence generation.
"""
import uuid
from typing import List, Optional
from fastapi import UploadFile
from app.reports.schemas import (
    ReportUploadResponse,
    ReportVaultEntry,
    ParsedReportData,
    LongitudinalIntelligenceResponse,
)
from app.reports.models import StoredReport
from app.reports.report_parser import parse_report_bytes
from app.reports.report_storage import (
    store_report_file,
    get_report_by_id,
    get_patient_vault,
)
from app.reports.clinical_intelligence import generate_longitudinal_intelligence


class ReportsService:
    async def process_report_upload(
        self,
        patient_id: uuid.UUID,
        file: UploadFile
    ) -> ReportUploadResponse:
        """Reads uploaded document, executes PDF/OCR clinical parsing, and archives to report vault."""
        file_bytes = await file.read()
        parsed_data = parse_report_bytes(file_bytes, file.filename or "clinical_report.pdf")

        stored = store_report_file(
            patient_id=patient_id,
            file_name=file.filename or "clinical_report.pdf",
            file_bytes=file_bytes,
            file_type=file.content_type or "application/pdf",
            parsed_data=parsed_data
        )

        return ReportUploadResponse(
            report_id=stored.report_id,
            patient_id=stored.patient_id,
            file_name=stored.file_name,
            file_type=stored.file_type,
            file_size=stored.file_size,
            uploaded_at=stored.uploaded_at,
            parsed_data=stored.parsed_data
        )

    async def get_patient_document_vault(self, patient_id: uuid.UUID) -> List[ReportVaultEntry]:
        """Retrieves patient document vault index."""
        return get_patient_vault(patient_id)

    async def get_report_details(self, report_id: uuid.UUID) -> Optional[StoredReport]:
        """Retrieves report metadata and parsed content."""
        return get_report_by_id(report_id)

    async def get_longitudinal_intelligence(
        self,
        patient_id: uuid.UUID,
        window_weeks: int = 8
    ) -> LongitudinalIntelligenceResponse:
        """Executes data fusion engine to build 'Since Last Visit' intelligence summary."""
        return generate_longitudinal_intelligence(patient_id, window_weeks)
