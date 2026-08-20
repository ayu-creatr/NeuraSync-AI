"""
NeuraAI Analytics Unit Tests
Phase 18: Tests for Compliance, Mission Success Rates, Sensor Usage, and Non-Use Risk Rules.
"""
import pytest
from app.analytics.service import AnalyticsService
from app.analytics.models import AnalyticsTimeframe, RiskSeverity


@pytest.fixture
def analytics_service():
    return AnalyticsService()


def test_compliance_analytics(analytics_service):
    data = analytics_service.get_compliance_analytics(AnalyticsTimeframe.WEEK_1)
    assert data.average_compliance_pct > 80.0
    assert data.total_active_patients > 0
    assert len(data.timeline) == 7


def test_mission_success_metrics(analytics_service):
    data = analytics_service.get_mission_success_metrics()
    assert data.overall_success_rate_pct > 80.0
    assert len(data.category_breakdown) == 4
    for cat in data.category_breakdown:
        assert cat.completion_rate_pct >= 0.0


def test_daily_usage_summary(analytics_service):
    data = analytics_service.get_daily_usage_summary()
    assert data.total_therapy_hours > 0.0
    assert len(data.channels) == 2


def test_learned_nonuse_risk_detection(analytics_service):
    data = analytics_service.evaluate_learned_nonuse_risks()
    assert len(data.active_risk_flags) > 0
    for flag in data.active_risk_flags:
        assert flag.severity in [RiskSeverity.LOW, RiskSeverity.MODERATE, RiskSeverity.HIGH, RiskSeverity.CRITICAL]
        assert len(flag.recommendation) > 5


def test_global_dashboard_analytics(analytics_service):
    data = analytics_service.get_global_dashboard_analytics()
    assert data.total_registered_patients > 0
    assert data.average_weekly_compliance_pct > 0.0