"""
NeuraAI Vision Module - Schemas
Response models for Computer Vision pipeline outputs.
"""
from typing import List, Optional
from pydantic import BaseModel, Field


class Landmark(BaseModel):
    """A single landmark point (normalized 0.0–1.0 coordinates)."""
    x: float
    y: float
    z: float = 0.0
    visibility: float = 1.0


class DetectedObject(BaseModel):
    """A YOLO-detected object with bounding box."""
    label: str
    confidence: float
    # Normalized bounding box [x1, y1, x2, y2] (0.0–1.0)
    bbox: List[float] = Field(default_factory=list)


class HandLandmarks(BaseModel):
    """Landmarks for one detected hand."""
    handedness: str = "Unknown"  # "Left" or "Right"
    landmarks: List[Landmark] = Field(default_factory=list)


class PoseLandmark(BaseModel):
    """A single pose landmark with index."""
    index: int
    name: str
    x: float
    y: float
    z: float = 0.0
    visibility: float = 1.0


class VisionResult(BaseModel):
    """Aggregated result from one analyzed frame."""
    hands: List[HandLandmarks] = Field(default_factory=list)
    pose_landmarks: List[PoseLandmark] = Field(default_factory=list)
    detected_objects: List[DetectedObject] = Field(default_factory=list)
    frame_width: int = 0
    frame_height: int = 0
    processing_time_ms: float = 0.0
