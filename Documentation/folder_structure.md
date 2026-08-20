# NeuraAI - Folder Structure

Version: 1.0

This is the single source of truth for project layout. The Folder
Rules in implementaion.md and any structure notes in techstack.md
must defer to this file — if they conflict, this file wins.

---

# Backend (FastAPI)

```
backend/
  app/
    core/                  # config, security, DI container, exceptions
      config.py
      security.py
      logging.py
      exceptions.py
    common/                # shared base models, pagination, response envelope
      base_model.py
      response.py
    api/
      v1/
        router.py          # aggregates all module routers
    auth/
      models.py
      schemas.py
      repository.py
      service.py
      router.py
      dependencies.py
      exceptions.py
      tests/
    users/                 # patients, therapists, caregivers profiles
      models.py
      schemas.py
      repository.py
      service.py
      router.py
      dependencies.py
      tests/
    activities/
      models.py schemas.py repository.py service.py router.py tests/
    missions/
      models.py schemas.py repository.py service.py router.py tests/
    imu/
      models.py schemas.py repository.py service.py router.py tests/
    camera/
      models.py schemas.py repository.py service.py router.py tests/
    ai_habit/
      models.py schemas.py repository.py service.py router.py tests/
    ai_cimt/
      models.py schemas.py repository.py service.py router.py tests/
    reports/
      models.py schemas.py repository.py service.py router.py tests/
    gamification/
      models.py schemas.py repository.py service.py router.py tests/
    therapist/
      models.py schemas.py repository.py service.py router.py tests/
    caregiver/
      models.py schemas.py repository.py service.py router.py tests/
    analytics/
      models.py schemas.py repository.py service.py router.py tests/
    notification/
      models.py schemas.py repository.py service.py router.py tests/
  alembic/
    versions/
  tests/
    conftest.py
  main.py
  Dockerfile
  requirements.txt / pyproject.toml
  .env.example
```

Every module folder (auth, users, activities, missions, imu, camera,
ai_habit, ai_cimt, reports, gamification, therapist, caregiver,
analytics, notification) always contains the same 6 files:
`models.py`, `schemas.py`, `repository.py`, `service.py`,
`router.py`, `dependencies.py`, plus a `tests/` folder.

Rule: a module's `repository.py` is the only file allowed to touch
its own database tables. No module imports another module's
`repository.py` — cross-module data access goes through that
module's `service.py`.

---

# Frontend (Flutter)

```
lib/
  core/                    # theming, routing, DI, constants
    theme/
      app_theme.dart
      app_colors.dart
      app_typography.dart
    router/
      app_router.dart      # go_router config, Role Router lives here
      route_guards.dart
    di/
      providers.dart
    constants/
    utils/
  shared/                  # cross-role reusable widgets ONLY
    widgets/
      primary_button.dart
      app_card.dart
      progress_ring.dart
      line_chart.dart
      loading_indicator.dart
      empty_state.dart
      error_state.dart
    models/                # DTOs shared across features
  features/
    auth/
      data/                # repositories, api clients
      domain/               # entities, use cases
      presentation/
        screens/            # splash, login, register, forgot_password
        widgets/
        providers/           # Riverpod StateNotifiers
    patient/
      dashboard/
      missions/
      activity_library/
      gamification/
      ai_habit_session/
      reports/
      profile/
      (each with data/ domain/ presentation/)
    therapist/
      dashboard/
      patient_list/
      patient_detail/
      analytics/
      notes/
      profile/
      (each with data/ domain/ presentation/)
    caregiver/
      dashboard/
      missions/
      reminders/
      progress/
      profile/
      (each with data/ domain/ presentation/)
  main.dart
pubspec.yaml
```

Rule: `features/patient/`, `features/therapist/`, and
`features/caregiver/` never import from one another. Anything two or
more roles need lives in `shared/`. This is enforced code review, not
just convention — a PR that imports across role features should be
rejected.

Rule: no screen calls an API client directly. Screens →
Riverpod provider → `domain` use case → `data` repository → API
client. This mirrors the backend's service/repository separation.

---

# Documentation folder

```
Documentation/
  requirements.md
  techstack.md
  implementaion.md
  ui_ux_guidelines.md
  database_schema.md
  folder_structure.md        (this file)
  api_specification.md       (planned)
  cursor_rules.md            (planned)
```

---

# Naming Reference (from techstack.md §72)

| Item | Convention |
|---|---|
| Dart/Python variables & functions | camelCase (Dart), snake_case (Python) |
| Classes | PascalCase |
| Constants | UPPER_SNAKE_CASE |
| Database tables | snake_case |
| API routes | kebab-case |
| Folder/file names | snake_case |

End of Document
