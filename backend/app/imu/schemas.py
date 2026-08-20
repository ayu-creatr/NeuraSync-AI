"""
NeuraAI IMU Schemas Module
Defines schemas for IMU sensor log recordings and time-series Motion Analysis.
"""
import uuid
from datetime import datetime
from typing import Optional, List
from pydantic import BaseModel, Field
from app.imu.models import ArmType, SensorSource


class IMURecordingBase(BaseModel):
    mission_session_id: Optional[uuid.UUID] = None
    patient_id: uuid.UUID
    arm: ArmType
    source: SensorSource
    file_url: str


class IMURecordingCreate(IMURecordingBase):
    pass


class IMURecordingResponse(IMURecordingBase):
    id: uuid.UUID
    recorded_at: datetime

    class Config:
        from_attributes = True


class IMUSample(BaseModel):
    """A single 6-axis IMU time-series data point."""
    timestamp_ms: float = Field(..., description="Timestamp in milliseconds")
    ax: float = Field(..., description="Accelerometer X in m/s^2")
    ay: float = Field(..., description="Accelerometer Y in m/s^2")
    az: float = Field(..., description="Accelerometer Z in m/s^2")
    gx: float = Field(..., description="Gyroscope X in deg/s or rad/s")
    gy: float = Field(..., description="Gyroscope Y in deg/s or rad/s")
    gz: float = Field(..., description="Gyroscope Z in deg/s or rad/s")


class IMUStreamAnalysisRequest(BaseModel):
    """Request payload containing raw IMU sample streams for motion analysis."""
    affected_arm_samples: List[IMUSample] = Field(default_factory=list, description="IMU samples for affected arm")
    healthy_arm_samples: Optional[List[IMUSample]] = Field(default=None, description="IMU samples for healthy arm (optional for symmetry calculation)")
    sampling_rate_hz: float = Field(default=50.0, description="Sensor sampling frequency in Hz")


class MotionAnalysisResult(BaseModel):
    """Output metrics for IMU Motion Analysis (Phase 10)."""
    active_duration_sec: float = Field(..., description="Active movement duration in seconds")
    max_acceleration: float = Field(..., description="Peak gravity-compensated acceleration (m/s^2)")
    mean_velocity: float = Field(..., description="Mean movement velocity (m/s)")
    peak_velocity: float = Field(..., description="Peak movement velocity (m/s)")
    smoothness_score: float = Field(..., description="Log Dimensionless Jerk smoothness index (higher = smoother)")
    repetition_count: int = Field(..., description="Detected movement repetition count")
    symmetry_index: Optional[float] = Field(None, description="Affected vs Healthy arm symmetry ratio (0.0 to 1.0)")
    movement_quality_score: float = Field(..., description="Overall movement quality index (0 to 100)")
