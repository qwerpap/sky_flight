# Sky Flight

A Flutter mobile game featuring an endless runner-style airplane flight game with obstacle avoidance mechanics.

## 🎮 Main Functionality

**Sky Flight** is an engaging mobile game where players control an airplane by tapping to keep it flying and avoid obstacles. The app includes:

- **Menu Screen**: Main entry point with animated gradient background, featuring "Start Game" and "Leaderboard" buttons
- **Game Screen**: Interactive flight gameplay where players tap the screen to make the airplane ascend, avoiding obstacles while maintaining altitude. Features include:
  - Realistic physics simulation with gravity, velocity damping, and tap-based controls
  - Dynamic obstacle generation with randomized spawn intervals
  - Collision detection system
  - Score tracking based on survival time
  - Pause/resume functionality
  - Game over detection with restart option
  - Smooth background scrolling
- **Leaderboard Screen**: Displays top scores saved locally using SharedPreferences

## 🏗️ Architecture

The project follows **Clean Architecture** principles with clear separation of concerns:

- **Presentation Layer**: UI components, screens, widgets, and state management using BLoC/Cubit pattern
- **Domain Layer**: Business logic and models (e.g., `Obstacle`, `ScoreRecord`)
- **Data Layer**: Local data persistence via `SharedPreferences` for leaderboard storage

### Key Architectural Features

- **State Management**: BLoC pattern with Cubits for game state, navigation, and leaderboard
- **Dependency Injection**: GetIt service locator for managing dependencies
- **Navigation**: GoRouter for declarative routing with custom page transitions
- **Reusable Components**: Shared widgets library including custom buttons and dialogs
- **Service Layer**: Modular services for leaderboard management and logging
- **Theme System**: Centralized theming with custom colors, fonts, and styling

## 🛠️ Tech Stack

- **Flutter** with Dart
- **flutter_bloc** for state management
- **go_router** for navigation
- **get_it** for dependency injection
- **shared_preferences** for local data storage
- **equatable** for value equality
- **flutter_svg** for SVG graphics
- **talker_flutter** & **talker_bloc_logger** for logging and debugging

## 📱 Features

- Realistic physics simulation with gravity, velocity damping, and tap controls
- Dynamic obstacle generation with randomized patterns
- Collision detection with hitbox system
- Score tracking based on survival time
- Local leaderboard persistence
- Smooth animations and background scrolling
- Pause/resume game functionality
- Game over and restart mechanics

## 🚀 Getting Started

### Prerequisites

- **Flutter SDK**: 3.24.x or higher
- **Dart SDK**: 3.10.4 or higher (as specified in `pubspec.yaml`)

### Installation

1. Extract the project archive to your desired location

2. Navigate to the project directory:
   ```bash
   cd sky_flight
   ```

3. Install dependencies:
   ```bash
   flutter pub get
   ```

4. Run the app:
   ```bash
   flutter run
   ```

### Building for Release

**Android:**
```bash
flutter build apk --release
```

**iOS:**
```bash
flutter build ios --release
```

## 📝 Notes

- The game uses local storage (SharedPreferences) for leaderboard data
- All game assets (images, fonts) are included in the `assets/` directory
- The project uses Inter font family for consistent typography
