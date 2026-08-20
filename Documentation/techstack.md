# NeuraAI
# Technology Stack & Software Architecture
Version: 1.0

---

# 1. Introduction

## Purpose

This document defines the official technology stack, architecture, design principles,
coding standards, and development guidelines for NeuraAI.

It serves as the primary reference for developers and AI coding assistants
(Cursor, Claude Code, GPT, Gemini CLI, Windsurf, Roo Code, etc.).

Every implementation should strictly follow this document.

The objective is to build a scalable, modular, maintainable, production-ready
digital rehabilitation platform.

---

# 2. Project Overview

NeuraAI is an AI-assisted neurorehabilitation platform designed for stroke,
cerebral palsy, and upper-limb rehabilitation.

The platform focuses on three major clinical dimensions:

1. Structured Home Rehabilitation (AI-HABIT)
2. Daily Functional Arm Usage Monitoring (AI-CIMT)
3. Clinical Report Intelligence

The platform is NOT intended to replace physiotherapists.

Instead, it objectively measures patient performance between clinical visits
and provides meaningful analytics for therapists.

---

# 3. Design Philosophy

Every technology selection must satisfy the following principles.

## Modular

Every feature exists independently.

Examples

Authentication

AI-HABIT

AI-CIMT

Gamification

Reports

Therapist Portal

Caregiver Portal

Each module owns:

- APIs
- Models
- Services
- Database logic
- Business rules

No module should directly access another module's internal logic.

---

## Scalable

The system should support

10 users

100 users

10,000 users

without changing architecture.

Scaling should occur through infrastructure,
not code rewrites.

---

## Maintainable

Each feature must remain isolated.

Changing AI-HABIT must never require changes
inside AI-CIMT.

Changing Reports should never affect Authentication.

---

## AI-first

Artificial Intelligence is treated as an independent service.

Business logic should NEVER directly contain AI algorithms.

Instead,

Client

↓

Backend

↓

AI Service

↓

Prediction

↓

Backend

↓

Client

---

## Hardware Independent

NeuraAI should never depend on one hardware device.

Today's provider

Phone + Phyphox

Future

ESP32 + MPU6050

Future

Commercial Wearable

Future

Smartwatch

Future

Medical-grade IMU

Business logic should never know which hardware
generated sensor data.

---

# 4. High-Level System Architecture

                    NeuraAI Platform

                           │

          ┌────────────────────────────────┐
          │                                │
          ▼                                ▼

   Flutter Mobile App             Therapist Dashboard

          │                                │

          └──────────────┬─────────────────┘
                         │

                 FastAPI Backend

                         │

      ┌────────────────────────────────────────────┐

      │                Core Services               │

      ├────────────────────────────────────────────┤

      │ Authentication                             │

      │ User Management                            │

      │ Daily Missions                             │

      │ Activity Library                           │

      │ Gamification                               │

      │ AI-HABIT                                  │

      │ AI-CIMT                                   │

      │ Report Intelligence                        │

      │ Notifications                              │

      │ Analytics                                  │

      └────────────────────────────────────────────┘

                         │

      ┌──────────────────────────────────────┐

      │                                      │

 PostgreSQL                        AI Services

                                          │

                      ┌───────────────────────────────┐

                      │                               │

                 MediaPipe

                 YOLO

                 OpenCV

                 OCR

                 Sensor Fusion

                 Future Deep Learning Models

---

# 5. Why Flutter?

Flutter is selected because NeuraAI requires

• Camera

• Sensors

• Animations

• Realtime Communication

• Charts

• Notifications

• Offline Support

Flutter provides all of these from a single framework.

Advantages

✓ One codebase

✓ Native performance

✓ Excellent UI

✓ Large package ecosystem

✓ Strong camera support

✓ BLE support

✓ WebSocket support

✓ Excellent documentation

Future

Android

iOS

Tablet

Web (limited)

---

# 6. Flutter Architecture

The mobile application follows
Feature First + Clean Architecture.

lib/

core/

shared/

features/

Each feature remains isolated.

Example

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

notifications/

Every feature contains

presentation/

domain/

data/

models/

repositories/

services/

widgets/

This separation improves maintainability.

---

# 7. State Management

Riverpod

Reason

Provider becomes difficult to manage
as applications grow.

Riverpod offers

Compile-time safety

Dependency injection

Testing support

Lazy initialization

Better scalability

Every screen must access business logic
through Providers.

UI should never directly call APIs.

---

# 8. Navigation

Package

go_router

Reason

Declarative routing

Deep linking

Authentication guards

Nested routes

Web support

Future scalability

---

# 9. Local Storage

Hive

Purpose

Store

Offline missions

Cached profile

Gamification state

Recent reports

Settings

Secure credentials must NEVER be stored inside Hive.

---

# 10. Secure Storage

flutter_secure_storage

Purpose

JWT

