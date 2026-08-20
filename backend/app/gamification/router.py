"""
NeuraAI Gamification Router Module
Exposes gamification endpoints: /profile, /leaderboard, and /award.
"""
import uuid
from typing import List
from fastapi import APIRouter, Depends, HTTPException, status
from app.gamification.schemas import (
    GamificationProfileResponse,
    LeaderboardEntryResponse,
    GamificationAwardRequest,
    GamificationAwardResponse,
)
from app.gamification.service import GamificationService
from app.auth.dependencies import get_current_token_payload
from app.common.response import APIResponse

gamification_router = APIRouter()
gamification_service = GamificationService()


@gamification_router.get("/profile", response_model=APIResponse[GamificationProfileResponse])
async def get_gamification_profile(payload: dict = Depends(get_current_token_payload)):
    """Fetches patient gamification metrics, level progress, and earned badges."""
    patient_id = payload.get("sub", "00000000-0000-0000-0000-000000000000")
    profile = await gamification_service.get_patient_gamification_profile(patient_id)
    return APIResponse.success_response(
        message="Gamification profile retrieved successfully.",
        data=profile
    )


@gamification_router.get("/leaderboard", response_model=APIResponse[List[LeaderboardEntryResponse]])
async def get_leaderboard(payload: dict = Depends(get_current_token_payload)):
    """Fetches anonymized motivational leaderboard."""
    leaderboard = await gamification_service.get_leaderboard()
    return APIResponse.success_response(
        message="Leaderboard retrieved successfully.",
        data=leaderboard
    )


@gamification_router.post("/award", response_model=APIResponse[GamificationAwardResponse], status_code=status.HTTP_200_OK)
async def award_gamification_rewards(
    req: GamificationAwardRequest,
    payload: dict = Depends(get_current_token_payload)
):
    """
    Phase 12: Awards XP, calculates level progression, evaluates badge unlocks,
    and updates streaks after an AI-HABIT mission session.
    """
    try:
        result = await gamification_service.award_session_rewards(req)
        return APIResponse.success_response(
            message=f"Earned +{result.xp_earned} XP! Total XP: {result.total_xp} (Level {result.new_level})",
            data=result
        )
    except Exception as e:
        return APIResponse.error_response(
            message=f"Gamification award processing failed: {str(e)}"
        )
