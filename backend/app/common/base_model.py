"""
NeuraAI Common Base Model Module
Defines SQLAlchemy Declarative Base with common columns (id, created_at, updated_at).
Per database_schema.md: All tables include id UUID PK, created_at TIMESTAMP, updated_at TIMESTAMP.
"""
import uuid
from datetime import datetime, timezone
from sqlalchemy import Column, DateTime
from sqlalchemy.dialects.postgresql import UUID
from sqlalchemy.orm import DeclarativeBase


class Base(DeclarativeBase):
    """Declarative Base class for all ORM models."""
    pass


class BaseModel(Base):
    """Abstract Base Model with standard UUID PK and timestamps."""
    __abstract__ = True

    id = Column(
        UUID(as_uuid=True),
        primary_key=True,
        default=uuid.uuid4,
        nullable=False
    )
    created_at = Column(
        DateTime(timezone=True),
        default=lambda: datetime.now(timezone.utc),
        nullable=False
    )
    updated_at = Column(
        DateTime(timezone=True),
        default=lambda: datetime.now(timezone.utc),
        onupdate=lambda: datetime.now(timezone.utc),
        nullable=False
    )
