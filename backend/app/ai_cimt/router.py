"""
NeuraAI AI-CIMT Router Module
Exposes endpoints for continuous IMU stream ingest and patient CIMT recovery dashboards.
"""
import uuid
from fastapi import APIRouter, Depends, HTTPException, status
from app.ai_cimt.schemas import AICIMTIngestRequest, AICIMTMetricsResponse, AICIMTDashboardResponse
from app.ai_cimt.service import AICIMTService
from app.auth.dependencies import get_current_token_payload
from app.common.response import APIResponse

ai_cimt_router = APIRouter()
cimt_service = AICIMTService()


@ai_cimt_router.post("/ingest", response_model=APIResponse[AICIMTMetricsResponse])
async def ingest_cimt_data(
    req: AICIMTIngestRequest,
    payload: dict = Depends(get_current_token_payload)
):
    """
    Phase 13: Ingests continuous IMU sensor streams from wearable sensors.
    Calculates affected vs healthy arm usage, contribution ratio, and learned non-use risk.
    Does NOT use camera.
    """
    try:
        result = await cimt_service.process_imu_ingest(req)
        return APIResponse.success_response(
            message=f"CIMT monitoring stream processed. Affected Arm Usage: {result.affected_arm_usage_mins} mins (Contribution: {int(result.arm_contribution_ratio * 100)}%)",
            data=result
        )
    except Exception as e:
        return APIResponse.error_response(
            message=f"AI-CIMT stream processing failed: {str(e)}"
        )


@ai_cimt_router.get("/dashboard/{patient_id}", response_model=APIResponse[AICIMTDashboardResponse])
async def get_cimt_dashboard(
    patient_id: uuid.UUID,
    payload: dict = Depends(get_current_token_payload)
):
    """
    Retrieves daily, weekly, and monthly AI-CIMT recovery dashboards for a given patient.
    """
    try:
        dashboard = await cimt_service.get_patient_cimt_dashboard(patient_id)
        return APIResponse.success_response(
            message="AI-CIMT patient recovery dashboard retrieved.",
            data=dashboard
        )
    except Exception as e:
        return APIResponse.error_response(
            message=f"Failed to retrieve CIMT dashboard: {str(e)}"
        )
