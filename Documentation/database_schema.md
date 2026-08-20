# NeuraAI - Database Schema

Version: 1.0

PostgreSQL. snake_case tables (per techstack.md naming conventions).
This is the single source of truth for schema — do not redefine
fields elsewhere. Every column here maps directly to a phase in
implementaion.md; do not add fields ahead of the phase that needs them.

All tables include unless noted otherwise:
`id UUID PK`, `created_at TIMESTAMP`, `updated_at TIMESTAMP`.

---

# Phase 1 — Authentication

## users
| Column | Type | Notes |
|---|---|---|
| id | UUID | PK |
| email | VARCHAR | unique, not null |
| password_hash | VARCHAR | bcrypt |
| role | ENUM(patient, therapist, caregiver) | not null |
| is_active | BOOLEAN | default true |
| refresh_token | VARCHAR | nullable |
| created_at | TIMESTAMP | |
| updated_at | TIMESTAMP | |

## patients
| Column | Type | Notes |
|---|---|---|
| id | UUID | PK |
| user_id | UUID | FK → users.id, unique |
| full_name | VARCHAR | |
| dob | DATE | |
| gender | ENUM(male, female, other) | |
| affected_arm | ENUM(left, right, both) | |
| diagnosis | VARCHAR | e.g. stroke, cerebral palsy |
| therapist_id | UUID | FK → therapists.id, nullable |
| caregiver_id | UUID | FK → caregivers.id, nullable |

## therapists
| Column | Type | Notes |
|---|---|---|
| id | UUID | PK |
| user_id | UUID | FK → users.id, unique |
| full_name | VARCHAR | |
| hospital | VARCHAR | |
| license_number | VARCHAR | nullable |

## caregivers
| Column | Type | Notes |
|---|---|---|
| id | UUID | PK |
| user_id | UUID | FK → users.id, unique |
| full_name | VARCHAR | |
| relationship_to_patient | VARCHAR | e.g. parent, spouse |

---

# Phase 4 — Activity Library

## activities
| Column | Type | Notes |
|---|---|---|
| id | UUID | PK |
| name | VARCHAR | e.g. "Fold Towel" |
| category | VARCHAR | |
| difficulty | ENUM(easy, medium, hard) | |
| description | TEXT | |
| instructions | TEXT | |
| required_objects | VARCHAR[] | e.g. [bottle, cup] |
| image_url | VARCHAR | nullable |
| video_url | VARCHAR | nullable |
| is_active | BOOLEAN | default true |

---

# Phase 5 — Mission Engine

## missions
| Column | Type | Notes |
|---|---|---|
| id | UUID | PK |
| patient_id | UUID | FK → patients.id |
| activity_id | UUID | FK → activities.id |
| assigned_date | DATE | |
| status | ENUM(pending, in_progress, completed, skipped) | |
| difficulty | ENUM(easy, medium, hard) | snapshot at assignment time |

## mission_sessions
Populated once AI-HABIT (Phase 11) is active; created empty/simulated in Phase 5.

| Column | Type | Notes |
|---|---|---|
| id | UUID | PK |
| mission_id | UUID | FK → missions.id |
| started_at | TIMESTAMP | |
| completed_at | TIMESTAMP | nullable |
| score | FLOAT | nullable until AI-HABIT scores it |
| status | ENUM(active, completed, aborted) | |

---

# Phase 7 — IMU Framework

