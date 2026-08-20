"""
NeuraAI Reports & Longitudinal Clinical Intelligence Schemas Module
Phase 14: Defines request, response, and data models for document vault,
clinical parsing, metric normalization, trend analysis, discrepancy alerts,
and pre-visit longitudinal intelligence summaries.
"""
import uuid
from datetime import datetime
from enum import Enum
from typing import List, Optional, Dict, Any
from pydantic import BaseModel, Field


class ReportType(str, Enum):
    CLINICAL_SUMMARY = "clinical_summary"
    PHYSICIAN_NOTE = "physician_note"
    THERAPIST_EVALUATION = "therapist_evaluation"
    PROGRESS_REPORT = "progress_report"
    DISCHARGE_SUMMARY = "discharge_summary"
    OTHER = "other"


class MetricSource(str, Enum):
    CLINICAL_REPORT = "clinical_report"
    AI_HABIT = "ai_habit"
    AI_CIMT = "ai_cimt"
    AI_VISION = "ai_vision"
    IMU = "imu"


class TrendDirection(str, Enum):
    IMPROVING = "IMPROVING"
    STABLE = "STABLE"
    DECLINING = "DECLINING"
    PLATEAU = "PLATEAU"


class ExtractedMetric(BaseModel):
    """Canonical metric extracted from clinical report or AI module."""
    metric_name: str = Field(..., description="Canonical metric identifier e.g. 'shoulder_rom', 'pain_score'")
    value: float = Field(..., description="Numeric value")
    unit: str = Field(..., description="Unit of measurement e.g. 'degrees', '/10', '%'")
    source_text: Optional[str] = Field(None, description="Original verbatim text snippet from document")
    confidence: float = Field(default=1.0, description="Extraction confidence score (0.0 to 1.0)")


class ParsedReportData(BaseModel):
    """Parsed structured clinical report document contents."""
    report_title: str
    doctor_name: Optional[str] = None
    report_date: str = Field(..., description="ISO format date YYYY-MM-DD")
    report_type: ReportType = ReportType.CLINICAL_SUMMARY
    diagnosis: Optional[str] = None
    key_findings: List[str] = Field(default_factory=list)
    recommendations: List[str] = Field(default_factory=list)
    therapy_directives: List[str] = Field(default_factory=list)
    extracted_metrics: List[ExtractedMetric] = Field(default_factory=list)
    summary: str = Field(..., description="Executive summary of the clinical report")


class ReportUploadResponse(BaseModel):
    """Response returned upon uploading and processing a report."""
    report_id: uuid.UUID
    patient_id: uuid.UUID
    file_name: str
    file_type: str
    file_size: int
    uploaded_at: str
    parsed_data: ParsedReportData


class ReportVaultEntry(BaseModel):
    """Metadata item in patient document vault."""
    report_id: uuid.UUID
    patient_id: uuid.UUID
    file_name: str
    file_type: str
    file_size: int
    report_type: ReportType
    report_date: str
    uploaded_at: str
    summary_snippet: str
    extracted_metrics_count: int


class MetricRecord(BaseModel):
    """Unified canonical representation of a metric datapoint from any source."""
    record_id: str
    patient_id: uuid.UUID
    metric_name: str
    value: float
    unit: str
    source: MetricSource
    recorded_at: str = Field(..., description="ISO datetime string")
    confidence: float = 1.0
    source_id: Optional[str] = Field(None, description="report_id or session_id reference")


class PreVisitMetricSummary(BaseModel):
    """Metric comparison row for 'Since Last Visit' table."""
    metric_name: str
    display_name: str
    previous_value: float
    current_value: float
    absolute_change: float
    percentage_change: float
    unit: str
    trend_direction: TrendDirection
    interpretation: str = Field(..., description="Observational interpretation")
    data_sources: List[MetricSource]


class DiscrepancyAlert(BaseModel):
    """Discrepancy flag between clinical report and AI measurements."""
    metric_name: str
    display_name: str
    clinical_value: float
    ai_value: float
    difference_percentage: float
    alert_message: str
    severity: str = Field(default="MODERATE", description="'LOW', 'MODERATE', or 'HIGH'")


class AttentionFlag(BaseModel):
    """Item flagged in 'What Needs Attention' requiring clinician review."""
    flag_id: str
    category: str = Field(..., description="e.g. 'DISCREPANCY', 'PLATEAU', 'DETERIORATION', 'ASYMMETRY'")
    title: str
    description: str
    severity: str = Field(default="MODERATE", description="'LOW', 'MODERATE', or 'HIGH'")


class TrendPoint(BaseModel):
    """Datapoint for recovery trajectory timeline graphs."""
    date_str: str
    metric_name: str
    value: float
    source: MetricSource
    display_source: str


class LongitudinalIntelligenceResponse(BaseModel):
    """Full Pre-Visit Clinical Intelligence response payload."""
    patient_id: uuid.UUID
    patient_name: str
    evaluation_window_weeks: int
    last_visit_date: str
    current_evaluation_date: str
    since_last_visit_summary: List[PreVisitMetricSummary]
    what_changed: List[str]
    what_needs_attention: List[AttentionFlag]
    discrepancies: List[DiscrepancyAlert]
    recovery_trajectory_points: Dict[str, List[TrendPoint]]
    data_coverage: Dict[str, Any]
    generated_at: str
