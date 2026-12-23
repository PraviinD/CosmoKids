# CosmoKids — Explore, Build & Discover Space

CosmoKids is an interactive Android educational application designed to make space exploration engaging and accessible through animated planetary systems, customizable universes, and interactive learning missions.

Developed as an individual Computer Science project at Memorial University of Newfoundland using Flutter, Firebase, and the Flame game engine.

## Key Features

- **Solar System Explorer** — Explore all eight planets through animated orbits, educational facts, and Earth size comparisons.
- **Universe Builder** — Create custom planetary systems with personalized planet names, colours, sizes, and orbital settings.
- **Saved Universes** — Save, edit, reopen, and delete personalized universes using cloud storage.
- **Interactive Missions** — Complete planet-ordering, fact-matching, and orbital challenges.
- **Verified Leaderboard** — Earn points through server-side mission validation and transactional scoring.
- **Daily Space Discovery** — Discover a different astronomical object each day with NASA-referenced educational content.
- **Discovery Questions** — Practice with 30 offline educational questions and progressive difficulty levels.
- **Universe Passport** — View personalized keepsakes of saved planetary systems.
- **User Authentication** — Secure account registration, login, nickname management, and personalized learning preferences.
- **Learning Modes** — Junior and Explorer modes for different learning levels.

## Screenshots

### Explore Space

| Home | Solar System Explorer | Planet Details |
|---|---|---|
| ![Home](screenshots/home.png) | ![Solar System](screenshots/solar-system.png) | ![Planet Details](screenshots/planet-details.png) |

### Build and Learn

| Universe Builder | Planet Ordering | Planet Detective |
|---|---|---|
| ![Universe Builder](screenshots/universe-builder.png) | ![Planet Ordering](screenshots/planet-order-mission.png) | ![Planet Detective](screenshots/planet-detective.png) |

### Progress and Achievements

| Leaderboard | Saved Universes | Universe Passport |
|---|---|---|
| ![Leaderboard](screenshots/leaderboard.png) | ![Saved Universes](screenshots/saved-universes.png) | ![Universe Passport](screenshots/universe-passport.png) |


## Technology Stack

| Technology | Purpose |
|---|---|
| Flutter | Mobile application development |
| Dart | Application programming language |
| Firebase Authentication | User authentication |
| Cloud Firestore | Cloud database |
| Firebase Cloud Functions | Server-side validation and scoring |
| JavaScript / Node.js | Backend development |
| Flame | Interactive planetary animations |
| Riverpod | State management |
| GoRouter | Application navigation |
| GitHub Actions | Automated verification |
| Git | Version control |

## Software Architecture

The application follows the Model-View-ViewModel (MVVM) architecture with clearly separated responsibilities.

```text
Views
  |
ViewModels
  |
Repositories
  |
Services
  |
Firebase
```

| Directory | Responsibility |
|---|---|
| `lib/ui/` | User interfaces and ViewModels |
| `lib/data/repositories/` | Data management and business logic |
| `lib/data/services/` | Firebase integration and data services |
| `lib/domain/models/` | Domain models and validation |
| `lib/game/` | Flame-powered animations |
| `lib/routing/` | Application navigation |
| `functions/` | Backend functions and security tests |
| `test/` | Automated Flutter tests |

Firebase SDK operations are isolated within the service layer to maintain separation of concerns, testability, and maintainability.

## Security

- Firebase email/password authentication.
- Owner-scoped access to saved universes.
- Firestore Security Rules.
- Server-side mission answer validation.
- Transactional leaderboard scoring.
- Prevention of direct client-side score modification.
- Pseudonym-based leaderboard identities.
- Offline educational question bank without external AI API dependencies.

## Testing and Quality Assurance

The final academic release achieved:

- 36 passing Flutter tests.
- 19 passing Firestore security tests.
- No issues reported by Flutter Analyzer.
- Zero known production dependency vulnerabilities reported by npm audit at the time of verification.
- Manual Android application testing.

## Getting Started

### Prerequisites

- Flutter SDK
- Android SDK
- Java 21
- Node.js 22
- Firebase CLI
- A Firebase project

### Installation

Clone the repository:

```bash
git clone https://github.com/PraviinD/CosmoKids.git
cd CosmoKids
```

Install dependencies:

```bash
flutter pub get
```

Configure your own Firebase project with Authentication, Cloud Firestore, Cloud Functions, and the included security rules before running the application.

Run the application:

```bash
flutter run
```

### Run Tests

```bash
flutter analyze
flutter test
```

Backend tests:

```bash
cd functions
npm ci
npm test
```

## Development Approach

This project demonstrates mobile application development, cloud integration, software architecture, interactive animations, backend security, automated testing, and AI-assisted software engineering with manual review and verification.

## Author

**Praveen Dhanaraj**

BSc Computer Science — Memorial University of Newfoundland

GitHub: [PraviinD](https://github.com/PraviinD)

## Acknowledgements

- Memorial University of Newfoundland
- NASA educational resources
- Flutter and Firebase
- Flame Engine

Developed in 2026.