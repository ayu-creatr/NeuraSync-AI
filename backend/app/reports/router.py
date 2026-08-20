"""
NeuraAI Reports & Longitudinal Clinical Intelligence Router Module
Phase 14: Exposes API endpoints for uploading clinical reports, retrieving document vault,
downloading stored documents, and fetching 'Since Last Visit' clinical intelligence.
"""
import uuid
from typing import List, Optional
from fastapi import APIRouter, Depends, UploadFile, File, Query, HTTPException, status
from fastapi.responses import FileResponse
from app.reports.schemas import (
    ReportUploadResponse,
    ReportVaultEntry,
    LongitudinalIntelligenceResponse,
)
from app.reports.service import ReportsService
from app.auth.dependencies import get_current_token_payload
from app.common.response import APIResponse

reports_router = APIRouter()
reports_service = ReportsService()


@reports_router.post("/upload", response_model=APIResponse[ReportUploadResponse], status_code=status.HTTP_201_CREATED)
async def upload_clinical_report(
    patient_id: uuid.UUID = Query(..., description="Target patient UUID"),
    file: UploadFile = File(...),
    payload: dict = Depends(get_current_token_payload)
):
    """
    Phase 14: Uploads and parses physician/therapist medical report (PDF/Image).
    Extracts metrics, normalizes values, and stores document in secure patient vault.
    """
    try:
        result = await reports_service.process_report_upload(patient_id, file)
        return APIResponse.success_response(
            message=f"Report '{file.filename}' uploaded and parsed successfully.",
            data=result
        )
    except Exception as e:
        return APIResponse.error_response(
            message=f"Report upload failed: {str(e)}"
        )


@reports_router.get("/patient/{patient_id}/vault", response_model=APIResponse[List[ReportVaultEntry]])
async def get_patient_vault(
    patient_id: uuid.UUID,
    payload: dict = Depends(get_current_token_payload)
):
    """Retrieves document vault list of uploaded clinical reports for a patient."""
    try:
        entries = await reports_service.get_patient_document_vault(patient_id)
        return APIResponse.success_response(
            message="Patient report vault retrieved.",
            data=entries
        )
    except Exception as e:
        return APIResponse.error_response(
            message=f"Failed to fetch report vault: {str(e)}"
        )


@reports_router.get("/{report_id}", response_model=APIResponse[dict])
async def get_report_detail(
    report_id: uuid.UUID,
    payload: dict = Depends(get_current_token_payload)
):
    """Retrieves specific report metadata and extracted clinical metrics."""
    stored = await reports_service.get_report_details(report_id)
    if not stored:
        raise HTTPException(status_code=404, detail="Report not found.")
    
    return APIResponse.success_response(
        message="Report details retrieved.",
        data={
            "report_id": stored.report_id,
            "patient_id": stored.patient_id,
            "file_name": stored.file_name,
            "file_type": stored.file_type,
            "file_size": stored.file_size,
            "report_type": stored.report_type,
            "uploaded_at": stored.uploaded_at,
            "parsed_data": stored.parsed_data
        }
    )


@reports_router.get("/{report_id}/download")
async def download_report_file(
    report_id: uuid.UUID,
    payload: dict = Depends(get_current_token_payload)
):
    """Securely downloads original uploaded medical document file."""
    stored = await reports_service.get_report_details(report_id)
    if not stored:
        raise HTTPException(status_code=404, detail="Report document not found.")
    
    return FileResponse(
        path=stored.file_path,
        filename=stored.file_name,
        media_type=stored.file_type
    )


@reports_router.get("/patient/{patient_id}/intelligence", response_model=APIResponse[LongitudinalIntelligenceResponse])
async def get_longitudinal_intelligence(
    patient_id: uuid.UUID,
    window_weeks: int = Query(default=8, ge=2, le=52, description="Evaluation window in weeks (4, 8, 12, etc.)"),
    payload: dict = Depends(get_current_token_payload)
):
    """
    Phase 14: Core Longitudinal Clinical Intelligence endpoint.
    Fuses clinical reports with AI-HABIT & AI-CIMT data to produce 30-60s 'Since Last Visit' pre-visit summary.
    """
    try:
        intelligence = await reports_service.get_longitudinal_intelligence(patient_id, window_weeks)
        return APIResponse.success_response(
            message="Pre-visit longitudinal clinical intelligence summary generated.",
            data=intelligence
        )
    except Exception as e:
        return APIResponse.error_response(
            message=f"Failed to generate longitudinal intelligence: {str(e)}"
        )
