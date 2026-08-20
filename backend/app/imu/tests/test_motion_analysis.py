"""
Unit tests for Phase 10: Motion Analysis Algorithms (Standard library / unittest)
"""
import math
import unittest
from app.imu.schemas import IMUSample, IMUStreamAnalysisRequest
from app.imu.motion_analysis import (
    calculate_acceleration_magnitude,
    calculate_velocity,
    calculate_smoothness_ldlj,
    detect_repetitions,
    calculate_symmetry_index,
    analyze_motion_stream
)


def generate_mock_imu_samples(num_samples: int = 100, is_active: bool = True) -> list:
    samples = []
    for i in range(num_samples):
        t = i * 20.0  # 50 Hz -> 20ms steps
        if is_active:
            ax = 9.81 + 2.0 * math.sin(i * 0.2)
            ay = 0.5 * float(i % 10)
            az = 0.2
            gx = abs(50.0 * math.sin(i * 0.3))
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


class TestMotionAnalysis(unittest.TestCase):

    def test_acceleration_magnitude(self):
        samples = generate_mock_imu_samples(num_samples=50, is_active=True)
        accel = calculate_acceleration_magnitude(samples)
        self.assertEqual(len(accel), 50)
        self.assertGreaterEqual(float(accel[0]), 0.0)

    def test_velocity_integration(self):
        samples = generate_mock_imu_samples(num_samples=50, is_active=True)
        accel = calculate_acceleration_magnitude(samples)
        vel = calculate_velocity(accel, dt=0.02)
        self.assertEqual(len(vel), 50)
        self.assertGreaterEqual(float(vel[-1]), float(vel[0]))

    def test_smoothness_ldlj(self):
        samples = generate_mock_imu_samples(num_samples=100, is_active=True)
        accel = calculate_acceleration_magnitude(samples)
        smoothness = calculate_smoothness_ldlj(accel, dt=0.02)
        self.assertTrue(0.0 <= smoothness <= 100.0)

    def test_repetition_detection(self):
        samples = generate_mock_imu_samples(num_samples=100, is_active=True)
        gyro_mag = [float((s.gx**2 + s.gy**2 + s.gz**2)**0.5) for s in samples]
        reps = detect_repetitions(gyro_mag, dt=0.02, min_distance_sec=0.4, min_height=10.0)
        self.assertGreaterEqual(reps, 1)

    def test_analyze_motion_stream(self):
        affected = generate_mock_imu_samples(num_samples=100, is_active=True)
        healthy = generate_mock_imu_samples(num_samples=100, is_active=True)
        
        res = analyze_motion_stream(
            affected_samples=affected,
            healthy_samples=healthy,
            sampling_rate_hz=50.0
        )
        
        self.assertAlmostEqual(res.active_duration_sec, 2.0, delta=0.1)
        self.assertGreater(res.max_acceleration, 0.0)
        self.assertGreaterEqual(res.mean_velocity, 0.0)
        self.assertGreaterEqual(res.smoothness_score, 0.0)
        self.assertIsNotNone(res.symmetry_index)
        self.assertTrue(0.0 <= res.symmetry_index <= 1.0)
        self.assertTrue(0.0 <= res.movement_quality_score <= 100.0)


if __name__ == '__main__':
    unittest.main()
