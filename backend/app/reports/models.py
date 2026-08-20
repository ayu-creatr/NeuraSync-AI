"""
NeuraAI Reports & Longitudinal Clinical Intelligence Models Module
Phase 14: Defines internal data structures for stored clinical reports.
"""
import uuid
from datetime import datetime, timezone
from dataclasses import dataclass, field
from typing import List, Optional, Dict, Any
from app.reports.schemas import ReportType, ParsedReportData


@dataclass
class StoredReport:
    """Internal model for saved medical reports in the report vault."""
    report_id: uuid.UUID
    patient_id: uuid.UUID
    file_name: str
    file_path: str
    file_type: str
    file_size: int
    report_type: ReportType
    report_date: str
    uploaded_at: str
    parsed_data: ParsedReportData