Refresh Tokens

Encryption Keys

Sensitive configuration

Reason

Uses

Android Keystore

iOS Keychain

---

# 11. Networking

Dio

Reason

Interceptors

Authentication

Logging

Timeout handling

Retry mechanism

Multipart uploads

File downloads

Every API call must use Dio.

Never use raw HTTP package.

---

# 12. Realtime Communication

Package

web_socket_channel

Purpose

Realtime IMU

Realtime AI feedback

Mission updates

Gamification

Notifications

The application must automatically reconnect
when connection drops.

---

# 13. Camera

Package

camera

Purpose

AI-HABIT

Capabilities

Live Preview

Frame Capture

Video Recording

Resolution Control

Flash

Camera Selection

The camera module should remain independent.

No AI logic should exist inside camera code.

---

# 14. Charts

Package

fl_chart

Used for

Daily Progress

Weekly Progress

AI-CIMT Trends

ROM Trends

Mission Scores

Therapist Dashboard

---

# 15. Animations

Use

Flutter Animation Framework

Lottie

Purpose

XP

Rewards

Achievements

Mission Completion

Loading Screens

Never overuse animations.

Focus on smooth UX.

---

# 16. Backend Selection

Backend Framework

FastAPI

Reason

NeuraAI is an AI-first application.

Python provides direct compatibility with

MediaPipe

OpenCV

PyTorch

TensorFlow

YOLO

OCR

Scientific Computing

Using Node.js would require maintaining
a separate AI service.

FastAPI allows

REST APIs

WebSockets

Async

Background Jobs

Automatic Documentation

Dependency Injection

High Performance

---

# 17. Backend Architecture

The backend follows

Clean Architecture

Feature First

Repository Pattern

Dependency Injection

Structure

app/

core/

common/

auth/

users/

activities/

missions/

imu/

camera/

gamification/

ai_habit/

ai_cimt/

reports/

therapist/

caregiver/

analytics/

notifications/

Every module owns

Models

Schemas

Repository

Service

Router

Dependencies

Exceptions

Tests

No module accesses another module's database directly.

Communication occurs only through services.

---

# 18. API Design

Architecture

REST

Versioning

/api/v1/

Future

/api/v2/

Every endpoint returns

status

message

data

errors

timestamp

No endpoint should return inconsistent responses.

---

# 19. Logging

Use

Python Logging

Levels

DEBUG

INFO

WARNING

ERROR

CRITICAL

Every exception must be logged.

Sensitive information must never be logged.

---

# 20. Configuration Management

Environment variables

Development

.env

Production

Secret Manager

Never hardcode

Passwords

API Keys

JWT Secret

Database URL

Firebase Keys

Gemini Keys

OpenAI Keys

AWS Keys

End of Part 1


# 21. Database Selection

## Database

PostgreSQL 17+

---

## Why PostgreSQL?

NeuraAI stores highly structured healthcare data.

Examples

- Patients
- Therapists
- Daily Missions
- Activities
- AI-HABIT Scores
- AI-CIMT Analytics
- Clinical Reports
- Notifications
- Gamification
- Sessions

These entities have strong relationships.

A relational database is therefore preferred.

Advantages

✓ ACID Transactions

✓ Strong consistency

✓ Foreign Keys

✓ JSON Support

✓ Excellent indexing

✓ Window Functions

✓ Extensions

✓ Mature ecosystem

✓ Open Source

---

## Why NOT MongoDB?

MongoDB is excellent for document storage.

However NeuraAI contains

Patient

↓

Daily Missions

↓

Mission Attempts

↓

Gamification

↓

Clinical Reports

↓

Analytics

↓

Therapist Review

This data is relational.

Maintaining relationships in MongoDB would introduce
additional complexity.

Therefore

Primary Database

PostgreSQL

---

# 22. ORM

ORM

SQLAlchemy 2.x

Reason

• Mature

• Type-safe

• Async Support

• Large Community

• Clean Repository Pattern

Never write raw SQL inside business services.

Complex SQL should exist inside repositories only.

---

# 23. Database Migration

Migration Tool

Alembic

Purpose

Version control database schema.

Never manually modify production databases.

Every schema modification must be performed using migrations.

Example

Create Patients

↓

Migration

↓

Commit

↓

Deploy

↓

Production

---

# 24. Database Design Philosophy

The database follows

Normalization

3NF

Every entity owns its own table.

Relationships are explicit.

Example

Patient

Therapist

Activity

Mission

MissionAttempt

MissionScore

Reward

Badge

Report

ReportMetrics

Notification

Settings

UserSession

IMUSession

SensorFrame

DailyAnalytics

WeeklyAnalytics

MonthlyAnalytics

Avoid storing duplicated data.

---

# 25. Repository Pattern

Every database interaction must pass through a repository.

Example

Controller

↓

Service

↓

Repository

↓

Database

Never

