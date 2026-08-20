"""
NeuraAI IMU Database Models
Maps strictly to database_schema.md Phase 7 tables: imu_recordings.
"""
import enum
from sqlalchemy import Column, String, ForeignKey, Enum, DateTime
from sqlalchemy.orm import relationship
from datetime import datetime, timezone
from app.common.base_model import BaseModel


class ArmType(str, enum.Enum):
    AFFECTED = "affected"
    HEALTHY = "healthy"


class SensorSource(str, enum.Enum):
    PHYPHOX = "phyphox"
    ESP32 = "esp32"
    COMMERCIAL = "commercial"


class IMURecording(BaseModel):
    __tablename__ = "imu_recordings"

    mission_session_id = Column(ForeignKey("mission_sessions.id"), nullable=True)
    patient_id = Column(ForeignKey("patients.id"), nullable=False)
    arm = Column(Enum(ArmType, name="arm_type"), nullable=False)
    source = Column(Enum(SensorSource, name="sensor_source"), nullable=False)
    file_url = Column(String, nullable=False)
    recorded_at = Column(DateTime(timezone=True), default=lambda: datetime.now(timezone.utc), nullable=False)
