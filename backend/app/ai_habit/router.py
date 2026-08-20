"""
NeuraAI AI-HABIT Router Module
Exposes endpoints for Phase 11 AI-HABIT Sensor Fusion evaluation.
"""
from fastapi import APIRouter, Depends, HTTPException, status
from app.ai_habit.schemas import AIHABITEvaluationRequest, AIHABITEvaluationResult
from app.ai_habit.fusion_engine import evaluate_ai_habit_session
from app.auth.dependencies import get_current_token_payload
from app.common.response import APIResponse

ai_habit_router = APIRouter()


@ai_habit_router.post("/evaluate", response_model=APIResponse[AIHABITEvaluationResult])
async def evaluate_ai_habit(
    req: AIHABITEvaluationRequest,
    payload: dict = Depends(get_current_token_payload)
):
    """
    Phase 11: Accepts fused Computer Vision (Phase 9) and IMU Motion Analysis (Phase 10) metrics.
    Returns composite mission score, completion status, posture compensation detection,
    hand-object interaction, and clinical feedback.
    """
    try:
        result = evaluate_ai_habit_session(req)
        return APIResponse.success_response(
            message=f"AI-HABIT evaluation completed. Score: {result.overall_score}/100 ({result.completion_status})",
            data=result
        )
    except Exception as e:
        return APIResponse.error_response(
            message=f"AI-HABIT evaluation failed: {str(e)}"
        )