Controller

↓

Database

Repositories isolate persistence logic from business logic.

---

# 26. Authentication

Authentication Method

JWT

Access Token

Refresh Token

Access Token

Short Lifetime

Refresh Token

Long Lifetime

Flow

Login

↓

Access Token

↓

Authenticated APIs

↓

Token Expired

↓

Refresh

↓

New Token

Passwords

BCrypt Hashing

Never store plaintext passwords.

---

# 27. User Roles

Three primary roles

Patient

Therapist

Caregiver

Future

Administrator

Researcher

Each role receives its own permissions.

Authorization is Role Based.

One Flutter app, one codebase. Role determines which portal shell
(Patient / Therapist / Caregiver) the Role Router loads after login.
Backend must also enforce role guards per endpoint — client-side
routing alone is not authorization.

---

# 28. API Security

Every API requires

Authentication

Authorization

Validation

Rate Limiting

Input Sanitization

Every request should be validated using Pydantic models.

Never trust client input.

---

# 29. Validation

Validation Library

Pydantic v2

Purpose

Input validation

Output validation

Serialization

Documentation

Every API Request

↓

Validated

↓

Business Logic

↓

Database

Never process unvalidated data.

---

# 30. Background Processing

Background Worker

Celery

Broker

Redis

Used For

Report OCR

AI Processing

Video Processing

Notifications

Email

Weekly Reports

Analytics

Long-running AI tasks must NEVER block API requests.

---

# 31. Cache Layer

Redis

Purpose

Caching

Sessions

OTP

Temporary AI Results

Realtime Data

WebSocket Presence

Leaderboard

Mission Cache

Do not use PostgreSQL as cache.

---

# 32. File Storage

Development

Local Storage

Production

AWS S3

Alternative

Supabase Storage

Files

Report PDFs

Images

Videos

Activity Assets

Never store files inside PostgreSQL.

Only store metadata.

---

# 33. WebSocket Architecture

Purpose

Realtime communication

Used By

AI-HABIT

IMU Stream

Mission Updates

Gamification

Notifications

Architecture

Flutter

↓

WebSocket Gateway

↓

FastAPI

↓

Broadcast Manager

↓

Subscribers

Each connected device has

Connection ID

User ID

Session ID

Heartbeat

Automatic reconnect must be implemented.

---

# 34. Sensor Abstraction

One of the core architectural principles.

Business modules must NEVER depend on hardware.

Create an abstract interface.

SensorProvider

↓

PhyphoxProvider

↓

ESP32Provider

↓

Future Wearable Provider

AI-HABIT consumes

SensorProvider

not

Phyphox

This allows replacing hardware without modifying business logic.

---

# 35. Current Development Hardware

Development Hardware

Android Phone

↓

Phyphox

↓

WiFi

↓

WebSocket

↓

Backend

Advantages

No hardware cost

High quality IMU

Easy debugging

Fast iteration

Future

ESP32

↓

MPU6050

↓

BLE/WiFi

↓

Same Backend APIs

Backend should not require changes.

---

# 36. IMU Data Format

Every sensor provider must output

Timestamp

Acceleration X

Acceleration Y

Acceleration Z

Gyroscope X

Gyroscope Y

Gyroscope Z

Sampling Rate

Device ID

Session ID

Raw hardware packets should never reach business logic.

Providers normalize data first.

---

# 37. Sensor Processing Pipeline

Raw Sensor

↓

Calibration

↓

Noise Filtering

↓

Normalization

↓

Interpolation

↓

Feature Extraction

↓

Business Logic

AI-HABIT and AI-CIMT always consume normalized data.

---

# 38. Computer Vision Stack

Libraries

MediaPipe

OpenCV

Ultralytics YOLO

Responsibilities

MediaPipe

Hand Landmarks

Pose Landmarks

YOLO

Object Detection

Bottle

Cup

Drawer

Towel

Tray

OpenCV

Image Processing

Frame Manipulation

Drawing

Preprocessing

Camera module should never contain business logic.

---

# 39. AI Architecture

NeuraAI separates AI into independent services.

AI-HABIT

AI-CIMT

Report AI

Future Recommendation AI

Each AI module owns

Models

Inference

Utilities

Evaluation

Testing

They never call each other directly.

---

# 40. AI-HABIT Pipeline

Camera

↓

Object Detection

↓

Pose Detection

↓

Sensor Provider

↓

Movement Analysis

↓

Fusion Engine

↓

Task Evaluation

↓

Mission Score

↓

Gamification

Gamification never performs AI.

---

# 41. AI-CIMT Pipeline

Sensor Provider

↓

Filtering

↓

Daily Statistics

↓

Movement Symmetry

↓

Affected Arm %

↓

Trend Analysis

↓

Dashboard

No camera.

No activity recognition.

Runs independently.

---

# 42. Smart Report AI Pipeline

Upload

