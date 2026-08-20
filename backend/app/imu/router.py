"""
NeuraAI IMU Router Module
Exposes endpoints to retrieve, log, and analyze IMU sensor data streams.
"""
import uuid
from datetime import datetime, timezone
from typing import List
from fastapi import APIRouter, Depends, HTTPException, status
from app.imu.schemas import IMURecordingCreate, IMURecordingResponse, IMUStreamAnalysisRequest, MotionAnalysisResult
from app.imu.models import ArmType, SensorSource
from app.imu.motion_analysis import analyze_motion_stream
from app.auth.dependencies import get_current_token_payload
from app.common.response import APIResponse

imu_router = APIRouter()

# In-memory mock database of sensor recordings
MOCK_RECORDINGS = [
    {
        "id": uuid.UUID("f1111111-1111-1111-1111-111111111111"),
        "mission_session_id": uuid.UUID("e1111111-1111-1111-1111-111111111111"),
        "patient_id": uuid.UUID("00000000-0000-0000-0000-000000000000"),
        "arm": ArmType.AFFECTED,
        "source": SensorSource.PHYPHOX,
        "file_url": "https://example.com/imu_logs/towel_fold_session_1.json",
        "recorded_at": datetime.now(timezone.utc)
    }
]


@imu_router.post("/recordings", response_model=APIResponse[IMURecordingResponse], status_code=status.HTTP_201_CREATED)
async def create_recording(
    req: IMURecordingCreate,
    payload: dict = Depends(get_current_token_payload)
):
    """Saves a new IMU sensor session recording log."""
    new_recording = {
        "id": uuid.uuid4(),
        "recorded_at": datetime.now(timezone.utc),
        **req.model_dump()
    }
    MOCK_RECORDINGS.append(new_recording)
    return APIResponse.success_response(
        message="IMU recording saved successfully.",
        data=new_recording
    )


@imu_router.get("/recordings/patient/{patient_id}", response_model=APIResponse[List[IMURecordingResponse]])
async def get_patient_recordings(
    patient_id: uuid.UUID,
    payload: dict = Depends(get_current_token_payload)
):
    """Retrieves all IMU recordings for a given patient."""
    recordings = [r for r in MOCK_RECORDINGS if r["patient_id"] == patient_id]
    return APIResponse.success_response(
        message="Patient IMU recordings retrieved successfully.",
        data=recordings
    )


@imu_router.post("/analyze", response_model=APIResponse[MotionAnalysisResult])
async def analyze_motion(
    req: IMUStreamAnalysisRequest,
    payload: dict = Depends(get_current_token_payload)
):
    """
    Phase 10: Analyzes raw 6-axis IMU time-series sensor streams.
    Returns velocity, acceleration, jerk smoothness, repetition count,
    and bilateral symmetry metrics.
    """
    try:
        result = analyze_motion_stream(
            affected_samples=req.affected_arm_samples,
            healthy_samples=req.healthy_arm_samples,
            sampling_rate_hz=req.sampling_rate_hz
        )
        return APIResponse.success_response(
            message="Motion analysis completed successfully.",
            data=result
        )
    except Exception as e:
        return APIResponse.error_response(
            message=f"Motion analysis failed: {str(e)}"
        )
