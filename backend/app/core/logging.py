"""
NeuraAI Logging Configuration Module
Configures Loguru logger for structured output.
"""
import sys
from loguru import logger


def setup_logging() -> None:
    """Configures system-wide logging using loguru."""
    logger.remove()  # Remove default handler
    logger.add(
        sys.stdout,
        colorize=True,
        format="<green>{time:YYYY-MM-DD HH:mm:ss}</green> | <level>{level: <8}</level> | <cyan>{name}</cyan>:<cyan>{function}</cyan>:<cyan>{line}</cyan> - <level>{message}</level>",
        level="INFO"
    )
    logger.add(
        "logs/app.log",
        rotation="10 MB",
        retention="30 days",
        level="DEBUG",
        compression="zip"
    )

    logger.info("Logging configuration initialized successfully.")
