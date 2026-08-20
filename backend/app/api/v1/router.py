"""
NeuraAI API v1 Root Router
Aggregates all feature module routers.
"""
from fastapi import APIRouter
from app.auth.router import auth_router
from app.gamification.router import gamification_router
from app.activities.router import activities_router
from app.missions.router import missions_router
from app.api.v1.realtime_router import realtime_router
from app.imu.router import imu_router
from app.camera.router import camera_router
from app.vision.router import vision_router
from app.ai_habit.router import ai_habit_router
from app.ai_cimt.router import ai_cimt_router
from app.reports.router import reports_router
from app.therapist.router import therapist_router
from app.caregiver.router import caregiver_router
from app.notification.router import notification_router
from app.analytics.router import analytics_router

api_v1_router = APIRouter()

# Health check router endpoint inside API v1
@api_v1_router.get("/health", tags=["Health"])
async def health_check():
    return {
        "status": "healthy",
        "api_version": "v1",
        "service": "NeuraAI Backend API"
    }

# Include feature module routers
api_v1_router.include_router(auth_router, prefix="/auth", tags=["Authentication"])
api_v1_router.include_router(gamification_router, prefix="/gamification", tags=["Gamification"])
api_v1_router.include_router(activities_router, prefix="/activities", tags=["Activities"])
api_v1_router.include_router(missions_router, prefix="/missions", tags=["Missions"])
api_v1_router.include_router(realtime_router, prefix="/realtime", tags=["Realtime"])
api_v1_router.include_router(imu_router, prefix="/imu", tags=["IMU"])
api_v1_router.include_router(camera_router, prefix="/camera", tags=["Camera"])
api_v1_router.include_router(vision_router, prefix="/vision", tags=["Computer Vision"])
api_v1_router.include_router(ai_habit_router, prefix="/ai-habit", tags=["AI-HABIT"])
api_v1_router.include_router(ai_cimt_router, prefix="/ai-cimt", tags=["AI-CIMT"])
api_v1_router.include_router(reports_router, prefix="/reports", tags=["Reports & Intelligence"])
api_v1_router.include_router(therapist_router, prefix="/therapist", tags=["Therapist Portal"])
api_v1_router.include_router(caregiver_router, prefix="/caregiver", tags=["Caregiver Portal"])
api_v1_router.include_router(notification_router, prefix="/notifications", tags=["Notifications"])
api_v1_router.include_router(analytics_router, prefix="/analytics", tags=["Analytics & Risk Detection"])