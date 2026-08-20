"""
NeuraAI Metric Normalizer Module
Phase 14: Maps diverse medical report metric synonyms into canonical standardized metrics.
"""
import re
from typing import Optional, Dict, Tuple
from app.reports.schemas import ExtractedMetric

# Canonical metric registry mapping
CANONICAL_METRICS: Dict[str, Dict[str, str]] = {
    "pain_score": {
        "display_name": "Pain Score",
        "unit": "/10",
        "description": "Visual Analog Scale (VAS) or Numeric Rating Scale (NRS) pain level (0-10)",
        "improved_direction": "lower"
    },
    "shoulder_rom": {
        "display_name": "Shoulder Flexion ROM",
        "unit": "degrees",
        "description": "Active shoulder joint range of motion",
        "improved_direction": "higher"
    },
    "elbow_rom": {
        "display_name": "Elbow Flexion ROM",
        "unit": "degrees",
        "description": "Active elbow joint range of motion",
        "improved_direction": "higher"
    },
    "wrist_rom": {
        "display_name": "Wrist Extension ROM",
        "unit": "degrees",
        "description": "Active wrist extension range of motion",
        "improved_direction": "higher"
    },
    "spasticity_index": {
        "display_name": "Spasticity Index",
        "unit": "MAS",
        "description": "Modified Ashworth Scale spasticity grade (0-4)",
        "improved_direction": "lower"
    },
    "movement_symmetry": {
        "display_name": "Bilateral Movement Symmetry",
        "unit": "%",
        "description": "Bilateral arm usage symmetry score",
        "improved_direction": "higher"
    },
    "exercise_accuracy": {
        "display_name": "Exercise Accuracy",
        "unit": "%",
        "description": "Therapy movement execution accuracy",
        "improved_direction": "higher"
    },
    "functional_score": {
        "display_name": "Fugl-Meyer Upper Extremity",
        "unit": "/66",
        "description": "Fugl-Meyer Assessment score for upper limb recovery",
        "improved_direction": "higher"
    },
    "mobility_score": {
        "display_name": "Functional Independence",
        "unit": "/100",
        "description": "FIM / Barthel index motor function score",
        "improved_direction": "higher"
    }
}

# Alias keywords regex patterns
ALIASES = {
    "pain_score": [r"pain", r"vas", r"nrs", r"discomfort", r"pain level"],
    "shoulder_rom": [r"shoulder rom", r"shoulder flexion", r"shoulder range", r"shoulder angle"],
    "elbow_rom": [r"elbow rom", r"elbow flexion", r"elbow range"],
    "wrist_rom": [r"wrist rom", r"wrist extension", r"wrist range"],
    "spasticity_index": [r"spasticity", r"ashworth", r"mas", r"muscle tone"],
    "movement_symmetry": [r"symmetry", r"bilateral symmetry", r"arm ratio"],
    "exercise_accuracy": [r"accuracy", r"precision", r"form score"],
    "functional_score": [r"fugl-meyer", r"fugl meyer", r"fm-ue", r"functional score"],
    "mobility_score": [r"fim", r"barthel", r"mobility", r"independence score"]
}


def normalize_metric_name(raw_name: str) -> str:
    """Maps raw extracted text label into a canonical metric identifier."""
    raw_lower = raw_name.lower().strip()
    
    for canonical_id, patterns in ALIASES.items():
        for pat in patterns:
            if re.search(r'\b' + pat + r'\b', raw_lower):
                return canonical_id
                
    # Fallback cleanup
    clean = re.sub(r'[^a_z0-9]', '_', raw_lower)
    return clean.strip('_') or "unknown_metric"


def get_metric_display_name(metric_name: str) -> str:
    if metric_name in CANONICAL_METRICS:
        return CANONICAL_METRICS[metric_name]["display_name"]
    return metric_name.replace("_", " ").title()


def is_improvement(metric_name: str, prev_val: float, curr_val: float) -> bool:
    """Determines whether a metric change represents clinical improvement."""
    direction = CANONICAL_METRICS.get(metric_name, {}).get("improved_direction", "higher")
    if direction == "lower":
        return curr_val < prev_val
    return curr_val > prev_val
