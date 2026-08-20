"""
NeuraAI Missions Exceptions Module
"""
from app.core.exceptions import NeuraException


class MissionNotFoundException(NeuraException):
    def __init__(self, message: str = "Mission not found."):
        super().__init__(message=message, status_code=404)


class ActiveSessionNotFoundException(NeuraException):
    def __init__(self, message: str = "Active session not found."):
        super().__init__(message=message, status_code=404)
