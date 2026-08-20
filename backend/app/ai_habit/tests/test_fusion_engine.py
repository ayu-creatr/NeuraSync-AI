"""
Unit tests for Phase 11: AI-HABIT Sensor Fusion Engine
"""
import unittest
from app.vision.schemas import VisionResult, HandLandmarks, Landmark, PoseLandmark, DetectedObject
from app.imu.schemas import MotionAnalysisResult
from app.ai_habit.schemas import AIHABITEvaluationRequest
from app.ai_habit.fusion_engine import (
    calculate_hand_object_distance,
    detect_posture_compensation,
    calculate_bimanual_participation,
    evaluate_ai_habit_session
)


class TestAIHABITFusionEngine(unittest.TestCase):

    def setUp(self):
        self.landmarks = [
            Landmark(x=0.5, y=0.5, z=0.0, visibility=1.0),
            Landmark(x=0.52, y=0.48, z=0.0, visibility=1.0)
        ]
        self.hands = [
            HandLandmarks(handedness="Right", landmarks=self.landmarks),
            HandLandmarks(handedness="Left", landmarks=self.landmarks)
        ]
        self.objects = [
            DetectedObject(label="cup", confidence=0.85, bbox=[0.4, 0.4, 0.6, 0.6])
        ]
        self.pose_landmarks = [
            PoseLandmark(index=11, name="left_shoulder", x=0.4, y=0.3, visibility=0.9),
            PoseLandmark(index=12, name="right_shoulder", x=0.6, y=0.3, visibility=0.9)
        ]
        self.vision = VisionResult(
            hands=self.hands,
            pose_landmarks=self.pose_landmarks,
            detected_objects=self.objects,
            frame_width=640,
            frame_height=480,
            processing_time_ms=25.0
        )
        self.imu = MotionAnalysisResult(
            active_duration_sec=3.0,
            max_acceleration=2.5,
            mean_velocity=0.4,
            peak_velocity=0.8,
            smoothness_score=75.0,
            repetition_count=4,
            symmetry_index=0.82,
            movement_quality_score=80.0
        )

    def test_hand_object_distance_detection(self):
        detected, dist = calculate_hand_object_distance(self.hands, self.objects, target_object="cup")
        self.assertTrue(detected)
        self.assertIsNotNone(dist)
        self.assertLess(dist, 0.18)

    def test_posture_compensation_detection(self):
        # Level shoulders -> No compensation
        comp = detect_posture_compensation(self.pose_landmarks)
        self.assertFalse(comp)

        # Uneven shoulders (shoulder hiking) -> Compensation detected
        uneven_pose = [
            PoseLandmark(index=11, name="left_shoulder", x=0.4, y=0.2, visibility=0.9),
            PoseLandmark(index=12, name="right_shoulder", x=0.6, y=0.35, visibility=0.9)
        ]
        comp_uneven = detect_posture_compensation(uneven_pose)
        self.assertTrue(comp_uneven)

    def test_bimanual_participation(self):
        participation = calculate_bimanual_participation(self.imu, self.hands, affected_arm="right")
        self.assertGreaterEqual(participation, 80.0)

    def test_evaluate_ai_habit_session(self):
        req = AIHABITEvaluationRequest(
            session_id=None,
            activity_id="cup_reach",
            target_object="cup",
            affected_arm="right",
            vision_data=self.vision,
            imu_analysis=self.imu
        )
        result = evaluate_ai_habit_session(req)

        self.assertGreaterEqual(result.overall_score, 70.0)
        self.assertEqual(result.completion_status, "COMPLETED")
        self.assertTrue(result.object_interaction_detected)
        self.assertFalse(result.compensation_detected)
        self.assertEqual(len(result.clinical_feedback), 4)


if __name__ == '__main__':
    unittest.main()
