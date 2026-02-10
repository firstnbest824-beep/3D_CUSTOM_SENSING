# Architecture

Mapping created: 2026-02-10

## Clean Architecture + MVVM
The project strictly adheres to **Clean Architecture** principles, separating concerns into three main layers:

### 1. Presentation Layer (`features/<feature>/presentation`)
- **Responsibility**: UI rendering and user interaction.
- **Components**:
  - `Widgets`: Passive views (e.g., `ScanScreen`, `ScanOverlay`).
  - `Controllers/Notifiers`: State management logic using `Riverpod` (`ScanController`).
  - `State`: Immutable state classes (often Freezed unions).
- **Communication**: Observes `Controllers` and rebuilds on state changes.

### 2. Domain Layer (`features/<feature>/domain`)
- **Responsibility**: Business logic and enterprise rules. **Pure Dart**, no Flutter dependencies (ideally).
- **Components**:
  - `Entities`: Core business objects (`ScanSession`).
  - `Repositories (Interfaces)`: Abstract definitions of data operations (`SessionRepository`).
  - `UseCases`: Specific business actions (currently simplified into Controllers for v1).

### 3. Data Layer (`features/<feature>/data`)
- **Responsibility**: Data retrieval and persistence.
- **Components**:
  - `Repositories (Implementations)`: Concrete implementations of Domain interfaces (`SessionRepositoryImpl`).
  - `Data Sources`: Low-level data access (e.g., Local Storage, API clients).
  - `DTOs`: Data Transfer Objects (if needed for serialization separation).

## Dependency Injection (DI)
- **Framework**: `flutter_riverpod`.
- **Pattern**: Providers are declared globally or per-feature and reading/watching in widgets.
- **Example**: `sessionRepositoryProvider` is injected into `scanControllerProvider`.

## Native Integration (Platform Channels)
- **Pattern**: standard `MethodChannel` communication.
- **Dart Side**: `core/native/` contains `NativeView` widgets and `Controllers` that wrap channel complexity.
- **Native Side**: `android/.../NativeCameraView.kt` implements `PlatformView` and handles standard `MethodCall`s (`lockExposure`, `takePicture`).
