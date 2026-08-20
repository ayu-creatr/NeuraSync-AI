"""
NeuraAI Authentication & User Models
Maps strictly to database_schema.md Phase 1 tables: users, patients, therapists, caregivers.
"""
import enum
from sqlalchemy import Column, String, Boolean, Enum, ForeignKey, Date
from sqlalchemy.orm import relationship
from app.common.base_model import BaseModel


class UserRole(str, enum.Enum):
    PATIENT = "patient"
    THERAPIST = "therapist"
    CAREGIVER = "caregiver"


class Gender(str, enum.Enum):
    MALE = "male"
    FEMALE = "female"
    OTHER = "other"


class AffectedArm(str, enum.Enum):
    LEFT = "left"
    RIGHT = "right"
    BOTH = "both"


class User(BaseModel):
    __tablename__ = "users"

    email = Column(String, unique=True, nullable=False, index=True)
    password_hash = Column(String, nullable=False)
    role = Column(Enum(UserRole, name="user_role"), nullable=False)
    is_active = Column(Boolean, default=True, nullable=False)
    refresh_token = Column(String, nullable=True)

    # Relationships
    patient_profile = relationship("Patient", back_populates="user", uselist=False, cascade="all, delete-orphan")
    therapist_profile = relationship("Therapist", back_populates="user", uselist=False, cascade="all, delete-orphan")
    caregiver_profile = relationship("Caregiver", back_populates="user", uselist=False, cascade="all, delete-orphan")


class Patient(BaseModel):
    __tablename__ = "patients"

    user_id = Column(ForeignKey("users.id"), unique=True, nullable=False)
    full_name = Column(String, nullable=False)
    dob = Column(Date, nullable=True)
    gender = Column(Enum(Gender, name="gender_enum"), nullable=True)
    affected_arm = Column(Enum(AffectedArm, name="affected_arm_enum"), nullable=True)
    diagnosis = Column(String, nullable=True)
    therapist_id = Column(ForeignKey("therapists.id"), nullable=True)
    caregiver_id = Column(ForeignKey("caregivers.id"), nullable=True)

    user = relationship("User", back_populates="patient_profile")
    therapist = relationship("Therapist", back_populates="patients", foreign_keys=[therapist_id])
    caregiver = relationship("Caregiver", back_populates="patients", foreign_keys=[caregiver_id])


class Therapist(BaseModel):
    __tablename__ = "therapists"

    user_id = Column(ForeignKey("users.id"), unique=True, nullable=False)
    full_name = Column(String, nullable=False)
    hospital = Column(String, nullable=False)
    license_number = Column(String, nullable=True)

    user = relationship("User", back_populates="therapist_profile")
    patients = relationship("Patient", back_populates="therapist")


class Caregiver(BaseModel):
    __tablename__ = "caregivers"

    user_id = Column(ForeignKey("users.id"), unique=True, nullable=False)
    full_name = Column(String, nullable=False)
    relationship_to_patient = Column(String, nullable=False)

    user = relationship("User", back_populates="caregiver_profile")
    patients = relationship("Patient", back_populates="caregiver")
