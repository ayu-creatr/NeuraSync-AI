"""
NeuraAI Core Exceptions Module
Defines base domain exceptions and exception handlers.
"""
from typing import Any, Dict, Optional
from fastapi import Request, status
from fastapi.responses import JSONResponse
from loguru import logger


class NeuraException(Exception):
    """Base exception class for NeuraAI application."""
    def __init__(
        self,
        message: str = "An unexpected error occurred.",
        status_code: int = status.HTTP_500_INTERNAL_SERVER_ERROR,
        details: Optional[Dict[str, Any]] = None
    ):
        self.message = message
        self.status_code = status_code
        self.details = details or {}
        super().__init__(self.message)


class EntityNotFoundException(NeuraException):
    def __init__(self, entity_name: str, entity_id: Any):
        super().__init__(
            message=f"{entity_name} with ID '{entity_id}' was not found.",
            status_code=status.HTTP_404_NOT_FOUND
        )


class UnauthorizedException(NeuraException):
    def __init__(self, message: str = "Could not validate credentials"):
        super().__init__(
            message=message,
            status_code=status.HTTP_401_UNAUTHORIZED
        )


class ForbiddenException(NeuraException):
    def __init__(self, message: str = "Operation not permitted for current user role"):
        super().__init__(
            message=message,
            status_code=status.HTTP_403_FORBIDDEN
        )


async def neura_exception_handler(request: Request, exc: NeuraException) -> JSONResponse:
    """FastAPI exception handler for NeuraException instances."""
    logger.error(f"NeuraException [{exc.status_code}]: {exc.message} on {request.url.path}")
    return JSONResponse(
        status_code=exc.status_code,
        content={
            "success": False,
            "message": exc.message,
            "data": None,
            "errors": [exc.details] if exc.details else [],
            "timestamp": None
        }
    )
