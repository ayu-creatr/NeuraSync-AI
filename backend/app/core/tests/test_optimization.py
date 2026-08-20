"""
NeuraAI Optimization Unit Tests
Phase 19: Tests for Caching, Background Jobs, Pagination, and Offline Sync.
"""
import pytest
import asyncio
import time
import uuid
from app.core.caching import CacheManager, cached
from app.core.background_jobs import BackgroundJobManager, JobStatus
from app.common.pagination import PageParams, PaginatedResponse
from app.core.offline_sync import OfflineSyncProcessor, SyncBatchRequest, SyncRecordItem


def test_cache_ttl():
    cache = CacheManager()
    cache.set("key1", "val1", ttl_seconds=1)
    assert cache.get("key1") == "val1"
    time.sleep(1.1)
    assert cache.get("key1") is None


@pytest.mark.asyncio
async def test_background_job():
    mgr = BackgroundJobManager()
    async def sample_job():
        await asyncio.sleep(0.01)
        return "done"
    job_id = mgr.submit_job("test", sample_job)
    await asyncio.sleep(0.05)
    status = mgr.get_job_status(job_id)
    assert status.status == JobStatus.COMPLETED
    assert status.result == "done"


def test_pagination():
    params = PageParams(page=1, page_size=20)
    items = list(range(100))
    page = PaginatedResponse.create(items=items[:20], total_items=100, params=params)
    assert page.total_pages == 5
    assert page.has_next is True
    assert page.has_previous is False


def test_offline_sync():
    req = SyncBatchRequest(
        patient_id=uuid.uuid4(),
        device_id="dev1",
        records=[
            SyncRecordItem(client_record_id="rec1", entity_type="MISSION_COMPLETION", payload={}, client_timestamp="2026-08-17T00:00:00Z")
        ]
    )
    res = OfflineSyncProcessor.process_sync_batch(req)
    assert res.accepted_count == 1