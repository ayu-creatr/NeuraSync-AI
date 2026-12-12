0. Patient Registration — Affected Hand Setup
This is something I would definitely add to the registration/onboarding flow.
Flow
Create Account
      ↓
Patient Details
      ↓
Rehabilitation Setup
      ↓
Which hand is affected?
      ↓
┌────────────────────────────┐
│                            │
│   ○ Left Hand              │
│                            │
│   ○ Right Hand             │
│                            │
│   ○ Both Hands             │
│                            │
└────────────────────────────┘
      ↓
Confirm
      ↓
Patient Home
I would not bury this inside Profile Settings.
It is clinically important because subsequent analysis needs to know:
Affected Hand
      ↓
AI-HABIT
      ↓
"Is affected hand participating?"
      ↓
AI-CIMT
      ↓
"Affected vs healthy hand usage"
      ↓
Reports
      ↓
"Recovery / usage trend"
Also, I would allow the therapist to modify this later if the patient's clinical situation changes.
________________________________________
SECTION 1 — DAILY TASKS
This is your AI-HABIT section.
The purpose isn't simply:
"Do today's exercises."
It is:
Perform a prescribed real-world rehabilitation activity while NeuraAI observes the patient using Camera + IMU and evaluates whether the task was performed correctly.
Main flow
DAILY TASKS
     │
     ▼
Today's Tasks
     │
     ├── Task 1: Fold Towel
     ├── Task 2: Open Bottle
     ├── Task 3: Pick & Place
     └── Task 4: Hand Movement
            │
            ▼
       Select Task
            │
            ▼
      Task Instructions
            │
            ▼
     Sensor Preparation
            │
     ┌──────┴───────┐
     ▼              ▼
 Camera ON       IMU ON
     │              │
     └──────┬───────┘
            ▼
      Sensor Check
            │
            ▼
      "Ready to Start"
            │
            ▼
       Perform Task
            │
     ┌──────┴─────────────┐
     ▼                    ▼
 Camera Analysis       IMU Analysis
     │                    │
     │                    │
     └──────────┬─────────┘
                ▼
          AI-HABIT Fusion
                │
      ┌─────────┼─────────┐
      ▼         ▼         ▼
 Task Done   Hand Usage  Movement
                        Quality
      │         │         │
      └─────────┼─────────┘
                ▼
            Task Score
                │
                ▼
          Task Completed
                │
                ▼
        Feedback / Summary
                │
                ▼
           XP + Streak
During the task screen
This screen should be extremely focused.
Don't put graphs, reports, notifications, navigation etc. everywhere.
Something like:
← Daily Task

Fold the Towel

━━━━━━━━━━━━━━━━━━

       02:34

     ● Recording

Camera       ✓ ON
Left IMU     ✓ Connected
Right IMU    ✓ Connected

━━━━━━━━━━━━━━━━━━

        12 / 15
       Repetitions

Movement Quality
████████████░░  84%

Affected Hand
██████████░░░░  76%

━━━━━━━━━━━━━━━━━━

        [ Finish Task ]
The patient should immediately understand:
"Sensors are working → I'm doing the task → NeuraAI is analyzing me."
________________________________________
SECTION 2 — AI-CIMT / ALL-DAY MONITORING
This is fundamentally different.
There is no prescribed task here.
The patient wears IMUs on both hands while going about their normal routine.
AI-CIMT MONITOR
       │
       ▼
Connect Left IMU
       +
Connect Right IMU
       │
       ▼
   Start Monitoring
       │
       ▼
┌───────────────────────┐
│ Monitoring Active     │
│                       │
│ Left IMU     ●        │
│ Right IMU    ●        │
│                       │
│ Wearing: 06h 42m      │
└───────────────────────┘
       │
       ▼
Collect movement data
throughout the day
       │
       ▼
AI-CIMT Processing
       │
       ├───────────────┐
       ▼               ▼
Affected Hand      Healthy Hand
Usage              Usage
       │               │
       └───────┬───────┘
               ▼
          Comparison
               │
               ▼
        Daily Report
               │
               ▼
       Progressive Reports
Inside this section I would have two major tabs:
AI-CIMT

[ TODAY ]     [ PROGRESS ]
TODAY
Shows:
•	IMU wearing duration 
•	Affected-hand usage 
•	Healthy-hand usage 
•	Usage percentage 
•	Activity duration 
•	Symmetry/contribution 
•	Monitoring status 
•	Timeline of usage 
For example:
Today's AI-CIMT

Monitoring
06h 42m

        Hand Usage

Affected        Healthy
  38%             62%

████████░░       ████████████

Movement Timeline

08 AM  ███
10 AM  ███████
12 PM  ██
02 PM  ██████
04 PM  ████
06 PM  ███████

IMU Status
Left       ● Connected
Right      ● Connected
PROGRESS
This is not today's report.
It should show:
AI-CIMT Progress

[ Week ] [ Month ] [ Custom ]

Affected Hand Usage
        ↗ 38% → 47%

Healthy Hand Usage
        ↘ 62% → 53%

Usage Trend
     ╱╲
    ╱  ╲___
___╱       ╲____

Weekly Comparison

Week 1     31%
Week 2     36%
Week 3     41%
Week 4     47%
That gives the patient the distinction you specifically requested:
Daily = "What happened today?"
Progress = "How am I changing over time?"
________________________________________
SECTION 3 — REPORTS & AI INSIGHTS
This should become the central evidence/history section.
And I would actually divide it into three sources:
                 REPORTS & INSIGHTS
                         │
       ┌─────────────────┼─────────────────┐
       ▼                 ▼                 ▼
 Uploaded Clinical   AI-CIMT          Daily Task
 Reports             Reports          Reports
       │                 │                 │
       └─────────────────┼─────────────────┘
                         ▼
                  Combined Insights
                         │
                         ▼
                   Trends / Graphs
                         │
                         ▼
                 Overall AI Summary
