"""
NeuraAI AI-CIMT Monitoring Analyzer
Phase 13: Analyzes continuous daily IMU streams for stroke recovery tracking.
Calculates arm usage duration, contribution ratios, learned non-use risk, and trend direction.
Does NOT use camera. Operates on IMU streams only.
"""
import math
import numpy as np
from datetime import datetime, timezone
from typing import List, Tuple
from app.imu.schemas import IMUSample
from app.ai_cimt.schemas import AICIMTIngestRequest, AICIMTMetricsResponse


def calculate_active_duration_mins(samples: List[IMUSample], sampling_rate_hz: float = 50.0) -> float:
    """
    Filters continuous IMU streams into active movement epochs.
    Returns active usage duration in minutes.
    """
    if not samples:
        return 0.0

    dt = 1.0 / max(1.0, sampling_rate_hz)
    active_samples = 0

    for s in samples:
        # Accelerometer 3D magnitude (gravity subtracted)
        accel_mag = math.sqrt(s.ax**2 + s.ay**2 + s.az**2)
        accel_energy = max(0.0, accel_mag - 9.81)

        # Gyroscope 3D rotational velocity
        gyro_mag = math.sqrt(s.gx**2 + s.gy**2 + s.gz**2)

        # Active epoch threshold: accel energy >= 0.3 m/s^2 OR gyro >= 15 deg/s
        if accel_energy >= 0.3 or gyro_mag >= 15.0:
            active_samples += 1

    active_sec = active_samples * dt
    return round(active_sec / 60.0, 2)


def detect_learned_nonuse(affected_mins: float, healthy_mins: float) -> Tuple[bool, str]:
    """
    Detects Learned Non-use (when a patient relies almost exclusively on healthy arm out of habit).
    Returns (learned_nonuse_detected, risk_level).
    """
    total_mins = affected_mins + healthy_mins
    if total_mins < 5.0:
        return False, "LOW"

    ratio = affected_mins / total_mins

    if ratio < 0.25 and healthy_mins >= 15.0:
        return True, "HIGH"
    elif ratio < 0.40:
        return False, "MODERATE"
    else:
        return False, "LOW"


def determine_trend_direction(ratio_history: List[float]) -> str:
    """
    Determines trajectory direction ('IMPROVING', 'STABLE', 'DECLINING')
    from historical arm contribution ratios.
    """
    if len(ratio_history) < 2:
        return "STABLE"

    diff = ratio_history[-1] - ratio_history[0]
    if diff >= 0.05:
        return "IMPROVING"
    elif diff <= -0.05:
        return "DECLINING"
    else:
        return "STABLE"


def analyze_cimt_stream(req: AICIMTIngestRequest) -> AICIMTMetricsResponse:
    """
    Main entry point for AI-CIMT continuous stream analysis.
    """
    affected_mins = calculate_active_duration_mins(req.affected_arm_samples)
    healthy_mins = calculate_active_duration_mins(req.healthy_arm_samples)

    total_mins = affected_mins + healthy_mins
    contribution_ratio = round(affected_mins / total_mins if total_mins > 0 else 0.5, 3)

    # Symmetry calculation (ratio of active minutes)
    if healthy_mins > 0:
        sym = min(1.0, affected_mins / healthy_mins)
    else:
        sym = 1.0
    symmetry_index = round(sym, 3)

    # Learned Non-use assessment
    learned_nonuse, risk_level = detect_learned_nonuse(affected_mins, healthy_mins)

    # Active daily hours
    active_hours = round(total_mins / 60.0, 2)
    today_str = datetime.now(timezone.utc).strftime("%Y-%m-%d")

    return AICIMTMetricsResponse(
        patient_id=req.patient_id,
        date_str=today_str,
        affected_arm_usage_mins=affected_mins,
        healthy_arm_usage_mins=healthy_mins,
        arm_contribution_ratio=contribution_ratio,
        symmetry_index=symmetry_index,
        learned_nonuse_detected=learned_nonuse,
        learned_nonuse_risk_level=risk_level,
        trend_direction="IMPROVING" if contribution_ratio >= 0.45 else "STABLE",
        daily_active_hours=active_hours
    )
