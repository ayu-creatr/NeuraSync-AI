# NeuraAI - UI/UX Guidelines
Version: 1.0

---

# 1. Design Philosophy

NeuraAI is a healthcare application.

The interface should inspire:

- Trust
- Calmness
- Professionalism
- Simplicity
- Motivation

The application should never feel like a gaming app or a hospital management system.

It should feel like a modern digital rehabilitation companion.

Design Keywords

- Clean
- Soft
- Friendly
- Medical
- Minimal
- Accessible
- Modern

---

# 2. Target Users

Primary

- Stroke Patients
- Children with Cerebral Palsy
- Adults undergoing Neurorehabilitation

Secondary

- Physiotherapists
- Caregivers
- Parents

The interface must be usable even by elderly users and patients with mild motor impairments.

---

# 3. Design Style

Use a modern minimal design.

Avoid clutter.

Every screen should focus on one primary action.

Preferred Style

- Rounded cards
- Soft shadows
- Plenty of white space
- Large touch targets
- Simple illustrations
- Friendly icons

Avoid

- Too many colors
- Dense information
- Small buttons
- Medical jargon
- Complex menus

---

# 4. Color Palette

Primary Color

Medical Blue (#2F80ED)

Secondary

Soft Green (#6FCF97)

Accent

Warm Orange (#F2994A)

Success

Green

Warning

Orange

Error

Red

Background

Light Grey (#F8F9FB)

Surface

White

Text

Dark Grey

Avoid pure black backgrounds.

The application should feel bright and welcoming.

---

# 5. Typography

Use a clean sans-serif font.

Recommended

- Inter
- Poppins

Hierarchy

Heading

22–28

Title

18–20

Body

14–16

Caption

12

Always maintain good readability.

---

# 6. Icons

Use Material Icons.

Icons should be simple and recognizable.

Examples

🏠 Dashboard

🎯 Missions

📈 Progress

🏆 Rewards

📄 Reports

👨‍⚕️ Therapist

👤 Profile

Avoid decorative icons.

---

# 7. Layout Guidelines

Maintain generous spacing.

Use

8dp grid system.

Recommended spacing

8

16

24

32

Cards should have rounded corners.

Buttons should be large enough for users with limited hand dexterity.

---

# 8. Navigation

Single app, three separate bottom-nav sets — one per role shell.
After login, the Role Router loads the matching shell below; a user
only ever sees their own role's navigation, never a mix.

Patient Shell — Bottom Navigation

- Home
- Missions
- Progress
- Reports
- Profile

Therapist Shell — Bottom Navigation

- Dashboard
- Patients
- Analytics
- Reports
- Settings

Caregiver Shell — Bottom Navigation

- Home
- Missions
- Progress
- Reminders
- Profile

Avoid deep navigation.

Maximum navigation depth:

3 levels.

---

# 9. Dashboard

The dashboard should immediately answer:

What should I do today?

Display

- Greeting
- Today's Missions
- Progress
- XP
- Streak
- Quick Actions

Avoid overwhelming the user with charts.

---

# 10. Daily Missions

Each mission should be displayed as a card.

Mission Card

- Activity Name
- Difficulty
- Estimated Time
- Status
- Start Button

The Start button should be the primary action.

---

# 11. AI-HABIT Session

Flow

Start Mission

↓

Instructions

↓

Camera Preview

↓

Countdown

↓

Recording

↓

Live Feedback

↓

Mission Complete

↓

Score

↓

Rewards

The interface should remain distraction-free during therapy.

---

# 12. AI-CIMT Dashboard

Focus on simple insights.

Display

- Today's Arm Usage
- Weekly Trend
- Symmetry
- Active Time
- Progress Chart

Avoid technical IMU terminology.

---

# 13. Gamification

Gamification should motivate without distracting.

Show

- XP
- Badges
- Daily Streak
- Weekly Streak
- Mission Completion

Animations should be short and subtle.

Avoid excessive effects.

---

# 14. Reports

Report upload should be extremely simple.

Allow

- Camera
- Gallery
- PDF

Display extracted metrics as easy-to-read cards and trend charts.

---

# 15. Therapist Portal

Same app, own shell — not a separate application. Entered only by
role = therapist via the Role Router.

Professional dashboard.

Prioritize information density over animations.

Display

- Patient List
- Compliance
- AI-HABIT Scores
- AI-CIMT Trends
- Clinical Reports
- Notes

Use tables, charts, and cards.

---

# 16. Caregiver Portal

Same app, own shell — not a separate application. Entered only by
role = caregiver via the Role Router.

Keep the interface simple.

Display

- Today's Missions
- Progress
- Reminders
- Achievements

Avoid complex analytics.

---

# 17. Animations

Animations should communicate state changes.

Examples

- Mission Completed
- Badge Earned
- Loading
- Success

Animation duration

200–400 ms

---

# 18. Accessibility

Support

- Large touch targets
- High contrast
- Large fonts
- Simple language
- Color-blind friendly palette

Avoid relying only on color to communicate status.

---

# 19. Responsive Design

Support

- Android Phones
- Tablets

Design mobile-first.

---

# 20. Component Library

Create reusable components.

- Primary Button
- Secondary Button
- App Card
- Mission Card
- Progress Card
- Report Card
- Analytics Card
- Bottom Navigation
- Progress Ring
- Line Chart
- Loading Indicator
- Empty State
- Error State

Never duplicate UI components.

---

# 21. UX Principles

Every screen should answer three questions.

1. Where am I?

2. What should I do?

3. What happens next?

Primary actions should always be obvious.

Minimize the number of taps required to complete common tasks.

---

# 22. AI Coding Guidelines

The AI generating Flutter UI should:

- Follow Material 3.
- Use reusable widgets.
- Use AppTheme for colors and typography.
- Never hardcode colors or spacing.
- Keep screens modular.
- Follow feature-first architecture.
- Prioritize accessibility and readability.
- Use subtle animations only.
- Maintain a consistent design language across all modules.
- Never let a Patient/Therapist/Caregiver shell import another shell's screens — share only via `shared/` widgets.
- Bottom nav / shell must come from the Role Router, never hardcoded per screen.

---

# Final Design Goal

NeuraAI should feel like a premium healthcare application.

It should combine the professionalism of a medical platform with the warmth and simplicity of a wellness application.

Patients should feel encouraged and supported, while therapists should experience an efficient, information-rich dashboard.

The overall experience should be calm, trustworthy, modern, and easy to use.

END OF DOCUMENT