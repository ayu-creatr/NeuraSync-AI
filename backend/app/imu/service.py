"""
NeuraAI IMU Service Module
Handles business logic for IMU sensor data logs and time-series Motion Analysis.
"""
import uuid
from typing import List
from app.imu.repository import IMURecordingRepository
from app.imu.models import IMURecording
from app.imu.schemas import IMURecordingCreate, IMUStreamAnalysisRequest, MotionAnalysisResult
from app.imu.motion_analysis import analyze_motion_stream


class IMURecordingService:
    def __init__(self, repo: IMURecordingRepository):
        self.repo = repo

    async def save_recording(self, data: IMURecordingCreate) -> IMURecording:
        recording = IMURecording(
            mission_session_id=data.mission_session_id,
            patient_id=data.patient_id,
            arm=data.arm,
            source=data.source,
            file_url=data.file_url
        )
        return await self.repo.create_recording(recording)

    async def get_patient_recordings(self, patient_id: uuid.UUID) -> List[IMURecording]:
        return await self.repo.get_by_patient_id(patient_id)

    async def analyze_motion(self, req: IMUStreamAnalysisRequest) -> MotionAnalysisResult:
        """
        Analyzes raw 6-axis IMU sensor streams to compute movement velocity,
        acceleration, jerk smoothness, repetition counts, and bilateral symmetry.
        """
        return analyze_motion_stream(
            affected_samples=req.affected_arm_samples,
            healthy_samples=req.healthy_arm_samples,
            sampling_rate_hz=req.sampling_rate_hz
        )
