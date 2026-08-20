"""
NeuraAI AI-HABIT Service Module
Handles evaluation logic for bimanual therapy sessions by integrating Vision and IMU metrics.
"""
from app.ai_habit.schemas import AIHABITEvaluationRequest, AIHABITEvaluationResult
from app.ai_habit.fusion_engine import evaluate_ai_habit_session


class AIHABITService:
    async def evaluate_session(self, req: AIHABITEvaluationRequest) -> AIHABITEvaluationResult:
        """
        Runs Phase 11 Sensor Fusion evaluation on combined Computer Vision and IMU data.
        """
        return evaluate_ai_habit_session(req)
