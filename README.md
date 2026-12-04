# Target Zero

**Precision. Speed. Accuracy.**

Target Zero is a cross-platform reaction and precision training mini-game built with Flutter and Dart. Players have 30 seconds to hit randomly positioned targets before they disappear.

## Features

- 30-second reaction challenge
- Random target positions
- Mouse and touch input
- Reaction-time tracking
- Score and combo system
- Accuracy, hits, misses, and average reaction-time results
- Increasing difficulty as successful hits accumulate
- Offline gameplay; no account or database required

## Technology

- Flutter and Dart
- Material 3 widgets
- In-memory game-session state (no database)

## Run the project

After installing Flutter and enabling the Windows or Android platform:

```bash
flutter pub get
flutter run -d windows
```

For Android, connect a device with USB debugging enabled, then run:

```bash
flutter devices
flutter run
```

## Project structure

```text
target-zero/
├── lib/
│   └── main.dart
├── test/
├── pubspec.yaml
├── analysis_options.yaml
├── .gitignore
└── README.md
```

## Controls

- Windows: click the red target.
- Android: tap the red target.

## Project author

Samer Farhat  
GitHub: https://github.com/42330372-tech

## Academic project

Individual CSCI 410 project. The student should test the application on the target platforms, understand the game logic, and maintain the source repository with their own development progress.
