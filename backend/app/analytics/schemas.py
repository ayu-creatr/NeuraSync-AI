"""
NeuraAI Analytics Schemas Module
Phase 18: Pydantic schemas for Platform Compliance, Success Rates, Daily Usage,
Learned Non-Use Risk Detection, and Executive Dashboard.
"""
import uuid
from typing import List, Dict, Optional
from pydantic import BaseModel, Field
from app.analytics.models import RiskSeverity, AnalyticsTimeframe


class ComplianceMetricItem(BaseModel):
    date: str
    overall_compliance_pct: float
    active_patients_count: int
    completed_sessions_count: int


class ComplianceAnalyticsResponse(BaseModel):
    timeframe: str
    average_compliance_pct: float
    total_active_patients: int
    high_compliance_patients_count: int # >80%
    low_compliance_patients_count: int  # <50%
    timeline: List[ComplianceMetricItem]


class MissionCategorySuccess(BaseModel):
    category_name: str
    total_assigned: int
    total_completed: int
    completion_rate_pct: float
    average_score: float


class MissionSuccessResponse(BaseModel):
    timeframe: str
    total_missions_assigned: int
    total_missions_completed: int
    overall_success_rate_pct: float
    average_task_score: float
    category_breakdown: List[MissionCategorySuccess]


class DailyUsageChannel(BaseModel):
    channel: str # "AI-HABIT (Camera)", "AI-CIMT (IMU)"
    total_hours_logged: float
    average_session_minutes: float
    session_count: int


class DailyUsageSummaryResponse(BaseModel):
    timeframe: str
    total_therapy_hours: float
    daily_average_hours_per_patient: float
    channels: List[DailyUsageChannel]


class LearnedNonUseRiskItem(BaseModel):
    risk_id: uuid.UUID
    patient_id: uuid.UUID
    patient_name: str
    severity: RiskSeverity
    risk_factor: str
    affected_arm_use_pct: float
    bilateral_symmetry_pct: float
    detected_at: str
    recommendation: str
    is_resolved: bool


class NonUseRiskResponse(BaseModel):
    high_risk_count: int
    moderate_risk_count: int
    low_risk_count: int
    active_risk_flags: List[LearnedNonUseRiskItem]


class GlobalDashboardAnalytics(BaseModel):
    total_registered_patients: int
    total_active_this_week: int
    average_weekly_compliance_pct: float
    overall_mission_success_rate_pct: float
    total_therapy_hours_logged: float
    active_learned_nonuse_alerts: int
    top_improving_metric: str
    system_health_status: str