↓

OCR

↓

Clinical Parser

↓

Metric Extraction

↓

Database

↓

Graphs

↓

Trend Analysis

LLMs are optional.

OCR should never depend on an LLM.

---

# 43. OCR Stack

Primary

PaddleOCR

Alternative

EasyOCR

Image Processing

OpenCV

Pipeline

Image

↓

Enhancement

↓

OCR

↓

Text

↓

Clinical Parser

↓

Structured Data

---

# 44. AI Models

Development

Rule-based Algorithms

Thresholds

Statistical Methods

Phase Two

Machine Learning

Phase Three

Deep Learning

Never start with Deep Learning.

Collect data first.

---

# 45. API Documentation

FastAPI automatically generates

Swagger UI

OpenAPI

Every endpoint must include

Description

Input Schema

Output Schema

Errors

Examples

The API documentation must always remain updated.

End of Part 2

# 46. AI-HABIT Architecture

## Purpose

AI-HABIT is responsible for evaluating structured rehabilitation activities.

It only runs when the patient intentionally starts a rehabilitation session.

It does NOT perform continuous monitoring.

---

## Inputs

AI-HABIT consumes two independent data streams.

### Camera

Responsible for understanding the rehabilitation task.

Examples

- Which activity is being performed?
- Which rehabilitation object is present?
- Are both hands visible?
- Has the object been manipulated correctly?
- Was the task completed?

Camera provides context.

It does NOT measure movement quality.

---

### IMU

Responsible for understanding motion.

Examples

- Wrist acceleration
- Wrist rotation
- Movement smoothness
- Movement symmetry
- Contribution of each arm
- Repetitions
- Velocity
- Active movement duration

IMU provides movement quality.

It does NOT understand the task.

---

## Fusion Engine

Both streams are synchronized.

Camera Stream
        │
        │
        ▼

        Fusion Engine

        ▲
        │
        │

IMU Stream

The Fusion Engine evaluates

• Was the activity completed?

• Was the correct object used?

• Was the affected arm sufficiently involved?

• Was compensation observed?

• Was movement smooth?

• Should corrective feedback be generated?

Output

Mission Score

Affected Arm %

Movement Quality

Task Completion

Feedback

---

## Feedback Engine

The feedback engine produces immediate guidance.

Examples

Good bilateral coordination.

Try using your affected hand more.

Slow down your movement.

Excellent job.

Feedback should always be encouraging.

Never use negative language.

---

## Session Lifecycle

Mission Started

↓

Camera Activated

↓

IMU Activated

↓

Fusion Engine

↓

Evaluation

↓

Mission Score

↓

Gamification

↓

Mission Ends

After the mission ends

Camera stops.

IMUs stop streaming for AI-HABIT.

---

# 47. Gamification Architecture

Gamification is NOT an AI module.

It only consumes AI-HABIT outputs.

Input

Mission Score

↓

XP Calculator

↓

Badge Engine

↓

Streak Engine

↓

Achievements

↓

Patient Dashboard

Gamification never accesses

Camera

IMU

Computer Vision

Movement Analysis

Its responsibility is motivation only.

---

## XP Rules

XP should depend on

Mission Completion

Task Score

Consistency

Daily Streak

Weekly Streak

Never reward partial completion excessively.

---

## Badges

Examples

First Mission

7 Day Streak

30 Day Streak

Bilateral Hero

Consistency Champion

Mission Master

Badges should remain configurable.

Do not hardcode them.

---

# 48. AI-CIMT Architecture

Purpose

Estimate spontaneous affected-arm use throughout daily life.

AI-CIMT runs independently from AI-HABIT.

It does not require camera input.

---

## Inputs

Only IMU.

Never Camera.

Never Object Detection.

Never Activity Recognition.

---

## Processing

Raw IMU

↓

Filtering

↓

Movement Segmentation

↓

Feature Extraction

↓

Affected Arm %

↓

Healthy Arm %

↓

Symmetry

↓

Trend Analysis

↓

Dashboard

---

## Metrics

Daily Active Duration

Affected Arm Usage

Healthy Arm Usage

Contribution Ratio

Symmetry

Hourly Trends

Weekly Trends

Monthly Trends

Possible Learned Non-use

---

## Outputs

Daily Dashboard

Weekly Dashboard

Monthly Dashboard

Trend Graphs

Risk Indicators

These outputs are available to both patients and therapists.

---

# 49. Smart Report AI

Purpose

Digitize physiotherapy reports.

Patient uploads

Image

or

PDF

↓

OCR

↓

Clinical Parser

↓

Standardized Metrics

↓

Database

↓

Trend Graphs

---

## Supported Metrics

Examples

ROM

MAS

QUEST

PMAL

Grip Strength

Range of Motion

Assessment Scores

The parser should be configurable.

New metrics should be added without changing business logic.

---

## OCR Pipeline

