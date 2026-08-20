"""
NeuraAI Analytics Router Module
Phase 18: Exposes platform analytics REST endpoints for compliance,
mission success rate, daily sensor usage, and learned non-use risk detection.
"""
from typing import Optional
from fastapi import APIRouter, Depends, Query
from app.analytics.models import AnalyticsTimeframe
from app.analytics.schemas import (
    ComplianceAnalyticsResponse,
    MissionSuccessResponse,
    DailyUsageSummaryResponse,
    NonUseRiskResponse,
    GlobalDashboardAnalytics,
)
from app.analytics.service import AnalyticsService
from app.auth.dependencies import get_current_token_payload
from app.common.response import APIResponse

analytics_router = APIRouter()
analytics_service = AnalyticsService()


@analytics_router.get("/compliance", response_model=APIResponse[ComplianceAnalyticsResponse])
async def get_compliance_analytics(
    timeframe: Optional[str] = Query("7d", description="Timeframe: 7d, 30d, 90d, all"),
    payload: dict = Depends(get_current_token_payload)
):
    """
    Phase 18: Retrieves cohort compliance and adherence trends.
    """
    try:
        tf = AnalyticsTimeframe.WEEK_1
        if timeframe == "30d":
            tf = AnalyticsTimeframe.MONTH_1
        elif timeframe == "90d":
            tf = AnalyticsTimeframe.MONTH_3
        elif timeframe == "all":
            tf = AnalyticsTimeframe.ALL_TIME

        data = analytics_service.get_compliance_analytics(tf)
        return APIResponse.success_response(
            message="Compliance analytics retrieved.",
            data=data
        )
    except Exception as e:
        return APIResponse.error_response(
            message=f"Failed to fetch compliance analytics: {str(e)}"
        )


@analytics_router.get("/missions/success-rate", response_model=APIResponse[MissionSuccessResponse])
async def get_mission_success_rates(
    timeframe: Optional[str] = Query("7d"),
    payload: dict = Depends(get_current_token_payload)
):
    """
    Phase 18: Retrieves mission completion rates and category breakdowns.
    """
    try:
        data = analytics_service.get_mission_success_metrics()
        return APIResponse.success_response(
            message="Mission success metrics retrieved.",
            data=data
        )
    except Exception as e:
        return APIResponse.error_response(
            message=f"Failed to fetch mission success metrics: {str(e)}"
        )


@analytics_router.get("/usage/daily", response_model=APIResponse[DailyUsageSummaryResponse])
async def get_daily_usage_summary(
    payload: dict = Depends(get_current_token_payload)
):
    """
    Phase 18: Retrieves daily sensor usage hours (AI-HABIT vs AI-CIMT).
    """
    try:
        data = analytics_service.get_daily_usage_summary()
        return APIResponse.success_response(
            message="Daily usage summary retrieved.",
            data=data
        )
    except Exception as e:
        return APIResponse.error_response(
            message=f"Failed to fetch daily usage: {str(e)}"
        )


@analytics_router.get("/risks/learned-nonuse", response_model=APIResponse[NonUseRiskResponse])
async def get_learned_nonuse_risks(
    payload: dict = Depends(get_current_token_payload)
):
    """
    Phase 18: Evaluates clinical movement telemetry to detect learned non-use risks.
    """
    try:
        data = analytics_service.evaluate_learned_nonuse_risks()
        return APIResponse.success_response(
            message="Learned non-use risk flags evaluated.",
            data=data
        )
    except Exception as e:
        return APIResponse.error_response(
            message=f"Failed to evaluate non-use risks: {str(e)}"
        )


@analytics_router.get("/dashboard", response_model=APIResponse[GlobalDashboardAnalytics])
async def get_global_dashboard_analytics(
    payload: dict = Depends(get_current_token_payload)
):
    """
    Phase 18: Retrieves aggregate system overview dashboard.
    """
    try:
        data = analytics_service.get_global_dashboard_analytics()
        return APIResponse.success_response(
            message="Global dashboard analytics retrieved.",
            data=data
        )
    except Exception as e:
        return APIResponse.error_response(
            message=f"Failed to fetch dashboard analytics: {str(e)}"
        )