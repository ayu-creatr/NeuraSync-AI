"""
NeuraAI Activity Exceptions Module
"""
from app.core.exceptions import NeuraException


class ActivityNotFoundException(NeuraException):
    def __init__(self, message: str = "Activity not found."):
        super().__init__(message=message, status_code=404)