Upload

↓

Image Enhancement

↓

OCR

↓

Clinical Parser

↓

Metric Extractor

↓

Validation

↓

Database

---

## AI Summaries

Large Language Models are only used for

Clinical summaries

Simple explanations

Trend descriptions

LLMs should never extract structured metrics directly.

---

# 50. Therapist Portal

Purpose

Provide clinicians with objective patient analytics.

The therapist portal is an independent module (own screens, own nav)
inside the same Flutter app — not a separate app/build. A single
build ships all three role shells; Go Router selects the correct
shell after login based on the user's role.

---

## Features

Patient List

Patient Details

Mission Analytics

AI-HABIT Results

AI-CIMT Trends

Clinical Reports

Weekly Summary

Compliance

Risk Indicators

Recommendations

Appointment Notes

---

## Therapist Workflow

Login

↓

Patient List

↓

Patient Details

↓

Weekly Review

↓

Clinical Decision

The therapist remains responsible for treatment decisions.

NeuraAI only provides objective analytics.

---

# 51. Caregiver Portal

Purpose

Support home rehabilitation.

Caregivers receive

Mission reminders

Daily progress

Achievements

Compliance

Simple notifications

The caregiver portal intentionally excludes advanced analytics.

---

# 52. Notification Service

Notification Types

Mission Reminder

Medication Reminder

Appointment Reminder

Achievement

Weekly Summary

System Notification

Notifications should be event-driven.

---

# 53. Analytics Engine

Purpose

Generate long-term rehabilitation insights.

Inputs

AI-HABIT

↓

AI-CIMT

↓

Clinical Reports

↓

Compliance

↓

Analytics Engine

Outputs

Progress Trends

Recovery Curves

Risk Detection

Improvement Rate

Consistency

Weekly Summary

Monthly Summary

The Analytics Engine performs aggregation only.

It never modifies patient data.

---

# 54. Recommendation Engine

Purpose

Generate therapist-assisted recommendations.

Input

Mission History

AI-CIMT Trends

Clinical Reports

Compliance

↓

Recommendation Engine

↓

Suggestions

Examples

Increase bilateral activities.

Repeat towel-folding exercises.

Encourage affected-hand use during meals.

Reduce task difficulty.

Recommendations are suggestions only.

Therapists always make final clinical decisions.

---

# 55. Event-Driven Architecture

NeuraAI modules communicate using events.

Example

Mission Completed

↓

AI-HABIT

↓

Mission Evaluated

↓

Gamification

↓

XP Awarded

↓

Notification

↓

Dashboard Updated

No module should directly call another module whenever events can be used.

This improves scalability and maintainability.

---

# 56. Central Patient Profile

Every module contributes to one patient profile.

Authentication

↓

Patient

↓

AI-HABIT

↓

AI-CIMT

↓

Reports

↓

Gamification

↓

Analytics

↓

Therapist Portal

Each module owns its own data.

The patient profile aggregates it.

No module owns the complete patient profile.

---

# 57. Core Principle

NeuraAI answers two different rehabilitation questions.

AI-HABIT

"Did the patient correctly perform today's prescribed rehabilitation activities?"

AI-CIMT

"Outside therapy, how much did the patient naturally use the affected arm?"

These questions must remain independent throughout the software architecture.

They share only the patient profile.

They never depend on each other's business logic.

End of Part 3


# 58. Software Architecture Principles

NeuraAI follows the following architectural principles.

- Clean Architecture
- Feature First
- SOLID Principles
- Repository Pattern
- Dependency Injection
- Domain Driven Design (Lightweight)
- API First
- Event Driven Communication
- Modular Design
- Single Responsibility

Every module should be completely independent.

No feature should directly depend on another feature's implementation.

---

# 59. Feature-First Folder Structure

## Flutter

lib/

```
core/
│
├── config/
├── constants/
├── enums/
├── errors/
├── exceptions/
├── extensions/
├── network/
├── services/
├── theme/
├── utils/
└── widgets/
```

shared/

```
models/
widgets/
components/
services/
helpers/
```

features/

```
auth/
patient/
activities/
missions/
gamification/
imu/
camera/
ai_habit/
ai_cimt/
reports/
therapist/
caregiver/
analytics/
notifications/
settings/
```

Every feature contains

```
presentation/

data/

domain/

models/

repositories/

providers/

services/

widgets/

utils/
```

---

## FastAPI

app/

```
core/
common/
config/
middleware/
dependencies/

modules/

    auth/

    users/

    activities/

    missions/

    imu/

    camera/

    ai_habit/

    ai_cimt/

    gamification/

    reports/

    therapist/

    caregiver/

    analytics/

    notifications/
```

Each module

```
router.py

service.py

repository.py

schemas.py

models.py

dependencies.py

exceptions.py

events.py

tests/
```

No module should access another module's database models directly.

---

# 60. Clean Architecture

