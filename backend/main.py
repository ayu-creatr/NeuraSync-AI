"""
NeuraAI Backend Application Entry Point
Phase 0 Project Initialization
"""
import asyncio
from contextlib import asynccontextmanager
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from app.core.config import settings
from app.core.logging import setup_logging
from app.core.exceptions import NeuraException, neura_exception_handler
from app.common.response import APIResponse
from app.api.v1.router import api_v1_router
from app.vision.service import warmup_vision_models

# Initialize structured logging
setup_logging()

@asynccontextmanager
async def lifespan(app: FastAPI):
    loop = asyncio.get_running_loop()
    loop.run_in_executor(None, warmup_vision_models)
    yield


# Initialize FastAPI application
app = FastAPI(
    title=settings.PROJECT_NAME,
    version=settings.VERSION,
    openapi_url=f"{settings.API_V1_STR}/openapi.json",
    docs_url=f"{settings.API_V1_STR}/docs",
    redoc_url=f"{settings.API_V1_STR}/redoc",
    lifespan=lifespan,
)

# CORS Middleware configuration
app.add_middleware(
    CORSMiddleware,
    allow_origins=[str(origin) for origin in settings.BACKEND_CORS_ORIGINS],
    allow_origin_regex=r"https?://(localhost|127\.0\.0\.1)(:\d+)?",
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Register custom exception handlers
app.add_exception_handler(NeuraException, neura_exception_handler)

# Include API v1 router
app.include_router(api_v1_router, prefix=settings.API_V1_STR)


@app.get("/", response_model=APIResponse[dict], tags=["Root"])
async def root():
    """Root application endpoint returning service status envelope."""
    return APIResponse.success_response(
        data={"service": settings.PROJECT_NAME, "version": settings.VERSION},
        message="NeuraAI API Gateway is running."
    )


@app.get("/health", response_model=APIResponse[dict], tags=["Health"])
async def health():
    """Health check endpoint."""
    return APIResponse.success_response(
        data={"status": "healthy"},
        message="Backend service is operational."
    )
