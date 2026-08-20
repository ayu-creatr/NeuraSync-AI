"""
NeuraAI AI-HABIT Schemas Module
Phase 11: Defines request and response models for Sensor Fusion AI Evaluation.
"""
import uuid
from typing import Optional, List
from pydantic import BaseModel, Field
from app.vision.schemas import VisionResult
from app.imu.schemas import MotionAnalysisResult


class AIHABITEvaluationRequest(BaseModel):
    """Payload sending combined Vision + IMU data for AI-HABIT session evaluation."""
    session_id: Optional[uuid.UUID] = Field(None, description="Active mission session UUID")
    activity_id: str = Field(..., description="Activity ID (e.g. towel_fold, cup_reach, bottle_grasp)")
    target_object: Optional[str] = Field(None, description="Target object label to evaluate (e.g. cup, bottle, towel)")
    affected_arm: str = Field(default="right", description="Affected arm ('left' or 'right')")
    vision_data: VisionResult = Field(..., description="Phase 9 raw Computer Vision detections")
    imu_analysis: MotionAnalysisResult = Field(..., description="Phase 10 IMU Motion Analysis metrics")


class AIHABITEvaluationResult(BaseModel):
    """Output evaluation from AI-HABIT Sensor Fusion Engine."""
    overall_score: float = Field(..., description="Composite mission score (0.0 to 100.0)")
    completion_status: str = Field(..., description="Status: 'COMPLETED', 'PARTIAL', or 'INCOMPLETE'")
    object_interaction_detected: bool = Field(..., description="True if hand-object interaction was detected by Vision")
    affected_arm_participation_pct: float = Field(..., description="Affected arm participation percentage (0.0% to 100.0%)")
    compensation_detected: bool = Field(..., description="True if shoulder/trunk posture compensation was detected")
    symmetry_score: float = Field(..., description="Bilateral arm movement symmetry score (0.0 to 1.0)")
    movement_quality_score: float = Field(..., description="Smoothness and control quality score (0.0 to 100.0)")
    repetition_count: int = Field(..., description="Completed movement repetition count")
    min_hand_object_distance: Optional[float] = Field(None, description="Normalized minimum distance between hand and target object (0.0 to 1.0)")
    clinical_feedback: List[str] = Field(default_factory=list, description="Actionable therapy feedback messages")