Every feature follows

Presentation

↓

Application

↓

Domain

↓

Repository

↓

Database

Presentation Layer

Only UI.

Never contains business logic.

Application Layer

Coordinates use cases.

Business Layer

Contains business rules.

Repository Layer

Database only.

Infrastructure Layer

External services

Storage

Firebase

OCR

LLM

Camera

WebSockets

---

# 61. SOLID Principles

Single Responsibility

One class

One responsibility.

Example

MissionService

Should only manage missions.

Never calculate XP.

Never process IMU.

Open Closed

Modules should be extendable without modification.

Liskov

Derived classes should replace base classes safely.

Interface Segregation

Create small interfaces.

Bad

Sensor

Good

AccelerometerProvider

GyroscopeProvider

CameraProvider

Dependency Inversion

Depend on abstractions.

Never implementations.

---

# 62. Dependency Injection

Every service should receive dependencies
through constructors.

Never instantiate inside business logic.

Bad

MissionService()

↓

new RewardService()

Good

MissionService(

RewardService

Repository

Logger

)

This improves testing.

---

# 63. Repository Pattern

Controllers never access database.

Correct

Controller

↓

Service

↓

Repository

↓

Database

Wrong

Controller

↓

Database

Repositories own SQL.

Services own business logic.

---

# 64. Service Layer

Services contain

Business Rules

Validation

Calculations

Decision Making

Repositories contain

CRUD

Queries

Indexes

Filtering

Sorting

Services should never write SQL.

---

# 65. DTO (Data Transfer Objects)

Every API should expose DTOs.

Never expose database entities.

Request DTO

↓

Validation

↓

Business Logic

↓

Response DTO

Never return ORM models directly.

---

# 66. API Standards

Every endpoint

/api/v1/

Naming

GET

/api/v1/patients

GET

/api/v1/patients/{id}

POST

/api/v1/patients

PUT

/api/v1/patients/{id}

DELETE

/api/v1/patients/{id}

Never use verbs.

Good

/activities

Bad

/getActivities

---

# 67. API Response Format

Every API returns

```
{
    "success": true,
    "message": "",
    "data": {},
    "timestamp": "",
    "errors": []
}
```

Never return inconsistent formats.

---

# 68. Error Handling

Create custom exceptions.

AuthenticationException

MissionException

ValidationException

SensorException

AIException

OCRException

Never throw generic Exception.

---

# 69. Logging

Every module owns a logger.

Log

API requests

Errors

Warnings

AI execution time

Mission completion

WebSocket connections

Never log

Passwords

JWT

Personal information

Medical records

---

# 70. Configuration

Everything configurable.

Mission duration

Sampling frequency

XP rewards

Badge thresholds

Notification timing

Never hardcode values.

---

# 71. Environment Variables

Development

.env

Production

Secret Manager

Store

Database URL

JWT Secret

Firebase

Gemini API

AWS Keys

SMTP

Never commit .env

---

# 72. Naming Conventions

Variables

camelCase

Functions

camelCase

Classes

PascalCase

Constants

UPPER_SNAKE_CASE

Database Tables

snake_case

API Routes

kebab-case

Keep names descriptive.

Avoid abbreviations.

---

# 73. Asynchronous Programming

Use async whenever possible.

Especially

Database

OCR

AI

Uploads

Notifications

WebSockets

Never block API threads.

---

# 74. Background Jobs

Background workers process

OCR

Report Parsing

AI Processing

Email

Weekly Analytics

Never execute heavy AI synchronously.

---

# 75. Event Driven Communication

Modules communicate using events.

Mission Completed

↓

Gamification

↓

Notification

↓

Analytics

No direct coupling.

---

# 76. Testing Strategy

Every module requires

Unit Tests

Integration Tests

API Tests

End-to-End Tests

Business logic should achieve high test coverage.

Target

>80%

---

# 77. Git Strategy

Branches

main

develop

