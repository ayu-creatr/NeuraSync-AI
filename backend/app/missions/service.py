"""
NeuraAI Missions Service Module
Handles business logic for generating daily missions and managing sessions.
"""
import uuid
import random
from typing import List, Optional
from datetime import date, datetime, timezone
from app.missions.repository import MissionRepository
from app.missions.models import Mission, MissionSession, MissionStatus, MissionDifficulty, SessionStatus


class MissionService:
    def __init__(self, repo: MissionRepository):
        self.repo = repo

    async def generate_daily_missions(self, patient_id: uuid.UUID) -> List[Mission]:
        """
        Generates 3 default daily missions for the patient:
        - 1 Easy activity
        - 1 Medium activity
        - 1 Hard activity
        """
        today = date.today()
        existing = await self.repo.get_today_missions(patient_id, today)
        if existing:
            return existing

        # Mock activities mapped from Phase 4
        easy_act_id = uuid.UUID("a1111111-1111-1111-1111-111111111111")
        med_act_id = uuid.UUID("a2222222-2222-2222-2222-222222222222")
        hard_act_id = uuid.UUID("a3333333-3333-3333-3333-333333333333")

        missions_to_create = [
            Mission(
                patient_id=patient_id,
                activity_id=easy_act_id,
                assigned_date=today,
                difficulty=MissionDifficulty.EASY,
                status=MissionStatus.PENDING
            ),
            Mission(
                patient_id=patient_id,
                activity_id=med_act_id,
                assigned_date=today,
                difficulty=MissionDifficulty.MEDIUM,
                status=MissionStatus.PENDING
            ),
            Mission(
                patient_id=patient_id,
                activity_id=hard_act_id,
                assigned_date=today,
                difficulty=MissionDifficulty.HARD,
                status=MissionStatus.PENDING
            )
        ]

        created_missions = []
        for m in missions_to_create:
            created = await self.repo.create_mission(m)
            created_missions.append(created)

        return created_missions

    async def start_session(self, mission_id: uuid.UUID) -> Optional[MissionSession]:
        mission = await self.repo.get_by_id(mission_id)
        if not mission:
            return None

        mission.status = MissionStatus.IN_PROGRESS
        
        session = MissionSession(
            mission_id=mission_id,
            status=SessionStatus.ACTIVE,
            started_at=datetime.now(timezone.utc)
        )
        created_session = await self.repo.create_session(session)
        await self.repo.update()
        return created_session

    async def complete_session(self, session_id: uuid.UUID, score: Optional[float] = None) -> Optional[MissionSession]:
        session = await self.repo.get_session_by_id(session_id)
        if not session or session.status != SessionStatus.ACTIVE:
            return None

        # Simulate score between 75 and 95 if not provided
        final_score = score if score is not None else float(random.randint(75, 98))
        
        session.status = SessionStatus.COMPLETED
        session.completed_at = datetime.now(timezone.utc)
        session.score = final_score

        # Update parent mission status
        if session.mission:
            session.mission.status = MissionStatus.COMPLETED

        await self.repo.update()
        return session