## imu_recordings
| Column | Type | Notes |
|---|---|---|
| id | UUID | PK |
| mission_session_id | UUID | FK → mission_sessions.id, nullable (AI-CIMT recordings aren't tied to a mission) |
| patient_id | UUID | FK → patients.id |
| arm | ENUM(affected, healthy) | |
| source | ENUM(phyphox, esp32, commercial) | |
| file_url | VARCHAR | raw sensor data blob |
| recorded_at | TIMESTAMP | |

---

# Phase 8 — Camera Framework

## camera_sessions
| Column | Type | Notes |
|---|---|---|
| id | UUID | PK |
| mission_session_id | UUID | FK → mission_sessions.id |
| video_url | VARCHAR | nullable |
| frame_urls | VARCHAR[] | nullable |
| recorded_at | TIMESTAMP | |

---

# Phase 11 — AI-HABIT

## ai_habit_results
| Column | Type | Notes |
|---|---|---|
| id | UUID | PK |
| mission_session_id | UUID | FK → mission_sessions.id, unique |
| task_completion | BOOLEAN | |
| object_usage_correct | BOOLEAN | |
| affected_hand_participation_pct | FLOAT | |
| movement_quality_score | FLOAT | |
| symmetry_score | FLOAT | |
| repetitions | INTEGER | |
| smoothness_score | FLOAT | |
| final_score | FLOAT | |
| feedback_text | TEXT | |

---

# Phase 12 — Gamification

## gamification_profiles
| Column | Type | Notes |
|---|---|---|
| id | UUID | PK |
| patient_id | UUID | FK → patients.id, unique |
| xp | INTEGER | default 0 |
| current_streak_days | INTEGER | default 0 |
| longest_streak_days | INTEGER | default 0 |

## badges
| Column | Type | Notes |
|---|---|---|
| id | UUID | PK |
| name | VARCHAR | |
| description | VARCHAR | |
| icon_url | VARCHAR | |

## patient_badges
| Column | Type | Notes |
|---|---|---|
| id | UUID | PK |
| patient_id | UUID | FK → patients.id |
| badge_id | UUID | FK → badges.id |
| earned_at | TIMESTAMP | |

---

# Phase 13 — AI-CIMT

## ai_cimt_daily_metrics
| Column | Type | Notes |
|---|---|---|
| id | UUID | PK |
| patient_id | UUID | FK → patients.id |
| date | DATE | |
| affected_arm_usage_pct | FLOAT | |
| healthy_arm_usage_pct | FLOAT | |
| symmetry_score | FLOAT | |
| active_duration_minutes | INTEGER | |

Unique constraint: (patient_id, date)

---

# Phase 14 — Report Intelligence

## clinical_reports
| Column | Type | Notes |
|---|---|---|
| id | UUID | PK |
| patient_id | UUID | FK → patients.id |
| file_url | VARCHAR | original upload (image/PDF) |
| uploaded_at | TIMESTAMP | |
| ocr_status | ENUM(pending, processed, failed) | |

## report_metrics
| Column | Type | Notes |
|---|---|---|
| id | UUID | PK |
| clinical_report_id | UUID | FK → clinical_reports.id |
| metric_type | ENUM(ROM, MAS, QUEST, PMAL) | |
| value | FLOAT | |
| recorded_date | DATE | date on the report, not upload date |
| ai_summary | TEXT | nullable, LLM-generated |

---

# Phase 15 — Therapist Portal

## therapist_notes
| Column | Type | Notes |
|---|---|---|
| id | UUID | PK |
| therapist_id | UUID | FK → therapists.id |
| patient_id | UUID | FK → patients.id |
| note | TEXT | |
| created_at | TIMESTAMP | |

---

# Phase 17 — Notifications

## notifications
| Column | Type | Notes |
|---|---|---|
| id | UUID | PK |
| user_id | UUID | FK → users.id |
| type | ENUM(mission_reminder, medication_reminder, appointment_reminder, achievement, weekly_summary) | |
| title | VARCHAR | |
| body | TEXT | |
| is_read | BOOLEAN | default false |
| sent_at | TIMESTAMP | |

---

# Relationship Summary

```
users 1─1 patients / therapists / caregivers
patients *─1 therapists
patients *─1 caregivers
patients 1─* missions
missions 1─1 mission_sessions
mission_sessions 1─* imu_recordings
mission_sessions 1─1 camera_sessions
mission_sessions 1─1 ai_habit_results
patients 1─1 gamification_profiles
patients *─* badges (via patient_badges)
patients 1─* ai_cimt_daily_metrics
patients 1─* clinical_reports
clinical_reports 1─* report_metrics
therapists 1─* therapist_notes
users 1─* notifications
```

---

# Rules

1. No module reads another module's table directly — only through
   that module's service layer (per implementaion.md Folder Rules).
2. AI-CIMT tables (`ai_cimt_daily_metrics`) must never join to
   `camera_sessions` or `ai_habit_results` — AI-CIMT is IMU-only.
3. Every schema change is a migration (Alembic). Never edit a table
   in place without a migration file.
4. Do not add columns not listed here without updating this document
   first — this file is the source of truth, not the code.

End of Document
