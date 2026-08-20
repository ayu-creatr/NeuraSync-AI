"""
NeuraAI Analytics Models Module
Phase 18: Data models for Global Platform Analytics and Learned Non-Use Risk Detection.
"""
import uuid
import enum
from dataclasses import dataclass, field
from typing import List, Dict, Optional


class RiskSeverity(str, enum.Enum):
    LOW = "LOW"
    MODERATE = "MODERATE"
    HIGH = "HIGH"
    CRITICAL = "CRITICAL"


class AnalyticsTimeframe(str, enum.Enum):
    WEEK_1 = "7d"
    MONTH_1 = "30d"
    MONTH_3 = "90d"
    ALL_TIME = "all"


@dataclass
class StoredRiskFlag:
    risk_id: uuid.UUID
    patient_id: uuid.UUID
    patient_name: str
    severity: RiskSeverity
    risk_factor: str # e.g. "Severe Arm Asymmetry (>45%)", "Declining Bimanual Contribution"
    detected_at: str
    recommendation: str
    is_resolved: bool = False


# In-memory registry for detected clinical risks
_PLATFORM_RISK_REGISTRY: List[StoredRiskFlag] = []