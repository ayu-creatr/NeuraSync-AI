"""
NeuraAI AI-CIMT Schemas Module
Phase 13: Defines request and response models for continuous daily IMU monitoring,
learned non-use risk assessment, and daily/weekly/monthly dashboards.
"""
import uuid
from datetime import datetime
from typing import List, Optional
from pydantic import BaseModel, Field
from app.imu.schemas import IMUSample


class AICIMTIngestRequest(BaseModel):
    """Payload for continuous IMU daily usage monitoring stream."""
    patient_id: uuid.UUID = Field(..., description="Patient UUID")
    sampling_window_sec: float = Field(default=3600.0, description="Duration of monitoring window in seconds (e.g. 1 hour = 3600s)")
    affected_arm_samples: List[IMUSample] = Field(default_factory=list, description="Affected arm IMU samples")
    healthy_arm_samples: List[IMUSample] = Field(default_factory=list, description="Healthy arm IMU samples")


class AICIMTMetricsResponse(BaseModel):
    """Metrics snapshot for an AI-CIMT monitoring period."""
    patient_id: uuid.UUID
    date_str: str = Field(..., description="Date string YYYY-MM-DD")
    affected_arm_usage_mins: float = Field(..., description="Active usage duration of affected arm in minutes")
    healthy_arm_usage_mins: float = Field(..., description="Active usage duration of healthy arm in minutes")
    arm_contribution_ratio: float = Field(..., description="Affected vs total usage ratio (0.0 to 1.0)")
    symmetry_index: float = Field(..., description="Bilateral movement symmetry score (0.0 to 1.0)")
    learned_nonuse_detected: bool = Field(..., description="True if patient refrains from using affected arm despite recovery")
    learned_nonuse_risk_level: str = Field(..., description="Risk level: 'LOW', 'MODERATE', or 'HIGH'")
    trend_direction: str = Field(..., description="Usage trajectory: 'IMPROVING', 'STABLE', or 'DECLINING'")
    daily_active_hours: float = Field(..., description="Total active movement hours across both arms")


class AICIMTDashboardResponse(BaseModel):
    """Aggregated AI-CIMT patient recovery dashboard."""
    today: AICIMTMetricsResponse
    weekly_summary: List[AICIMTMetricsResponse] = Field(default_factory=list)
    monthly_summary: List[AICIMTMetricsResponse] = Field(default_factory=list)
