# Tech Stack

Mapping created: 2026-02-10

## Core Frameworks
- **Mobile**: Flutter (Dart >=3.10.8 <4.0.0)
- **Engine**: Flutter Engine (embedded Android/iOS)
- **Native Android**: Kotlin (JVM 1.8+)
- **Build System**: Gradle 8.x (Kotlin DSL support)

## Key Libraries & Packages
### State Management
- `flutter_riverpod` (^2.5.1): DI & State Management (StateNotifier, Provider).
- `freezed_annotation` (^2.4.1): Immutable data classes & unions.

### Navigation
- `go_router` (^13.2.0): Declarative routing.

### Data & I/O
- `json_annotation` (^4.8.1): JSON serialization.
- `path_provider` (^2.1.2): Local file system access.
- `sensors_plus` (^7.0.0): Gyroscope/Accelerometer access.
- `uuid` (^4.5.2): Unique ID generation.
- `intl` (^0.20.2): Localization & formatting.

### Native Integration
- **Platform Channels**: `MethodChannel` for Camera2 API bridge.
- `permission_handler` (^11.3.0): Android runtime permissions.
- `equatable` (^2.0.5): Value equality.
- `dartz` (^0.10.1): Functional programming utilities.

## Infrastructure / Tools
- **Code Generation**: `build_runner`, `freezed`, `json_serializable`.
- **Testing**: `flutter_test`.
- **Linter**: `flutter_lints` (^4.0.0).

## Environment
- **Node.js**: v20.17.0 (for GSD tools).
- **Android SDK**: API 34 (UpsideDownCake) target.
