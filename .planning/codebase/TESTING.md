# Testing

Mapping created: 2026-02-10

## Frameworks
- **Unit/Widget**: `flutter_test` (SDK).
- **Mocks**: `mockito` (v5.x) or `mocktail`.

## Structure
- `test/` directory mirrors `lib/` structure.
- `test/features/scan/domain/`: Unit tests for Entities/UseCases.
- `test/features/scan/data/`: Unit tests for Repositories (mocking Data Sources).
- `test/features/scan/presentation/`: Widget tests for Screens.

## Strategy
1.  **Domain Logic**: High coverage required for `ScanSession` state transitions.
2.  **Repositories**: Mock external dependencies (File I/O) to verify logic.
3.  **UI**: Smoke tests to ensure widgets render and basic interactions work.
4.  **Native**: Manual testing on device required (Camera behavior, Permissions).
