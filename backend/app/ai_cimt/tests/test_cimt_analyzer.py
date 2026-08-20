"""
Unit tests for Phase 13: AI-CIMT Continuous Monitoring Analyzer
"""
import unittest
import uuid
import math
from app.imu.schemas import IMUSample
from app.ai_cimt.schemas import AICIMTIngestRequest
from app.ai_cimt.cimt_analyzer import (
    calculate_active_duration_mins,
    detect_learned_nonuse,
    determine_trend_direction,
    analyze_cimt_stream
)


def generate_mock_cimt_samples(num_samples: int = 1500, active: bool = True) -> list:
    """Generates continuous IMU samples (e.g. 1500 samples at 50Hz = 30 seconds)."""
    samples = []
    for i in range(num_samples):
        t = i * 20.0
        if active:
            ax = 9.81 + 1.5 * math.sin(i * 0.1)
            ay = 0.8 * float(i % 5)
            az = 0.3
            gx = abs(30.0 * math.sin(i * 0.2))
            gy = 10.0
            gz = 5.0
        else:
            ax = 9.81
            ay = 0.0
            az = 0.0
            gx = 0.0
            gy = 0.0
            gz = 0.0

        samples.append(IMUSample(
            timestamp_ms=t,
            ax=ax, ay=ay, az=az,
            gx=gx, gy=gy, gz=gz
        ))
    return samples


class TestAICIMTAnalyzer(unittest.TestCase):

    def test_active_duration_calculation(self):
        active_samples = generate_mock_cimt_samples(num_samples=1500, active=True)
        mins = calculate_active_duration_mins(active_samples, sampling_rate_hz=50.0)
        self.assertAlmostEqual(mins, 0.5, delta=0.1)

        inactive_samples = generate_mock_cimt_samples(num_samples=1500, active=False)
        mins_inactive = calculate_active_duration_mins(inactive_samples, sampling_rate_hz=50.0)
        self.assertEqual(mins_inactive, 0.0)

    def test_learned_nonuse_detection(self):
        # Balanced usage -> Low risk
        detected, risk = detect_learned_nonuse(affected_mins=30.0, healthy_mins=40.0)
        self.assertFalse(detected)
        self.assertEqual(risk, "LOW")

        # Disproportionate usage (affected arm neglected) -> High risk
        detected_high, risk_high = detect_learned_nonuse(affected_mins=5.0, healthy_mins=50.0)
        self.assertTrue(detected_high)
        self.assertEqual(risk_high, "HIGH")

    def test_trend_direction(self):
        self.assertEqual(determine_trend_direction([0.30, 0.42]), "IMPROVING")
        self.assertEqual(determine_trend_direction([0.45, 0.32]), "DECLINING")
        self.assertEqual(determine_trend_direction([0.40, 0.41]), "STABLE")

    def test_analyze_cimt_stream(self):
        patient_id = uuid.uuid4()
        aff = generate_mock_cimt_samples(num_samples=3000, active=True)  # 60s active = 1 min
        hlth = generate_mock_cimt_samples(num_samples=3000, active=True)

        req = AICIMTIngestRequest(
            patient_id=patient_id,
            sampling_window_sec=60.0,
            affected_arm_samples=aff,
            healthy_arm_samples=hlth
        )
        res = analyze_cimt_stream(req)

        self.assertEqual(res.patient_id, patient_id)
        self.assertGreater(res.affected_arm_usage_mins, 0.0)
        self.assertGreater(res.healthy_arm_usage_mins, 0.0)
        self.assertTrue(0.0 <= res.arm_contribution_ratio <= 1.0)
        self.assertIn(res.learned_nonuse_risk_level, ["LOW", "MODERATE", "HIGH"])


if __name__ == '__main__':
    unittest.main()
