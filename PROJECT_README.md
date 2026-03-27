# AI Career Guidance & Academic Advisory App

## Project Overview
A production-ready, AI-powered mobile application helping students in Maharashtra discover personalized career paths, colleges, and entrance exams.

## Tech Stack
- **Frontend**: Flutter (Stable)
- **State Management**: Riverpod
- **Backend Services**: Firebase (Auth, Firestore, Storage, Cloud Functions)
- **ML Engine**: Python (scikit-learn / Random Forest)
- **Deployment**: Firebase App Distribution (Android), Firebase Hosting (Web Admin)

## Architecture
The app follows **Clean Architecture** principles:
- **Presentation Layer**: UI Widgets, Riverpod Providers.
- **Domain Layer**: Entities, Use Cases, Repository Interfaces (Pure Dart).
- **Data Layer**: DTOs, Repository Implementations, Data Sources (Firestore/API).

### Diagram
```mermaid
graph TD
    UI[Flutter UI] --> Providers[Riverpod State]
    Providers --> UseCases[Domain Use Cases]
    UseCases --> Repos[Repository Interface]
    Repos --> DataImpl[Data Repository Impl]
    DataImpl --> Remote[Remote Data Source]
    DataImpl --> Local[Local Cache]
    Remote --> Firebase[Firebase Services]
    Remote --> MLService[ML Cloud Function]
```

## Database Schema (Firestore)

### `users/{userId}`
- `name`: String
- `email`: String
- `role`: "student" | "admin" | "counselor"
- `class`: String ("10th", "12th")
- `marks`: Map<String, double>
- `interests`: List<String>
- `location`: GeoPoint

### `careers/{careerId}`
- `name`: String
- `description`: String
- `salary_range`: Map<String, int>
- `required_skills`: List<String>

### `colleges/{collegeId}`
- `name`: String
- `city`: String
- `courses`: List<String> (Course IDs)
- `cutoffs`: Map<String, double>

## ML Model Details
- **Algorithm**: Random Forest Classifier
- **Input**: User marks (normalized), Interest Vector (One-Hot Encoded).
- **Output**: Top 5 Career Classes with probability scores.
- **Training**: Offline Python script (`server/ml/train_model.py`).
- **Inference**: Hosted via Firebase Cloud Functions (Python runtime).

## Setup Instructions

### Prerequisites
- Flutter SDK
- Firebase CLI
- Python 3.9+

### Local Development
1.  Clone the repo.
2.  `cd mobile` & `flutter pub get`.
3.  `flutter run`.

### Firebase Setup
1.  `firebase login`.
2.  `flutterfire configure`.

## Testing
- **Unit Tests**: `flutter test`
- **Integration Tests**: `flutter test integration_test`

## Security & Privacy
- **PII**: Minimal collection. Stored in secured Firestore collections with restricted Rules.
- **Data Retention**: User can request full deletion via "Account Settings".

## License
MIT License
