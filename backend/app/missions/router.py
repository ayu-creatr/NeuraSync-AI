"""
NeuraAI Missions Router Module
Exposes endpoints to retrieve and track daily missions and sessions.
"""
import uuid
from datetime import date, datetime, timezone
from typing import List, Optional
from fastapi import APIRouter, Depends, HTTPException, status
from app.missions.schemas import MissionResponse, MissionSessionResponse, MissionSessionComplete
from app.missions.models import MissionStatus, MissionDifficulty, SessionStatus
from app.auth.dependencies import get_current_token_payload
from app.common.response import APIResponse

missions_router = APIRouter()

# In-memory mock database for missions and sessions
MOCK_MISSIONS = [
    {
        "id": uuid.UUID("d1111111-1111-1111-1111-111111111111"),
        "patient_id": uuid.UUID("00000000-0000-0000-0000-000000000000"),
        "activity_id": uuid.UUID("a1111111-1111-1111-1111-111111111111"),
        "assigned_date": date.today(),
        "status": MissionStatus.COMPLETED,
        "difficulty": MissionDifficulty.EASY,
        "sessions": [
            {
                "id": uuid.UUID("e1111111-1111-1111-1111-111111111111"),
                "mission_id": uuid.UUID("d1111111-1111-1111-1111-111111111111"),
                "started_at": datetime.now(timezone.utc),
                "completed_at": datetime.now(timezone.utc),
                "score": 92.0,
                "status": SessionStatus.COMPLETED
            }
        ]
    },
    {
        "id": uuid.UUID("d2222222-2222-2222-2222-222222222222"),
        "patient_id": uuid.UUID("00000000-0000-0000-0000-000000000000"),
        "activity_id": uuid.UUID("a2222222-2222-2222-2222-222222222222"),
        "assigned_date": date.today(),
        "status": MissionStatus.PENDING,
        "difficulty": MissionDifficulty.MEDIUM,
        "sessions": []
    },
    {
        "id": uuid.UUID("d3333333-3333-3333-3333-333333333333"),
        "patient_id": uuid.UUID("00000000-0000-0000-0000-000000000000"),
        "activity_id": uuid.UUID("a3333333-3333-3333-3333-333333333333"),
        "assigned_date": date.today(),
        "status": MissionStatus.PENDING,
        "difficulty": MissionDifficulty.HARD,
        "sessions": []
    }
]


@missions_router.get("/today", response_model=APIResponse[List[MissionResponse]])
async def get_today_missions(payload: dict = Depends(get_current_token_payload)):
    """Retrieves list of prescribed missions for today."""
    patient_id = uuid.UUID(payload.get("user_id", "00000000-0000-0000-0000-000000000000"))
    
    # Filter or auto-generate mock missions for the authenticated patient
    patient_missions = [m for m in MOCK_MISSIONS if m["patient_id"] == patient_id]
    
    return APIResponse.success_response(
        message="Today's missions retrieved successfully.",
        data=patient_missions
    )


@missions_router.post("/{mission_id}/start", response_model=APIResponse[MissionSessionResponse])
async def start_mission_session(
    mission_id: uuid.UUID,
    payload: dict = Depends(get_current_token_payload)
):
    """Starts a new active session for a mission."""
    for mission in MOCK_MISSIONS:
        if mission["id"] == mission_id:
            mission["status"] = MissionStatus.IN_PROGRESS
            new_session = {
                "id": uuid.uuid4(),
                "mission_id": mission_id,
                "started_at": datetime.now(timezone.utc),
                "completed_at": None,
                "score": None,
                "status": SessionStatus.ACTIVE
            }
            mission["sessions"].append(new_session)
            return APIResponse.success_response(
                message="Mission session started.",
                data=new_session
            )
    raise HTTPException(status_code=404, detail="Mission not found.")


@missions_router.post("/sessions/{session_id}/complete", response_model=APIResponse[MissionSessionResponse])
async def complete_mission_session(
    session_id: uuid.UUID,
    req: MissionSessionComplete,
    payload: dict = Depends(get_current_token_payload)
):
    """Ends/completes the active session and updates score."""
    for mission in MOCK_MISSIONS:
        for session in mission["sessions"]:
            if session["id"] == session_id and session["status"] == SessionStatus.ACTIVE:
                session["status"] = SessionStatus.COMPLETED
                session["completed_at"] = datetime.now(timezone.utc)
                session["score"] = req.score
                mission["status"] = MissionStatus.COMPLETED
                return APIResponse.success_response(
                    message="Mission session completed.",
                    data=session
                )
    raise HTTPException(status_code=404, detail="Active session not found.")
