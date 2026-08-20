"""
Unit tests for Phase 12: Gamification Integration Engine
"""
import unittest
import uuid
import asyncio
from app.ai_habit.schemas import AIHABITEvaluationResult
from app.gamification.schemas import GamificationAwardRequest
from app.gamification.service import GamificationService


class TestGamificationService(unittest.TestCase):

    def setUp(self):
        self.service = GamificationService()
        self.ai_result = AIHABITEvaluationResult(
            overall_score=88.5,
            completion_status="COMPLETED",
            object_interaction_detected=True,
            affected_arm_participation_pct=72.0,
            compensation_detected=False,
            symmetry_score=0.85,
            movement_quality_score=82.0,
            repetition_count=5,
            min_hand_object_distance=0.08,
            clinical_feedback=["Great job!"]
        )

    def test_level_calculation(self):
        self.assertEqual(GamificationService.calculate_level(0), 1)
        self.assertEqual(GamificationService.calculate_level(49), 1)
        self.assertEqual(GamificationService.calculate_level(50), 2)
        self.assertEqual(GamificationService.calculate_level(200), 3)  # floor(sqrt(4)) + 1 = 3
        self.assertEqual(GamificationService.calculate_level(450), 4)  # floor(sqrt(9)) + 1 = 4

    def test_xp_earned_calculation(self):
        # Base score 88.5 -> base_xp = int(88.5 * 1.5) = 132
        # Streak 5 -> 1.25 multiplier -> 132 * 1.25 = 165
        xp = GamificationService.calculate_xp_earned(overall_score=88.5, current_streak=5)
        self.assertGreaterEqual(xp, 160)

        # Perfect score 95 -> base 142 + 50 bonus = 192 -> * 1.25 = 240
        xp_perfect = GamificationService.calculate_xp_earned(overall_score=95.0, current_streak=5)
        self.assertGreaterEqual(xp_perfect, 230)

    def test_award_session_rewards(self):
        req = GamificationAwardRequest(
            patient_id=uuid.uuid4(),
            session_id=uuid.uuid4(),
            activity_id="towel_fold",
            ai_habit_result=self.ai_result
        )
        
        loop = asyncio.get_event_loop()
        res = loop.run_until_complete(self.service.award_session_rewards(req))

        self.assertGreater(res.xp_earned, 0)
        self.assertGreater(res.total_xp, 350)
        self.assertGreaterEqual(res.new_level, res.old_level)
        self.assertTrue(len(res.unlocked_badges) >= 2)


if __name__ == '__main__':
    unittest.main()
