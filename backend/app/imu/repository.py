"""
NeuraAI IMU Repository Module
Performs database interactions for IMU recordings.
"""
import uuid
from typing import List
from sqlalchemy.future import select
from sqlalchemy.ext.asyncio import AsyncSession
from app.imu.models import IMURecording


class IMURecordingRepository:
    def __init__(self, db: AsyncSession):
        self.db = db

    async def create_recording(self, recording: IMURecording) -> IMURecording:
        self.db.add(recording)
        await self.db.commit()
        await self.db.refresh(recording)
        return recording

    async def get_by_patient_id(self, patient_id: uuid.UUID) -> List[IMURecording]:
        query = select(IMURecording).where(IMURecording.patient_id == patient_id)
        result = await self.db.execute(query)
        return list(result.scalars().all())
