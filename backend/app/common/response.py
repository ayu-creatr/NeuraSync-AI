"""
NeuraAI Common Response Envelope Module
Ensures all API endpoints return consistent response structures.
Per agent_rules,md: Every API response follows standard envelope.
"""
from datetime import datetime, timezone
from typing import Any, List, Optional, Generic, TypeVar
from pydantic import BaseModel, Field

DataType = TypeVar("DataType")


class APIResponse(BaseModel, Generic[DataType]):
    """Standardized API Response Envelope."""
    success: bool = True
    message: str = "Operation completed successfully."
    data: Optional[DataType] = None
    errors: List[Any] = Field(default_factory=list)
    timestamp: str = Field(
        default_factory=lambda: datetime.now(timezone.utc).isoformat()
    )

    @classmethod
    def success_response(
        cls,
        data: Any = None,
        message: str = "Operation completed successfully."
    ) -> "APIResponse":
        return cls(
            success=True,
            message=message,
            data=data,
            errors=[]
        )

    @classmethod
    def error_response(
        cls,
        message: str = "An error occurred.",
        errors: Optional[List[Any]] = None
    ) -> "APIResponse":
        return cls(
            success=False,
            message=message,
            data=None,
            errors=errors or []
        )
