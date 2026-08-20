"""
NeuraAI IMU Exceptions Module
"""
from app.core.exceptions import NeuraException


class IMUException(NeuraException):
    def __init__(self, message: str = "IMU Sensor module exception."):
        super().__init__(message=message, status_code=400)
