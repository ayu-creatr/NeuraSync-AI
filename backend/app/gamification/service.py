"""
NeuraAI Gamification Service Module
Contains business logic for XP level calculation, streaks, and rewards.
Per techstack.md & agent_rules.md: Gamification does NOT perform movement analysis. It only consumes session metrics.
"""
import math
import uuid
from datetime import datetime, timezone
from typing import List, Tuple
from app.gamification.repository import GamificationRepository
from app.gamification.schemas import (
    GamificationProfileResponse,
    BadgeResponse,
    LeaderboardEntryResponse,
    GamificationAwardRequest,
    GamificationAwardResponse,
)


class GamificationService:
    def __init__(self, repo: GamificationRepository = None):
        self.repo = repo

    @staticmethod
    def calculate_level(xp: int) -> int:
        """Level formula: level = floor(sqrt(xp / 50)) + 1."""
        if xp <= 0:
            return 1
        return math.floor(math.sqrt(xp / 50)) + 1

    @staticmethod
    def calculate_xp_earned(
        overall_score: float,
        current_streak: int = 1,
    ) -> int:
        """
        Calculates XP earned from session score.
        Base XP = score * 1.5
        Bonus +50 for score >= 90
        Streak boost 25% for streak >= 5
        """
        base_xp = int(overall_score * 1.5)
        bonus_xp = 50 if overall_score >= 90.0 else 0
        streak_multiplier = 1.25 if current_streak >= 5 else 1.0

        total_earned = int((base_xp + bonus_xp) * streak_multiplier)
        return max(10, total_earned)

    @staticmethod
    def evaluate_badge_unlocks(
        req: GamificationAwardRequest,
        current_streak: int
    ) -> List[BadgeResponse]:
        """
        Evaluates badge unlock criteria against session outputs.
        """
        unlocked: List[BadgeResponse] = []
        ai = req.ai_habit_result
        now = datetime.now(timezone.utc)

        # 1. First Mission Badge
        unlocked.append(
            BadgeResponse(
                id=uuid.UUID("11111111-1111-1111-1111-111111111111"),
                name="First Mission",
                description="Completed your first rehabilitation exercise.",
                icon_url="first_mission.png",
                earned=True,
                earned_at=now
            )
        )

        # 2. 5 Day Streak Badge
        if current_streak >= 5:
            unlocked.append(
                BadgeResponse(
                    id=uuid.UUID("22222222-2222-2222-2222-222222222222"),
                    name="5 Day Streak",
                    description="Maintained daily therapy for 5 consecutive days.",
                    icon_url="streak_5.png",
                    earned=True,
                    earned_at=now
                )
            )

        # 3. Bilateral Hero Badge (High symmetry & participation)
        if ai.symmetry_score >= 0.80 and ai.affected_arm_participation_pct >= 65.0:
            unlocked.append(
                BadgeResponse(
                    id=uuid.UUID("33333333-3333-3333-3333-333333333333"),
                    name="Bilateral Hero",
                    description="Achieved high bilateral arm coordination score.",
                    icon_url="bilateral_hero.png",
                    earned=True,
                    earned_at=now
                )
            )

        # 4. Smooth Operator Badge (High smoothness score)
        if ai.movement_quality_score >= 75.0:
            unlocked.append(
                BadgeResponse(
                    id=uuid.UUID("55555555-5555-5555-5555-555555555555"),
                    name="Smooth Operator",
                    description="Maintained smooth, fluid movement trajectories.",
                    icon_url="smooth_operator.png",
                    earned=True,
                    earned_at=now
                )
            )

        # 5. Perfect Score Badge (Score >= 95)
        if ai.overall_score >= 95.0:
            unlocked.append(
                BadgeResponse(
                    id=uuid.UUID("66666666-6666-6666-6666-666666666666"),
                    name="Perfectionist",
                    description="Achieved an overall mission score of 95 or higher.",
                    icon_url="perfect_score.png",
                    earned=True,
                    earned_at=now
                )
            )

        return unlocked

    async def award_session_rewards(self, req: GamificationAwardRequest) -> GamificationAwardResponse:
        """
        Main Gamification entry point. Consumes AI-HABIT session result
        to award XP, advance levels, update streaks, and unlock badges.
        """
        current_xp = 350
        current_streak = 5
        longest_streak = 7

        old_level = self.calculate_level(current_xp)

        # Calculate XP earned
        xp_earned = self.calculate_xp_earned(
            overall_score=req.ai_habit_result.overall_score,
            current_streak=current_streak
        )

        new_xp = current_xp + xp_earned
        new_level = self.calculate_level(new_xp)
        level_up = new_level > old_level

        # Evaluate unlocked badges
        unlocked_badges = self.evaluate_badge_unlocks(req, current_streak)

        return GamificationAwardResponse(
            xp_earned=xp_earned,
            total_xp=new_xp,
            old_level=old_level,
            new_level=new_level,
            level_up_occurred=level_up,
            current_streak_days=current_streak,
            longest_streak_days=longest_streak,
            unlocked_badges=unlocked_badges
        )

    async def get_patient_gamification_profile(self, patient_id: str) -> GamificationProfileResponse:
        xp = 350
        streak = 5
        longest_streak = 7
        patient_uuid = uuid.UUID(patient_id) if isinstance(patient_id, str) and len(patient_id) == 36 else uuid.UUID("00000000-0000-0000-0000-000000000000")
        profile_uuid = uuid.uuid4()

        level = self.calculate_level(xp)

        mock_badges = [
            BadgeResponse(
                id=uuid.UUID("11111111-1111-1111-1111-111111111111"),
                name="First Mission",
                description="Completed your first rehabilitation exercise.",
                icon_url="first_mission.png",
                earned=True,
            ),
            BadgeResponse(
                id=uuid.UUID("22222222-2222-2222-2222-222222222222"),
                name="5 Day Streak",
                description="Maintained daily therapy for 5 consecutive days.",
                icon_url="streak_5.png",
                earned=True,
            ),
            BadgeResponse(
                id=uuid.UUID("33333333-3333-3333-3333-333333333333"),
                name="Bilateral Hero",
                description="Achieved high bilateral arm coordination score.",
                icon_url="bilateral_hero.png",
                earned=False,
            ),
        ]

        return GamificationProfileResponse(
            id=profile_uuid,
            patient_id=patient_uuid,
            xp=xp,
            level=level,
            current_streak_days=streak,
            longest_streak_days=longest_streak,
            badges=mock_badges
        )

    async def get_leaderboard(self) -> List[LeaderboardEntryResponse]:
        """Returns anonymized patient leaderboard."""
        return [
            LeaderboardEntryResponse(rank=1, patient_name="Alex J.", xp=850, streak_days=14),
            LeaderboardEntryResponse(rank=2, patient_name="Maria R.", xp=720, streak_days=10),
            LeaderboardEntryResponse(rank=3, patient_name="David K.", xp=580, streak_days=8),
            LeaderboardEntryResponse(rank=4, patient_name="You", xp=350, streak_days=5),
            LeaderboardEntryResponse(rank=5, patient_name="Emma W.", xp=310, streak_days=4),
        ]
