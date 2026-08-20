# NeuraAI - Implementation Roadmap

Version: 1.0

This document defines the complete implementation roadmap for NeuraAI.

The objective is to build the platform incrementally while maintaining a modular,
scalable and production-ready architecture.

The AI generating code MUST strictly follow the phase order.

DO NOT implement future phases early.

Each phase must compile and run independently before moving to the next.

---

# Development Principles

1. Feature-first architecture
2. Clean Architecture
3. SOLID principles
4. Repository Pattern
5. Dependency Injection
6. Modular Services
7. API-first backend
8. Reusable UI Components
9. Strong typing everywhere
10. Test every module independently

Every module must be independent.

No module should directly depend on another module unless explicitly mentioned.

---

# Overall Architecture

NeuraAI consists of independent modules.

Single Flutter app, single backend, role-based portals.

```
                 FastAPI Backend
                       │
        ┌──────────────┼──────────────┐
        │              │              │
 Patient Portal   Therapist Portal  Caregiver Portal
        └──────────────┴──────────────┘
              Same Flutter App (role-based)
```

After login, the role returned by Authentication determines which
portal shell the user lands on (Patient / Therapist / Caregiver).

Authentication

↓

Role Router (Patient / Therapist / Caregiver)

↓

Patient Application → AI-HABIT → Gamification → AI-CIMT → Smart Reports

Therapist Portal (separate module/route, same app)

Caregiver Portal (separate module/route, same app)

All modules communicate through the Backend API.

Rules

• One Flutter codebase, one build, one app store listing.
• Each role has its own top-level shell (own navigation, own home) under `features/therapist/` and `features/caregiver/`, isolated from `features/patient/`.
• Go Router redirects to the correct shell based on the authenticated user's role immediately after login/splash.
• A therapist/caregiver account never sees patient-only modules (missions, AI-HABIT session UI) and vice versa.
• Shared widgets (buttons, cards, charts) live in `shared/`; portal-specific UI stays inside each role's feature folder.

---

# Phase 0
Project Initialization

Goal

Create the project foundations.

Backend

• Initialize FastAPI
• PostgreSQL connection
• SQLAlchemy setup
• Alembic
• Environment variables
• Docker
• Logging
• Exception handling
• Configuration management
• API versioning

Flutter

• Initialize Flutter project
• Configure Riverpod
• Configure Go Router
• Setup themes
• Responsive layout
• Localization structure
• Folder structure

Deliverables

✓ Backend starts successfully

✓ Flutter app launches

✓ Database connection works

✓ Environment configuration completed

DO NOT IMPLEMENT

Authentication

AI

Camera

IMU

Gamification

Reports

---

# Phase 1
Authentication Module

Goal

Implement complete authentication.

Backend

Register

Login

JWT

Refresh Token

Logout

Forgot Password

Reset Password

User Profile

Role System

Patient

Therapist

Caregiver

Flutter

Splash

Login

Register

Forgot Password

Profile

Persistent Login

Role Router (redirects to Patient / Therapist / Caregiver shell based on role)

Deliverables

✓ Authentication complete

✓ Protected routes

✓ Secure token storage

✓ Role-based redirect to correct portal shell (patient / therapist / caregiver), still using dummy/empty screens for therapist and caregiver at this stage

DO NOT IMPLEMENT

Daily Missions

AI

IMU

Camera

---

# Phase 2
Patient Core Application

Goal

Build the entire patient application UI.

Modules

Dashboard

Progress

History

Notifications

Settings

Profile

Mission List

Daily Summary

Compliance

No AI.

Use dummy data.

Deliverables

Complete patient interface.

---

# Phase 3
Gamification System

Goal

Build the motivation engine.

Features

XP

Badges

Achievements

Daily Streak

Weekly Streak

Mission History

Animations

Reward Screens

Leaderboard (placeholder)

Deliverables

Gamification fully functional using mock data.

DO NOT IMPLEMENT

Camera

IMU

AI

---

# Phase 4
Activity Library

Goal

Create rehabilitation activity management.

Backend

CRUD Activities

Categories

Difficulty

Required Objects

Instructions

Images

Video URLs

Flutter

Activity Detail

Instruction Screen

Search

Filters

Favorites

Deliverables

Complete activity library.

Still NO AI.

---

# Phase 5
Mission Engine

Goal

Generate Daily Missions.

Backend

Mission Generator

Mission Assignment

Mission History

Mission Completion

Mission Scheduling

Flutter

Today's Missions

Mission Details

Mission Progress

Mission Start

Mission Finish

Use simulated completion.

No AI evaluation yet.

Deliverables

Mission workflow complete.

---

# Phase 6
Realtime Communication

Goal

Introduce WebSockets.

Backend

Realtime server

Session management

Connection manager

Flutter

Realtime communication

Connection status

Automatic reconnect

Deliverables

Realtime communication established.

---

# Phase 7
IMU Framework

Goal

Build reusable sensor architecture.

IMPORTANT

No hardware-specific logic inside business modules.

Create

SensorProvider interface

Implement

PhyphoxProvider

Future Providers

ESP32Provider

Commercial IMU Provider

Data

Accelerometer

Gyroscope

Timestamp

Filtering

Calibration

Recording

Replay

Deliverables

Realtime IMU streaming.

NO AI.

---

# Phase 8
Camera Framework

Goal

Build camera infrastructure.

Flutter

Camera Preview

Recording

Image Capture

Permissions

Backend

Video Upload

Frame Upload

Session APIs

Deliverables

Stable camera pipeline.

NO AI.

---

# Phase 9
Computer Vision Foundation

