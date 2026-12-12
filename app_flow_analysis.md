# NeuraSync-AI — Complete App Flow & Screen Analysis

## App Entry Point
`main.dart` → `NeuraApp` (MaterialApp.router) → `GoRouter` with Riverpod state watching

---

## 🔐 Authentication Flow

### Screen 1: Login Screen (`/login`)
**File**: [`login_screen.dart`](file:///c:/Users/hp/Desktop/NeuraSync-AI/frontend/lib/features/auth/presentation/screens/login_screen.dart)

**What's shown:**
- ❤️ Heart icon (Material icon, not branded)
- "Welcome to NeuraAI" title
- "Neurorehabilitation Mobile Platform" subtitle
- Email + Password text fields (pre-filled with test credentials)
- "Sign In" button with loading spinner
- "Don't have an account? Register" text link

**Transitions:**
- On login success → Router auto-redirects based on role:
  - `patient` → `/patient` (PatientShell)
  - `therapist` → `/therapist` (TherapistShell)
  - `caregiver` → `/caregiver` (CaregiverShell)
- "Register" link → `/register`

---

### Screen 2: Register Screen (`/register`)
**File**: [`register_screen.dart`](file:///c:/Users/hp/Desktop/NeuraSync-AI/frontend/lib/features/auth/presentation/screens/register_screen.dart)

**What's shown:**
- "Create NeuraAI Profile" title
- Role dropdown (Patient / Therapist / Caregiver)
- Full Name, Email, Password fields
- "Create Account" button
- "Already registered? Sign In" link

**Transitions:**
- On register → routes to role-based shell
- "Sign In" link → `/login`

---

## 👤 PATIENT PORTAL — `PatientShell`
**File**: [`patient_shell.dart`](file:///c:/Users/hp/Desktop/NeuraSync-AI/frontend/lib/features/patient/patient_shell.dart)

**Shell Architecture:**
- `IndexedStack` (no animation between tabs — instant switch)
- Bottom navigation bar with 5 tabs:
  | Tab | Icon | Label | Screen |
  |-----|------|-------|--------|
  | 0 | grid_view | Dashboard | `PatientDashboardScreen` |
  | 1 | fitness_center | Missions | `MissionListScreen` |
  | 2 | insights | Progress | `PatientProgressScreen` |
  | 3 | notifications | Alerts | `NotificationInboxScreen` |
  | 4 | person | Profile | `PatientProfileScreen` |

- Active tab shows label + pill highlight (animated 200ms)
- Notification badge on Alerts tab (unread count)

---

### Tab 0 — Dashboard (`PatientDashboardScreen`)
**File**: [`patient_dashboard_screen.dart`](file:///c:/Users/hp/Desktop/NeuraSync-AI/frontend/lib/features/patient/dashboard/presentation/screens/patient_dashboard_screen.dart)

**What's shown (top → bottom scroll):**
1. **Header Row**: Avatar circle + "Good Morning, Eleanor" + live WebSocket status dot (green/yellow/red) + Activity Library icon button (top right)
2. **Streak Banner**: Amber card — "5-Day Recovery Streak Active! 🔥" + motivational text
3. **Daily Progress Hero Card**: White card with:
   - "Today's Prescriptions" title
   - "X of Y Done" pill badge
   - Linear progress bar
   - 3 stat badges: Timer · Symmetry · XP Ready
4. **"Active Rehabilitation Missions" section**: Header + "View All →" button
5. **3 Mission Cards** (first 3 of today's missions): Each card has icon, title, category/time/difficulty, and a "Start" or "Review" button

**Transitions from Dashboard:**
- Activity Library button → `Navigator.push` to `ActivityListScreen` (slide-up Material page route)
- "View All" button → switches to Tab 1 (Missions) via callback
- "Start" button on mission card → switches to Tab 1 (Missions) via same callback

---

### Tab 1 — Missions (`MissionListScreen`)
**File**: [`mission_list_screen.dart`](file:///c:/Users/hp/Desktop/NeuraSync-AI/frontend/lib/features/patient/missions/presentation/screens/mission_list_screen.dart)

**What's shown:**
- AppBar: "Prescribed Missions" (no back button — it's a tab)
- Loading spinner while fetching
- Empty state: "No missions assigned for today"
- ListView of **Mission Cards**, each card has:
  - Category chip + Difficulty label (Easy/Medium/Hard in color)
  - Mission title (large)
  - Required object + estimated time row
  - If completed: "Best Score: X.X%" in green
  - Full-width "Start Mission Session" or "Replay Mission" button

**Transitions from Missions:**
- Start button → `notifier.startSession()` (async API call) → `Navigator.push` to `MissionActiveScreen` (slide-in Material page route)

---

### Nested Screen: Mission Active (`MissionActiveScreen`)
**File**: [`mission_active_screen.dart`](file:///c:/Users/hp/Desktop/NeuraSync-AI/frontend/lib/features/patient/missions/presentation/screens/mission_active_screen.dart)

**What's shown:**
- AppBar: "Active Therapy Session" + "Cancel" button (top right)
- Mission title + category
- Timer card (MM:SS counting up live)
- IMU Motion Sensor Status bar (live phyphox sensor stream, updates in real-time)
- Instructional text: "Complete the prescribed reps with steady movements"
- "Complete Mission" green button (full width, bottom)

**Transitions from Mission Active:**
- "Cancel" button → `cancelActiveSession()` + `Navigator.pop()`
- "Complete Mission" → `completeSession(88.5 score)` → `Navigator.pop()` + SnackBar "Mission Completed! Score: 88.5 XP +50"

---

### Tab 2 — Progress (`PatientProgressScreen`)
**File**: [`patient_progress_screen.dart`](file:///c:/Users/hp/Desktop/NeuraSync-AI/frontend/lib/features/patient/reports/presentation/screens/patient_progress_screen.dart)

**What's shown:**
- AppBar: "Longitudinal Clinical Intelligence" + date range picker + refresh button
- Loading spinner while fetching
- Error state if fetch fails
- Scrollable column of **clinical intelligence widgets**:
  1. `SinceLastVisitCard` — Hero summary card
  2. `DiscrepancyAlertCard`s — Alerts if AI-HABIT vs AI-CIMT mismatch
  3. `WhatChangedCard` — Delta between sessions
  4. `AttentionCard` — Flags needing attention
  5. `MetricSummaryTableWidget` — Previous vs current metric comparison table
  6. `TrendChartWidget` — Recovery trajectory timeline graph
  7. `ReportVaultCard` — Clinical document vault

**Transitions from Progress:**
- No outbound navigation defined (self-contained)
- Date range dropdown: 4 weeks / 8 weeks / 12 weeks (reloads data)

---

### Tab 3 — Alerts (`NotificationInboxScreen`)
**File**: `notification_inbox_screen.dart`

**What's shown:**
- Notification inbox (unread badge count shown on nav tab)

---

### Tab 4 — Profile (`PatientProfileScreen`)
**File**: `patient_profile_screen.dart`

**What's shown:**
- Patient profile details

---

### Push Screen: Activity Library (`ActivityListScreen`)
**File**: `activity_list_screen.dart`
(Accessible from Dashboard via top-right icon button)

**What's shown:**
- Full activity library (predefined rehab activities like Fold Towel, Open Bottle, etc.)
- Back button returns to Dashboard

---

### Gamification Screen (`GamificationScreen`)
**File**: [`gamification_screen.dart`](file:///c:/Users/hp/Desktop/NeuraSync-AI/frontend/lib/features/patient/gamification/presentation/screens/gamification_screen.dart)

> ⚠️ **NOTE**: This screen exists in code but is NOT connected to the bottom nav bar. It is currently unreachable from the patient shell!

**What's shown:**
- AppBar: "Rewards & Achievements"
- Level + XP circular progress indicator card
- Badge grid (earned/locked badges)
- Weekly Leaderboard

---

## 🩺 THERAPIST PORTAL — `TherapistShell`
**File**: [`therapist_shell.dart`](file:///c:/Users/hp/Desktop/NeuraSync-AI/frontend/lib/features/therapist/therapist_shell.dart)

**Shell Architecture:**
- Standard AppBar with "Therapist Portal — Dr. X" title + Logout button
- Bottom navigation bar (standard Flutter BottomNavigationBar) with 3 tabs:
  | Tab | Label | Screen |
  |-----|-------|--------|
  | 0 | Patient Roster | `PatientRosterScreen` |
  | 1 | Clinic Analytics | `_TherapistAnalyticsPlaceholderScreen` (placeholder) |
  | 2 | Profile | `_TherapistProfilePlaceholderScreen` (placeholder) |

---

## 👨‍👩‍👧 CAREGIVER PORTAL — `CaregiverShell`
**File**: [`caregiver_shell.dart`](file:///c:/Users/hp/Desktop/NeuraSync-AI/frontend/lib/features/caregiver/caregiver_shell.dart)

**Architecture**: Single-page scroll (no bottom nav) with AppBar
**What's shown:**
- AppBar: Family icon + "Caregiver Portal • [Name]" + "Linked Patient: Eleanor Vance" subtitle + Notification bell + Logout
- **Patient Status Card**: Green tint card with mission completion, streak badge, progress bar
- **Scheduled Care Routine & Reminders section**: With an add button (+)
- 3 Reminder tiles (Morning / Mid-day / Evening), each with icon, title, time, and toggle switch

---

## 🗺️ Complete Navigation Map

```
App Start
├── /login (LoginScreen)
│   └── /register (RegisterScreen)
│
├── /patient (PatientShell — IndexedStack)
│   ├── Tab 0: Dashboard
│   │   ├── → ActivityListScreen [push]
│   │   └── → Tab 1 (Missions) [callback]
│   ├── Tab 1: MissionListScreen
│   │   └── → MissionActiveScreen [push]
│   │       ├── Cancel → pop
│   │       └── Complete → pop + SnackBar
│   ├── Tab 2: PatientProgressScreen (clinical reports)
│   ├── Tab 3: NotificationInboxScreen
│   └── Tab 4: PatientProfileScreen
│
├── /therapist (TherapistShell)
│   ├── Tab 0: PatientRosterScreen
│   ├── Tab 1: Placeholder (Clinic Analytics)
│   └── Tab 2: Placeholder (Profile)
│
└── /caregiver (CaregiverShell)
    └── Single scroll page (Dashboard + Reminders)
```

---

## ⚠️ Current Issues / Gaps

| Issue | Detail |
|-------|--------|
| **Gamification unreachable** | `GamificationScreen` exists but has no nav entry point in PatientShell |
| **No page transitions** | `IndexedStack` shows no animation between tabs |
| **No splash/onboarding** | App goes straight to Login — no branding intro |
| **MissionActive uses push route** | Different from tab-based nav — inconsistent style |
| **AI-CIMT module absent** | No screen/tab for AI-CIMT monitoring in patient shell |
| **Therapist tabs 1 & 2 are placeholders** | Analytics and Profile screens are empty stubs |
| **Caregiver has no bottom nav** | Single-page, no navigation structure |
| **Login screen branding is generic** | Material heart icon, plain card style |

---

## 🔄 Current Transition Behavior Summary

| Transition | Method | Animation |
|-----------|--------|-----------|
| Tab switching (Patient) | `IndexedStack` setState | ❌ None (instant) |
| Dashboard → Activity Library | `Navigator.push` MaterialPageRoute | ✅ Slide-left |
| Missions → Mission Active | `Navigator.push` MaterialPageRoute | ✅ Slide-left |
| Mission Active → back | `Navigator.pop` | ✅ Slide-right |
| Login → Register | `context.go('/register')` GoRouter | ❌ None |
| Login → PatientShell | GoRouter redirect | ❌ None |
| Therapist tab switch | `setState` BottomNavigationBar | ❌ None |
