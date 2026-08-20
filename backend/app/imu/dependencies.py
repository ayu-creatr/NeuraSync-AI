"""
NeuraAI IMU Dependencies Module
"""
from fastapi import Depends
from sqlalchemy.ext.asyncio import AsyncSession
from app.imu.repository import IMURecordingRepository
from app.imu.service import IMURecordingService


async def get_imu_repository(db: AsyncSession) -> IMURecordingRepository:
    return IMURecordingRepository(db)


async def get_imu_service(repo: IMURecordingRepository = Depends(get_imu_repository)) -> IMURecordingService:
    return IMURecordingService(repo)
