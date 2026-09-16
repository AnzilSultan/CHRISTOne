# CHRISTOne

**Student Financial Wellbeing Platform** for CHRIST University students.

## Features

| Module | Description |
|--------|-------------|
| **Smart Meals** | Campus food discovery, meal planning, budget tracking, deals & offers |
| **Campus Connect** | Student project collaboration, event discovery, team applications |
| **Financial Dashboard** | Expense tracking, budgets, savings goals, spending analytics |
| **Profile & Settings** | User management, theme preferences, notifications |

## Tech Stack

| Layer | Technology |
|-------|-----------|
| Framework | Flutter 3.x (Dart 3.7+) |
| State Management | Riverpod 2.x |
| Navigation | GoRouter with StatefulShellRoute |
| Backend | Firebase (Auth, Firestore, Cloud Messaging) |
| Architecture | Feature-first Clean Architecture |
| UI | Material 3 + Custom Design System |

## Getting Started

### Prerequisites
- Flutter SDK 3.27+ (`flutter --version`)
- Firebase CLI (`npm install -g firebase-tools`)
- A Firebase project with Firestore, Auth, and FCM enabled

### Setup

```bash
# 1. Clone and install dependencies
git clone <repo-url>
cd MainProject
flutter pub get

# 2. Configure Firebase
flutterfire configure

# 3. Enable Auth providers in Firebase Console:
#    - Email/Password
#    - Google Sign-In

# 4. Deploy Firestore rules and indexes
firebase deploy --only firestore

# 5. (Optional) Seed sample data
cd scripts
npm init -y && npm install firebase-admin
# Place your serviceAccountKey.json in scripts/
node seed_firestore.js

# 6. Run the app
flutter run
```

### Firebase Setup Notes

After running `flutterfire configure`, uncomment the Firebase initialization in `lib/main.dart`:

```dart
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const ProviderScope(child: ChristOneApp()));
}
```

## Project Structure

```
lib/
├── main.dart                    # Entry point
├── app.dart                     # MaterialApp with theme + router
├── config/
│   ├── theme/                   # 8 design system files
│   └── router/                  # GoRouter with 22 routes
├── core/                        # 13 utility files
├── shared/widgets/              # 22 reusable components
├── services/                    # Firebase + local services
└── features/
    ├── auth/                    # Authentication (12 files)
    ├── meals/                   # Meal planning (12 files)
    ├── campus/                  # Campus connect (13 files)
    ├── dashboard/               # Financial dashboard (14 files)
    ├── home/                    # Home + notifications (2 files)
    └── profile/                 # Profile + settings (3 files)
```

## Design System

| Token | Values |
|-------|--------|
| Colors | Deep Indigo primary, Emerald success, Amber warning |
| Typography | Plus Jakarta Sans (Google Fonts) |
| Spacing | 4, 8, 12, 16, 20, 24, 32, 40, 48, 64 |
| Radius | xs(4), sm(8), md(12), lg(16), xl(24), full(999) |
| Animations | instant(100ms), fast(200ms), normal(300ms), slow(500ms) |

## Architecture

Each feature follows **Clean Architecture**:

```
feature/
├── domain/
│   ├── entities/          # Immutable business objects
│   └── repositories/      # Abstract contracts (interfaces)
├── data/
│   ├── models/            # Firestore serializable models
│   ├── datasources/       # Raw Firebase operations
│   └── repositories/      # Concrete implementations
└── presentation/
    ├── providers/         # Riverpod state management
    ├── screens/           # Full-page UI
    └── widgets/           # Feature-specific widgets
```

## Scripts

| Script | Purpose |
|--------|---------|
| `scripts/seed_firestore.js` | Populate Firestore with sample meals, projects, and events |

## License

Private — CHRIST University student project.
