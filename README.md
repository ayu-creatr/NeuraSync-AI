# NeuraAI - Neurorehabilitation Platform

NeuraAI is a single-app, role-based platform designed to support stroke and cerebral palsy patients during rehabilitation through AI-driven movement monitoring, gamified daily missions, and clinical reports.

---

## Architecture Diagram

```mermaid
graph TD
    subgraph FastAPI Backend
        A[Gateway Router] --> B[Authentication Service]
        A --> C[Gamification Service]
        A --> D[Activities Service]
        A --> E[Missions Engine]
        A --> F[IMU Sensor Service]
        A --> G[WebSocket Manager]
    end

    subgraph Flutter Client
        H[Role Router GoRouter] -->|Redirect| I[Patient Portal Shell]
        H -->|Redirect| J[Therapist Portal Shell]
        H -->|Redirect| K[Caregiver Portal Shell]
        
        I --> L[Dashboard]
        I --> M[Activity Library]
        I --> N[Missions Checklist]
        I --> O[IMU Sensor Framework]
        
        O <-->|WebSocket / HTTP| G
        L <-->|HTTP| B
        M <-->|HTTP| D
        N <-->|HTTP| E
    end
```

---

## Folder Structure

```
NeuraLink/
├── Documentation/       # System specifications & phase roadmaps
├── backend/            # FastAPI Backend
│   ├── app/
│   │   ├── api/        # Root endpoint aggregators
│   │   ├── auth/       # User & role authentication
│   │   ├── activities/ # Rehabilitation exercise catalog
│   │   ├── missions/   # Daily task scheduler & tracking
│   │   ├── imu/        # Sensor logs & uploads
│   │   ├── core/       # Configurations & WebSocket managers
│   │   └── common/     # Generic envelopes & database abstractions
│   └── main.py
└── frontend/           # Flutter Mobile/Web Application
    ├── lib/
    │   ├── core/       # Routing, theming, & shared providers
    │   ├── shared/     # Generic layout widgets
    │   └── features/   # Role modules (auth, patient, therapist, caregiver)
    └── pubspec.yaml
```

---

## Instructions to Run the Application

### 1. Start the Backend Server (FastAPI)
Ensure you have Python 3.10+ installed.

```bash
# Navigate to backend directory
cd backend

# Install dependencies
pip install -r requirements.txt
pip install email-validator

# Run the local Uvicorn development server
python -m uvicorn main:app --host 0.0.0.0 --port 8000 --reload
```
The API documentation will be available at `http://localhost:8000/api/v1/docs`.

### 2. Start the Frontend App (Flutter)
Ensure you have the Flutter SDK installed and configured.

```bash
# Navigate to frontend directory
cd ../frontend

# Fetch Flutter dependencies
flutter pub get

# Run on Chrome/Web browser
flutter run -d chrome

flutter run -d chrome --web-browser-flag "--disable-web-security"

```
