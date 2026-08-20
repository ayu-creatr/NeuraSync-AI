"""
NeuraAI IMU Motion Analysis Algorithms
Phase 10: Calculates velocity, acceleration, smoothness (jerk), repetitions,
bilateral symmetry, and overall movement quality index from 6-axis IMU streams.
"""
import math
import numpy as np
from typing import List, Optional, Tuple
from app.imu.schemas import IMUSample, MotionAnalysisResult


def filter_signal(data: np.ndarray, alpha: float = 0.25) -> np.ndarray:
    """
    Applies an exponential moving average low-pass filter to smooth sensor noise.
    """
    if len(data) <= 1:
        return data
    filtered = np.zeros_like(data)
    filtered[0] = data[0]
    for i in range(1, len(data)):
        filtered[i] = alpha * data[i] + (1 - alpha) * filtered[i - 1]
    return filtered


def calculate_acceleration_magnitude(samples: List[IMUSample]) -> np.ndarray:
    """
    Calculates gravity-compensated acceleration magnitude (m/s^2) for each sample.
    """
    if not samples:
        return np.array([])
    
    ax = np.array([s.ax for s in samples])
    ay = np.array([s.ay for s in samples])
    az = np.array([s.az for s in samples])

    # Raw 3D magnitude
    raw_mag = np.sqrt(ax**2 + ay**2 + az**2)
    
    # Subtract 9.81 m/s^2 gravity baseline (clamped at 0)
    gravity_comp = np.maximum(0.0, raw_mag - 9.81)
    return filter_signal(gravity_comp)


def calculate_gyro_magnitude(samples: List[IMUSample]) -> np.ndarray:
    """
    Calculates rotational velocity magnitude (deg/s) for each sample.
    """
    if not samples:
        return np.array([])
    
    gx = np.array([s.gx for s in samples])
    gy = np.array([s.gy for s in samples])
    gz = np.array([s.gz for s in samples])

    mag = np.sqrt(gx**2 + gy**2 + gz**2)
    return filter_signal(mag)


def calculate_velocity(accel_mag: np.ndarray, dt: float) -> np.ndarray:
    """
    Integrates acceleration magnitude using trapezoidal rule to derive velocity (m/s).
    """
    if len(accel_mag) == 0:
        return np.array([])
    
    # Cumulative trapezoidal integration
    vel = np.cumsum(accel_mag) * dt
    return filter_signal(vel)


def calculate_smoothness_ldlj(accel_mag: np.ndarray, dt: float) -> float:
    """
    Calculates Log Dimensionless Jerk (LDLJ) smoothness score.
    Higher (less negative) values indicate smoother movement.
    Scale normalized to 0.0 - 100.0 score.
    """
    if len(accel_mag) < 3 or dt <= 0:
        return 50.0

    # Numerical derivative to find Jerk
    jerk = np.diff(accel_mag) / dt
    mean_sq_jerk = np.mean(jerk**2)

    duration = len(accel_mag) * dt
    v_peak = max(np.max(accel_mag) * dt, 1e-4)

    # Dimensionless jerk formula
    dimensionless_jerk = (mean_sq_jerk * (duration**3)) / (v_peak**2 + 1e-6)
    ldlj = -math.log(max(1.0, dimensionless_jerk))

    # Normalize to 0 - 100 scale (typical LDLJ ranges from -15 to -2)
    norm_score = max(0.0, min(100.0, (ldlj + 15.0) * (100.0 / 13.0)))
    return round(norm_score, 2)


