# Directory Structure

Mapping created: 2026-02-10

## High-Level Layout
- `.planning/`: GSD project management files (research, codebase map, state).
- `android/`: Native Android project (Kotlin).
- `lib/`: Flutter Dart source code.
- `test/`: Flutter unit/widget tests.
- `ios/`: Native iOS project (generated/standard).

## `lib/` (Clean Architecture)
The project follows a feature-based Clean Architecture pattern.

### `lib/core/`
Shared utilities and core infrastructure.
- `error/`: Custom exceptions & failures.
- `usecases/`: Base use case interfaces.
- `utils/`: Common helpers.
- `native/`: Platform Channel bridges (`camera_controller.dart`, `native_camera_view.dart`).

### `lib/features/`
Feature-specific modules (Vertical Slices).
- **`scan/`**: 3D Scanning Logic.
  - `data/`: Repositories (`SessionRepositoryImpl`), Data Sources.
  - `domain/`: Entities (`ScanSession`), Repositories (Interface `SessionRepository`).
  - `presentation/`: UI screens (`ScanScreen`), Providers (`ScanController`), Widgets (`ScanOverlay`).
- **`gallery/`**: Session viewing (Planned).

## Key Files
- `lib/main.dart`: App entry point, ProviderScope, Route configuration.
- `pubspec.yaml`: Dependency management.
- `android/app/src/main/kotlin/.../NativeCameraView.kt`: Core camera implementation.

## Naming Conventions
- **Files**: lower_snake_case (`scan_screen.dart`).
- **Classes**: UpperCamelCase (`ScanScreen`).
- **Variables/Methods**: lowerCamelCase (`startSession`).
- **Constants**: kUpperCamelCase (`kDefaultTimeout`).
