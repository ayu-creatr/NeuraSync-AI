"""
NeuraAI Background Jobs Module
Phase 19: Asynchronous background worker queue for non-blocking task processing.
"""
import asyncio
import uuid
import enum
import time
from typing import Callable, Any, Dict, Optional
from dataclasses import dataclass, field


class JobStatus(str, enum.Enum):
    PENDING = "PENDING"
    RUNNING = "RUNNING"
    COMPLETED = "COMPLETED"
    FAILED = "FAILED"


@dataclass
class BackgroundJob:
    job_id: uuid.UUID
    task_name: str
    status: JobStatus
    created_at: float
    started_at: Optional[float] = None
    completed_at: Optional[float] = None
    result: Optional[Any] = None
    error: Optional[str] = None


class BackgroundJobManager:
    def __init__(self):
        self._jobs: Dict[uuid.UUID, BackgroundJob] = {}

    def submit_job(self, task_name: str, coroutine_func: Callable, *args, **kwargs) -> uuid.UUID:
        """Enqueues an async task in the background and returns a job_id."""
        job_id = uuid.uuid4()
        job = BackgroundJob(
            job_id=job_id,
            task_name=task_name,
            status=JobStatus.PENDING,
            created_at=time.time()
        )
        self._jobs[job_id] = job

        # Launch non-blocking task
        asyncio.create_task(self._execute_job(job_id, coroutine_func, *args, **kwargs))
        return job_id

    async def _execute_job(self, job_id: uuid.UUID, func: Callable, *args, **kwargs):
        job = self._jobs.get(job_id)
        if not job:
            return
        job.status = JobStatus.RUNNING
        job.started_at = time.time()
        try:
            res = await func(*args, **kwargs)
            job.result = res
            job.status = JobStatus.COMPLETED
        except Exception as e:
            job.error = str(e)
            job.status = JobStatus.FAILED
        finally:
            job.completed_at = time.time()

    def get_job_status(self, job_id: uuid.UUID) -> Optional[BackgroundJob]:
        """Retrieves current execution status of a background job."""
        return self._jobs.get(job_id)


global_job_manager = BackgroundJobManager()