feature/*

bugfix/*

release/*

Never commit directly to main.

---

# 78. Documentation

Every public function

Docstring

Every API

Swagger

Every module

README

Architecture Diagram

Examples

---

# 79. Coding Style

Maximum function size

≈50 lines

Maximum class size

≈300 lines

Break complex logic into smaller services.

Prefer composition over inheritance.

Avoid duplicate code.

Follow DRY.

---

# 80. AI Coding Guidelines

AI assistants generating code must follow these rules.

1. Never mix AI-HABIT and AI-CIMT logic.

2. Never place business logic inside Flutter UI.

3. Never perform database operations inside controllers.

4. Never expose ORM models through APIs.

5. Never duplicate code.

6. Use dependency injection.

7. Write modular services.

8. Add proper type hints.

9. Write documentation.

10. Generate production-quality code.

11. Every feature must compile independently.

12. Keep every module isolated.

13. Never hardcode configuration values.

14. Prefer interfaces over concrete implementations.

15. Use reusable widgets in Flutter.

16. Every backend module must include tests.

17. Every Flutter feature should remain self-contained.

18. Avoid circular dependencies.

19. Keep APIs RESTful.

20. Every new feature must follow the same architecture.

---

# 81. Definition of Done

A phase is considered complete only if

✓ Code compiles

✓ Unit tests pass

✓ APIs documented

✓ No hardcoded values

✓ Logging added

✓ Error handling complete

✓ Database migrations created

✓ UI responsive

✓ Feature tested independently

Only then should the next phase begin.

---

# 82. Long-Term Scalability Goals

The architecture should support future expansion without major refactoring.

Future modules may include

- Smartwatch integration
- BLE wearable IMUs
- ESP32 + MPU6050 hardware
- AI voice assistant
- Remote therapist teleconsultation
- Hospital EMR integration
- FHIR/HL7 interoperability
- Research data export
- Multi-language rehabilitation content
- Cloud AI inference
- Personalized rehabilitation recommendation models

All future features must integrate through well-defined APIs and event-driven communication rather than tightly coupling to existing modules.

---

# End of Part 4

# 83. Development Environment

Every developer should use a consistent development environment.

## Operating System

Recommended

- Windows 11 (Development)
- Ubuntu 24.04 LTS (Production)
- macOS (Supported)

---

## Required Software

Flutter SDK (Latest Stable)

Android Studio

VS Code

Python 3.12+

PostgreSQL 17+

Redis

Docker Desktop

Git

GitHub Desktop (Optional)

Postman

TablePlus / pgAdmin

Phyphox (Android)

---

## Python Environment

Always use a virtual environment.

Recommended

venv

Never install dependencies globally.

---

## Flutter Version

Always use the latest stable Flutter release.

Do not use beta or master channels.

---

## Package Management

Flutter

pub

Backend

pip

Never manually download packages.

All dependencies must exist inside

pubspec.yaml

or

requirements.txt

---

# 84. Backend Dependencies

Core

FastAPI

Uvicorn

SQLAlchemy

Alembic

Pydantic

Python-Jose

Passlib

AsyncPG

Celery

Redis

---

AI

OpenCV

MediaPipe

Ultralytics

NumPy

SciPy

Pandas

Scikit-Learn

PyTorch (Future)

TensorFlow (Optional Future)

---

OCR

PaddleOCR

EasyOCR

pdfplumber

PyMuPDF

Pillow

---

Utilities

Loguru

python-dotenv

httpx

orjson

pytest

pytest-asyncio

---

# 85. Flutter Dependencies

State Management

Riverpod

Navigation

go_router

Networking

Dio

Realtime

web_socket_channel

Storage

Hive

flutter_secure_storage

Camera

camera

Charts

fl_chart

Animations

lottie

Image

image_picker

cached_network_image

Permissions

permission_handler

Notifications

firebase_messaging

flutter_local_notifications

Utilities

intl

uuid

equatable

freezed

json_serializable

---

# 86. Docker Architecture

Every service should run independently.

                Docker Compose

        ┌─────────────────────────┐

        │ Flutter (Development)   │

        │ FastAPI                 │

        │ PostgreSQL              │

        │ Redis                   │

        │ Celery Worker           │

        │ Celery Beat             │

        └─────────────────────────┘

Every service must have its own Dockerfile.

---

# 87. CI/CD Pipeline

GitHub

↓

Pull Request

↓

Run Tests

↓

Static Analysis

↓

Build Docker Images

↓

Deploy Staging

↓

Manual Approval

↓

Deploy Production

Every pull request must pass

Formatting

Linting

Tests

Build

before merging.

---

# 88. Code Quality

Backend

black

ruff

isort

mypy

Frontend

dart format

flutter analyze

No code should be merged with warnings.

---

# 89. API Versioning

Every API begins with

/api/v1/

Future

/api/v2/

Never introduce breaking API changes.

Deprecated APIs should remain supported during migration.

---

# 90. Security Principles

Patient data is sensitive.

Follow healthcare-inspired security practices.

Passwords

BCrypt

JWT

HTTPS Only

Input Validation

Every Request

Output Validation

Every Response

SQL Injection Protection

ORM Only

XSS Protection

Sanitize Inputs

Rate Limiting

Sensitive Data Encryption

Audit Logging

Never expose

Passwords

Tokens

Medical Reports

Internal IDs

Stack traces

---

# 91. Data Privacy

Patient owns their data.

Therapists only access assigned patients.

Caregivers access linked patient accounts.

Future support

Consent Management

Research Export

Data Deletion Requests

Data Portability

---

# 92. Performance Guidelines

Target

App Launch

<2 seconds

API

<300 ms

Mission Loading

<500 ms

WebSocket Latency

<100 ms

Camera

30 FPS minimum

Database Queries

Indexed

Avoid N+1 Queries

Lazy Load Images

Paginate Lists

Compress Uploads

---

# 93. Monitoring

Production Monitoring

Backend

Prometheus

Grafana

Sentry

Flutter

Firebase Crashlytics

Firebase Analytics

Track

API Errors

Crash Reports

WebSocket Disconnects

AI Failures

Database Errors

Background Job Failures

---

# 94. Backup Strategy

Database

Daily Backup

File Storage

Weekly Backup

Retention

90 Days

Database migrations should always be reversible.

---

# 95. Scalability Strategy

Future scaling should occur horizontally.

FastAPI

↓

Load Balancer

↓

Multiple API Instances

↓

Shared PostgreSQL

↓

Redis

↓

Celery Workers

↓

Storage

The architecture should support

100,000+ users

without major refactoring.

---

# 96. Offline Support

Patient application should function even with intermittent internet.

Offline Features

View Today's Missions

Mission Instructions

Previously Downloaded Activities

Progress History

Settings

Queued Uploads

Once internet returns

↓

Automatic Synchronization

---

# 97. Accessibility

The application should support

Large Text

High Contrast

Voice Instructions (Future)

Color-blind Friendly UI

Large Buttons

Simple Navigation

Minimal Cognitive Load

Especially important for

Stroke Survivors

Children

Older Adults

---

# 98. Internationalization

Architecture must support

English

Hindi

Future Languages

All user-visible strings should use localization files.

Never hardcode UI text.

---

# 99. AI Model Lifecycle

Every AI model follows

Training

↓

Validation

↓

Versioning

↓

Deployment

↓

Monitoring

↓

Retraining

Every model should have

Model Version

Training Dataset

Metrics

Deployment Date

Rollback Strategy

---

# 100. Future AI Roadmap

Current

Rule-Based

↓

Statistical Features

↓

Machine Learning

↓

Deep Learning

↓

Personalized Rehabilitation Models

↓

Federated Learning (Future)

Never optimize for future complexity before collecting sufficient data.

---

# 101. Future Hardware Support

Current

Phone + Phyphox

↓

ESP32 + MPU6050

↓

BLE IMU

↓

Commercial Wearables

↓

Medical-grade IMUs

Business logic must remain unchanged.

Only SensorProvider implementations should change.

---

# 102. Development Roadmap Alignment

Development must strictly follow

implementation.md

Technology choices must strictly follow

tech_stack.md

Functional requirements must strictly follow

requirements.md

If conflicts occur

Priority Order

1. requirements.md

2. tech_stack.md

3. implementation.md

---

# 103. AI Coding Instructions

Any AI assistant generating code for NeuraAI must follow these rules.

DO

✓ Follow Clean Architecture

✓ Follow Feature First

✓ Keep modules isolated

✓ Write reusable components

✓ Use dependency injection

✓ Use repository pattern

✓ Write production-ready code

✓ Write tests

✓ Document APIs

✓ Follow SOLID principles

✓ Add logging

✓ Add type hints

✓ Write scalable code

✓ Prefer composition

✓ Use asynchronous programming where appropriate

✓ Keep business logic independent from UI

✓ Build modules incrementally according to implementation phases

DO NOT

✗ Mix AI-HABIT and AI-CIMT logic

✗ Place business logic in UI widgets

✗ Access the database directly from API routers

✗ Hardcode secrets or configuration

✗ Duplicate code

✗ Create tightly coupled modules

✗ Skip validation

✗ Return ORM models directly

✗ Write placeholder implementations without marking them

✗ Introduce circular dependencies

✗ Ignore documentation

---

# 104. Definition of Production Ready

A feature is production ready only if it satisfies all of the following.

✓ Functional requirements completed

✓ Unit tests passing

✓ Integration tests passing

✓ API documented

✓ Error handling implemented

✓ Logging implemented

✓ Configuration externalized

✓ Security reviewed

✓ Database migrations created

✓ Responsive UI completed

✓ Performance acceptable

✓ Accessibility reviewed

✓ Code formatted

✓ Static analysis clean

✓ Docker build successful

✓ CI pipeline passing

Only after meeting these criteria should the feature be merged into the main branch.

---

# 105. Final Vision

NeuraAI is designed as a modular, AI-assisted digital neurorehabilitation platform.

The architecture intentionally separates:

- Structured rehabilitation (AI-HABIT)
- Continuous functional monitoring (AI-CIMT)
- Clinical report intelligence
- Motivation through gamification
- Therapist analytics
- Caregiver support

Each subsystem remains independently scalable while contributing to a unified patient profile.

The platform is designed to evolve from a smartphone-based prototype using Phyphox to a production-ready healthcare ecosystem supporting dedicated wearable IMUs, cloud AI services, and clinical deployments—without requiring major architectural changes.

This document serves as the authoritative technical specification for all future development.

END OF DOCUMENT