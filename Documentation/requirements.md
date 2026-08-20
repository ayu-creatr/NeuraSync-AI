# NeuraAI - Requirements Specification
Version: 1.0

---

# 1. Project Vision

NeuraAI is an AI-assisted neurorehabilitation platform for upper-limb rehabilitation.

The platform aims to bridge the gap between clinic visits by providing:

- Guided home rehabilitation
- Continuous arm-use monitoring
- Clinical report digitization
- Therapist analytics
- Patient motivation through gamification

NeuraAI assists therapists and patients; it does not replace clinical decision-making.

---

# 2. Objectives

- Improve rehabilitation adherence.
- Quantify therapy performance objectively.
- Measure real-world affected-arm usage.
- Digitize physiotherapy reports.
- Provide actionable insights to therapists.
- Keep patients motivated through gamification.

---

# 3. User Roles

NeuraAI ships as a single Flutter app. After login, the user's role
determines which portal shell they land on — Patient, Therapist, or
Caregiver. There is no separate app per role; each shell is an
isolated module (own navigation, own screens) within the same app,
and the backend enforces role-based access per API regardless of UI.

## Patient

- Register and log in
- Complete daily rehabilitation missions
- View progress
- Upload reports
- Receive rewards and reminders

---

## Therapist

- View assigned patients
- Review AI-HABIT performance
- Review AI-CIMT analytics
- View clinical reports
- Add notes and recommendations

---

## Caregiver

- View daily missions
- Track completion
- Receive reminders
- Monitor patient progress

---

# 4. Core Modules

## Authentication

The system shall provide:

- User Registration
- Login
- Logout
- Forgot Password
- JWT Authentication
- Role-based Access Control

---

## Patient Dashboard

The patient dashboard shall display:

- Today's missions
- Progress summary
- XP
- Badges
- Streak
- Weekly progress
- Notifications

---

## Activity Library

The application shall maintain a predefined rehabilitation activity library.

Each activity contains:

- Name
- Description
- Difficulty
- Instructions
- Required Objects
- Demonstration Media

Examples

- Fold Towel
- Open Bottle
- Carry Tray
- Brush Teeth
- Stack Cups
- Button Shirt

---

## Daily Mission Engine

The system shall:

- Generate daily rehabilitation missions.
- Select activities from the activity library.
- Avoid excessive repetition.
- Maintain configurable difficulty.

---

# 5. AI-HABIT

Purpose

Evaluate structured rehabilitation sessions.

Inputs

- Camera
- Bilateral IMU

The system shall evaluate:

- Task completion
- Correct object usage
- Hand participation
- Movement quality
- Bilateral coordination
- Repetitions
- Smoothness

Outputs

- Mission Score
- Completion Status
- Affected Arm Participation
- Feedback

AI-HABIT runs only during active rehabilitation sessions.

---

# 6. Gamification

Purpose

Increase patient motivation.

The system shall provide:

- XP
- Badges
- Achievements
- Daily Streak
- Weekly Streak
- Mission History

Gamification consumes AI-HABIT outputs only.

It performs no AI analysis.

---

# 7. AI-CIMT

Purpose

Measure spontaneous affected-arm use during daily life.

Inputs

- Bilateral IMU only

Camera must not be used.

Outputs

- Daily Usage
- Healthy Arm Usage
- Symmetry
- Activity Duration
- Daily Trends
- Weekly Trends
- Monthly Trends

AI-CIMT operates independently from AI-HABIT.

---

# 8. Smart Reports

Patients shall be able to upload:

- Images
- PDFs

The system shall:

- Perform OCR
- Extract rehabilitation metrics
- Store standardized data
- Generate trend graphs
- Generate AI summaries

Examples

- ROM
- MAS
- QUEST
- PMAL

---

# 9. Therapist Portal

The Therapist Portal is a role-gated shell inside the same NeuraAI
app (not a separate application). Therapist accounts land here
immediately after login and never see patient-only screens.

Therapists shall be able to:

- View patients
- Review therapy history
- Review AI-HABIT scores
- Review AI-CIMT trends
- Review uploaded reports
- Add notes
- View analytics

The therapist remains responsible for treatment decisions.

---

# 10. Caregiver Portal

The Caregiver Portal is a role-gated shell inside the same NeuraAI
app (not a separate application). Caregiver accounts land here
immediately after login and never see clinical or patient-session
screens.

Caregivers shall be able to:

- View missions
- Track completion
- Receive reminders
- View simplified progress

Clinical analytics shall not be exposed.

---

# 11. Notifications

The system shall support:

- Mission reminders
- Appointment reminders
- Achievement notifications
- Weekly summaries

---

# 12. Analytics

The platform shall generate:

- Daily summaries
- Weekly summaries
- Monthly summaries
- Compliance statistics
- Progress trends
- Recovery trends

---

# 13. Hardware Requirements

Current Prototype

- Android Phone
- Phyphox IMU

Future

- ESP32 + MPU6050
- BLE Wearables
- Medical-grade IMUs

Business logic must remain hardware-independent.

---

# 14. Functional Requirements

The system shall:

- Authenticate users securely.
- Support three user roles.
- Generate daily rehabilitation missions.
- Evaluate rehabilitation performance using AI-HABIT.
- Reward patients using Gamification.
- Monitor daily arm usage using AI-CIMT.
- Process uploaded clinical reports.
- Display therapist analytics.
- Display caregiver progress.
- Store patient history.
- Support real-time communication.
- Maintain session history.

---

# 15. Non-Functional Requirements

The system shall be:

- Modular
- Scalable
- Maintainable
- Secure
- Responsive
- Extensible
- Cross-platform
- Hardware-independent

Target response time:

- API <300 ms
- WebSocket latency <100 ms
- App startup <2 seconds

---

# 16. Business Rules

- AI-HABIT runs only during therapy.
- AI-CIMT runs independently throughout the day.
- Gamification never performs AI evaluation.
- Camera is used only by AI-HABIT.
- AI-CIMT never uses camera data.
- Therapist recommendations are advisory.
- Patients own their data.
- Every module contributes to a unified patient profile.

---

# 17. User Flow

Patient Login

↓

Today's Missions

↓

AI-HABIT Evaluation

↓

Mission Score

↓

Gamification

↓

Daily Progress

↓

Background AI-CIMT Monitoring

↓

Report Upload

↓

Therapist Review

---

# 18. Acceptance Criteria

The project is considered complete when:

✓ Authentication works

✓ Patient app is functional

✓ Daily missions are generated

✓ AI-HABIT evaluates rehabilitation sessions

✓ Gamification rewards users

✓ AI-CIMT generates daily analytics

✓ Reports are digitized successfully

✓ Therapist dashboard is functional

✓ Caregiver portal is functional

✓ All APIs are documented

✓ All modules are independently testable

---

# 19. Future Scope

- Personalized rehabilitation plans
- BLE wearable support
- Smartwatch integration
- Voice-guided therapy
- Tele-rehabilitation
- Hospital EMR integration
- Federated learning
- Personalized AI recommendations

---

# Development Environment

## Primary Code Editor

The project will be developed using **Antigravity**, an AI-assisted code editor built on the VS Code ecosystem.

### Required Extensions

- Flutter
- Dart
- GitLens
- Error Lens
- Better Comments

## Required SDKs

- Flutter SDK (Latest Stable)
- Android SDK
- Android Command-line Tools
- Android Platform Tools
- Android Build Tools
- OpenJDK 17

## Development Commands

```bash
flutter doctor
flutter pub get
flutter run
flutter test
flutter analyze

End of Document