Upload flow
Reports
   │
   ▼
[ + Upload Report ]
   │
   ▼
Take Photo / Select Photo / PDF
   │
   ▼
Upload
   │
   ▼
AI Processing
   │
   ├── OCR
   ├── Extract statistics
   ├── Identify measurements
   └── Structure historical data
   │
   ▼
Graphs + Trends
   │
   ▼
AI Summary
   │
   ▼
Save to Report History
Your roadmap specifically says uploaded images/PDFs should go through OCR, structured clinical measurements should be extracted, graphs/trends generated, and the LLM should only be used for summarization—not OCR. 
Report section could have:
REPORTS & INSIGHTS

┌─────────────────────────┐
│ Overall Recovery        │
│                         │
│        72%              │
│      Improving ↗        │
└─────────────────────────┘

[ Clinical Reports ]
[ AI-CIMT Reports ]
[ Daily Task Reports ]

──────────────

Recovery Trends

     ╱────╲
 ___╱      ╲____

──────────────

Latest AI Insight

"Your affected-hand usage has
increased over the last 3 weeks..."

──────────────

Report History

• Clinical Report — Aug 20
• AI-CIMT Weekly — Aug 19
• Daily Task Summary — Aug 18
This is much more meaningful than the current generic PatientProgressScreen, which currently mixes several clinical intelligence widgets into one page. 
________________________________________
SECTION 4 — GAMIFICATION
This should not interfere with clinical information.
It is the motivation layer.
GAMIFICATION
     │
     ├── Daily Streak
     │
     ├── XP
     │
     ├── Level
     │
     ├── Badges
     │
     ├── Achievements
     │
     ├── Daily Challenges
     │
     └── Rewards
Example:
        🔥 12 DAY STREAK

       Level 8
      ███████░░░  820/1000 XP

━━━━━━━━━━━━━━━━━━

Today's Goals

✓ Complete Daily Tasks
✓ Wear IMU for 6 hours
○ Complete today's challenge

━━━━━━━━━━━━━━━━━━

Achievements

🏆 First Week
🔥 7 Day Streak
💪 Consistency
🎯 Perfect Task

━━━━━━━━━━━━━━━━━━

        [ View Rewards ]
The important point is:
Gamification consumes results. It doesn't perform clinical analysis.
For example:
AI-HABIT
   │
   └── Task completed
          ↓
        +50 XP
          ↓
      Streak +1


AI-CIMT
   │
   └── Monitoring goal achieved
          ↓
       +30 XP
That respects your roadmap's rule that gamification consumes AI-HABIT outputs rather than doing movement analysis itself. 
________________________________________
Final Patient Navigation
Now I would make the actual patient shell very simple:
                    PATIENT HOME
                         │
        ┌────────────────┼────────────────┐
        │                │                │
        ▼                ▼                ▼
   DAILY TASKS       AI-CIMT          REPORTS
        │                │                │
        │                │                │
        └────────────────┼────────────────┘
                         │
                         ▼
                   GAMIFICATION
But for the mobile bottom navigation, I'd use:
┌───────────────────────────────────────────┐
│                                           │
│              CURRENT SCREEN               │
│                                           │
│                                           │
├───────────────────────────────────────────┤
│                                           │
│  🏠       ✋        📊        🎮           │
│ Tasks   AI-CIMT   Reports    Rewards      │
│                                           │
└───────────────────────────────────────────┘
I would NOT have:
•	Dashboard 
•	Missions 
•	Progress 
•	Alerts 
•	Profile 
as the five primary tabs like the current implementation.
That's exactly where the existing flow becomes confusing. Your current patient shell has Dashboard / Missions / Progress / Alerts / Profile, while Gamification isn't even reachable and AI-CIMT doesn't have a patient screen. 
Instead:
Tasks | AI-CIMT | Reports | Rewards
Then:
•	Notifications → bell in the top-right 
•	Profile/settings → avatar in the top-right 
•	Activity library → accessible from Daily Tasks 
•	Individual task session → full-screen flow 
•	IMU connection → inside AI-CIMT 
•	Clinical report upload → inside Reports 
This gives the patient four mental buckets, exactly matching your product.
The complete patient journey becomes:
                 CREATE ACCOUNT
                       │
                       ▼
             AFFECTED HAND SETUP
              Left / Right / Both
                       │
                       ▼
                 PATIENT HOME
                       │
       ┌───────────────┼────────────────┐
       │               │                │
       ▼               ▼                ▼
   DAILY TASKS      AI-CIMT          REPORTS
       │               │                │
 Camera + IMU       Both IMUs       Upload Reports
       │               │                │
       ▼               ▼                ▼
   AI-HABIT        All-Day Data     AI Analysis
       │               │                │
       ▼               ▼                ▼
 Task Evaluation    Daily Report     Graphs
       │               │                │
       │               ▼                ▼
       │          Progress Report    AI Summary
       │               │                │
       └───────────────┼────────────────┘
                       ▼
                 GAMIFICATION
                       │
              XP / Streak / Badges
                       │
                       ▼
                  MOTIVATION
This is the flow I would use as the foundation for the UI design. It is much closer to the actual NeuraAI product than the previous generic rehabilitation dashboard.

