# Conventions

Mapping created: 2026-02-10

## Code Style
- **Linter**: Strictly follow `flutter_lints`.
- **Formatting**: `dart format` (80 chars line length default, though 100-120 often tolerated).

## Architecture Rules
1.  **Dependency Rule**: Domain layer must NOT depend on Data or Presentation layers.
2.  **Immutability**: All State and Entity classes must be immutable (use `freezed`).
3.  **State Management**: Use `StateNotifier` or `Notifier` from Riverpod. Avoid `setState` for complex logic.
4.  **Error Handling**: Use `Either<Failure, Success>` (via dartz) or specific Exception classes in Domain layer. (Currently simplified to Exceptions for v1).

## Naming
- **Directories**: `lowercase_snake_case`. Feature folders should be nouns (`scan`, `gallery`).
- **Files**: `lowercase_snake_case.dart`.
- **Classes**: `UpperCamelCase`.
- **Impl Classes**: Suffix with `Impl` (e.g., `SessionRepositoryImpl`).
- **Providers**: Suffix with `Provider` (e.g., `scanControllerProvider`).

## Testing Strategy
- **Unit Tests**: Test Domain (Entities/UseCases) and Data (Repositories) with `mockito`.
- **Widget Tests**: Test Presentation (Screens/Widgets) using `flutter_test`.
- **Integration Tests**: Minimal for now, focus on manual verification of Native features.

## Git Workflow (Antigravity Style)
- **Commits**: Conventional Commits (e.g., `feat: add camera exposure lock`, `fix: resolve encoding issue`).
- **Branches**: Feature branches from `main`.