Goal

Introduce AI Vision.

MediaPipe

Pose Detection

Hand Detection

YOLO

Object Detection

Bottle

Cup

Towel

Drawer

Tray

Outputs

Detected Objects

Hand Landmarks

Pose Landmarks

No evaluation yet.

Deliverables

Camera understands scene.

---

# Phase 10
Motion Analysis

Goal

Analyze IMU movement.

Calculate

Velocity

Acceleration

Smoothness

Symmetry

Repetitions

Movement Quality

Noise Filtering

Store metrics.

Deliverables

Movement metrics generated.

---

# Phase 11
AI-HABIT

Goal

Fuse Camera and IMU.

Input

Computer Vision

+

IMU

Fusion Engine

Evaluate

Activity Completion

Object Usage

Affected Hand Participation

Movement Quality

Task Score

Feedback

Output

Mission Score

Contribution %

Symmetry

Completion Status

Only this phase activates AI-HABIT.

Deliverables

Complete therapy evaluation.

---

# Phase 12
Gamification Integration

Goal

Connect AI-HABIT.

Input

Mission Score

↓

XP

↓

Badges

↓

Streak

↓

Rewards

Gamification MUST NOT perform movement analysis.

It only consumes AI-HABIT outputs.

---

# Phase 13
AI-CIMT

Goal

Continuous monitoring.

Runs independently.

Input

Only IMUs.

Never uses camera.

Calculate

Affected Arm Usage

Healthy Arm Usage

Contribution

Symmetry

Activity Duration

Long-term Trends

Learned Non-use Indicators

Output

Daily Dashboard

Weekly Dashboard

Monthly Dashboard

This module MUST NOT depend on AI-HABIT.

---

# Phase 14
Report Intelligence

Goal

Clinical report processing.

Upload

Image

PDF

OCR

Extract

ROM

MAS

QUEST

PMAL

Store structured data.

Generate graphs.

Generate trends.

LLM is only used for summarization.

Never for OCR.

---

# Phase 15
Therapist Portal

Goal

Build the therapist role as its own portal shell inside the same
Flutter app (not a separate app). Accessed only by accounts with
role = therapist, via the Phase 1 Role Router.

Flutter

Therapist Shell (own bottom nav / drawer, separate from Patient shell)

Patient List

Patient Details

AI-HABIT Analytics

AI-CIMT Dashboard

Report Trends

Weekly Summary

Recommendations

Appointment Notes

Therapist Profile / Settings

Backend

Therapist-scoped endpoints (only returns patients linked to that therapist)

Role guard middleware (reject non-therapist tokens)

Deliverables

✓ Therapist can log in and land directly on Therapist Shell

✓ Therapist cannot access patient-only modules (missions, AI-HABIT session)

✓ Read-only dashboard

No therapy assignment yet.

---

# Phase 16
Caregiver Portal

Goal

Build the caregiver role as its own portal shell inside the same
Flutter app, accessed only by accounts with role = caregiver.

Flutter

Caregiver Shell (own bottom nav / drawer, separate from Patient and Therapist shells)

Today's Missions (of linked patient)

Reminders

Compliance

Progress

Notifications

Simple Dashboard

Backend

Caregiver-scoped endpoints (only returns linked patient's data)

Role guard middleware (reject non-caregiver tokens)

Deliverables

✓ Caregiver can log in and land directly on Caregiver Shell

✓ Caregiver cannot access therapist or patient-only modules

No clinical analytics.

---

# Phase 17
Notifications

Firebase Cloud Messaging

Mission Reminder

Medication Reminder

Appointment Reminder

Achievement Notification

Weekly Summary

---

# Phase 18
Analytics

Backend Analytics

Compliance

Mission Success

Daily Usage

Weekly Trends

Risk Detection

Dashboard APIs

---

# Phase 19
Optimization

Caching

Background Jobs

Image Compression

Database Optimization

Indexes

Lazy Loading

Pagination

Offline Sync

---

# Phase 20
Production Readiness

Unit Testing

Integration Testing

Security Audit

Performance Optimization

Crash Reporting

CI/CD

Monitoring

Docker Deployment

Documentation

---

# Folder Rules

Every feature must remain isolated.

Flutter

lib/

core/

shared/

features/

auth/

patient/

activity/

missions/

gamification/

ai_habit/

ai_cimt/

reports/

therapist/

caregiver/

Backend

app/

core/

common/

auth/

users/

activities/

missions/

imu/

camera/

ai_habit/

ai_cimt/

reports/

gamification/

therapist/

caregiver/

analytics/

notification/

Every module must contain

models

schemas

repository

service

router

dependencies

exceptions

tests

No module should access another module's database directly.

Communication should occur through services only.

---

# Coding Rules

The AI generating code MUST

• Keep modules independent.
• Never mix AI-HABIT and AI-CIMT logic.
• Never duplicate business logic.
• Write reusable services.
• Follow Clean Architecture.
• Prefer composition over inheritance.
• Use dependency injection.
• Keep APIs RESTful.
• Write production-quality code.
• Add proper logging.
• Add type hints everywhere.
• Write documentation for every public function.
• Write unit tests for business logic.
• Never generate placeholder code unless explicitly requested.
• Every phase must remain deployable before proceeding to the next phase.
• Single Flutter app only — never scaffold separate apps for Patient/Therapist/Caregiver.
• Every role-specific screen must sit under its own feature folder (features/patient, features/therapist, features/caregiver) and be reachable only through the Role Router.
• Every backend endpoint used by Therapist or Caregiver portals must enforce a role guard server-side, not just hide the UI on the client.




End of Document