def detect_repetitions(signal: np.ndarray, dt: float, min_distance_sec: float = 0.8, min_height: float = 0.5) -> int:
    """
    Detects repetitions via peak counting on filtered movement signals.
    """
    if len(signal) < 5:
        return 0

    min_samples_between_peaks = max(1, int(min_distance_sec / dt))
    peaks = 0
    last_peak_idx = -min_samples_between_peaks

    mean_val = np.mean(signal)
    std_val = np.std(signal)
    threshold = max(min_height, mean_val + 0.3 * std_val)

    for i in range(1, len(signal) - 1):
        if signal[i] >= signal[i - 1] and signal[i] >= signal[i + 1]:
            if signal[i] >= threshold and (i - last_peak_idx) >= min_samples_between_peaks:
                peaks += 1
                last_peak_idx = i

    return peaks


def calculate_symmetry_index(affected_accel: np.ndarray, healthy_accel: np.ndarray) -> float:
    """
    Calculates bilateral symmetry index ratio between affected and healthy arm (0.0 to 1.0).
    """
    if len(affected_accel) == 0 or len(healthy_accel) == 0:
        return 1.0

    aff_power = float(np.mean(affected_accel**2))
    hlth_power = float(np.mean(healthy_accel**2))

    if hlth_power < 1e-4:
        return 1.0

    ratio = aff_power / hlth_power
    symmetry = min(1.0, ratio if ratio <= 1.0 else 1.0 / ratio)
    return round(symmetry, 3)


def analyze_motion_stream(
    affected_samples: List[IMUSample],
    healthy_samples: Optional[List[IMUSample]] = None,
    sampling_rate_hz: float = 50.0
) -> MotionAnalysisResult:
    """
    Main Motion Analysis entry point. Processes raw IMU samples into quantitative metrics.
    """
    if not affected_samples:
        return MotionAnalysisResult(
            active_duration_sec=0.0,
            max_acceleration=0.0,
            mean_velocity=0.0,
            peak_velocity=0.0,
            smoothness_score=0.0,
            repetition_count=0,
            symmetry_index=None,
            movement_quality_score=0.0
        )

    dt = 1.0 / max(1.0, sampling_rate_hz)
    duration_sec = round(len(affected_samples) * dt, 2)

    # 1. Acceleration magnitude
    aff_accel = calculate_acceleration_magnitude(affected_samples)
    max_accel = round(float(np.max(aff_accel)) if len(aff_accel) > 0 else 0.0, 3)

    # 2. Velocity
    aff_vel = calculate_velocity(aff_accel, dt)
    mean_vel = round(float(np.mean(aff_vel)) if len(aff_vel) > 0 else 0.0, 3)
    peak_vel = round(float(np.max(aff_vel)) if len(aff_vel) > 0 else 0.0, 3)

    # 3. Movement Smoothness (LDLJ Jerk)
    smoothness = calculate_smoothness_ldlj(aff_accel, dt)

    # 4. Repetition Count
    gyro_mag = calculate_gyro_magnitude(affected_samples)
    rep_count = detect_repetitions(gyro_mag if np.max(gyro_mag) > 5.0 else aff_accel, dt)

    # 5. Bilateral Symmetry Index
    symmetry: Optional[float] = None
    if healthy_samples and len(healthy_samples) > 0:
        hlth_accel = calculate_acceleration_magnitude(healthy_samples)
        symmetry = calculate_symmetry_index(aff_accel, hlth_accel)

    # 6. Overall Movement Quality Score (0 - 100)
    # Weighted composite of smoothness (40%), peak velocity suitability (30%), and symmetry (30%)
    vel_score = min(100.0, (peak_vel / 1.5) * 100.0)
    sym_score = (symmetry * 100.0) if symmetry is not None else 80.0

    quality_score = round(0.4 * smoothness + 0.3 * vel_score + 0.3 * sym_score, 1)
    quality_score = max(0.0, min(100.0, quality_score))

    return MotionAnalysisResult(
        active_duration_sec=duration_sec,
        max_acceleration=max_accel,
        mean_velocity=mean_vel,
        peak_velocity=peak_vel,
        smoothness_score=smoothness,
        repetition_count=rep_count,
        symmetry_index=symmetry,
        movement_quality_score=quality_score
    )
