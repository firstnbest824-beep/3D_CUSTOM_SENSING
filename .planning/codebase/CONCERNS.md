# Concerns

Mapping created: 2026-02-10

## Known Issues (v1)
1.  **Dependency Versions**:
    - `flutter_riverpod` (v2.5.1) vs `flutter_test` dependency conflicts required careful selection.
    - `go_router` older version (13.x) used for stability.

2.  **Native Integration**:
    - `NativeCameraView` currently relies on hardcoded resolution (1920x1080) in `ImageReader`. Should be dynamic based on device capabilities.
    - Exposure locking logic is basic; doesn't track current exposure value before locking, just sets `AE_LOCK`.
    - `takePicture` saves to app-specific storage. Gallery access requires further integration (Phase 3).

3.  **Performance**:
    - "Lightweight AR" (Gyroscope) is a visual trick, not true World-Locked AR. Dots will drift.
    - Large image files (1920x1080) stored locally might fill storage quickly if not managed/cleaned up.

4.  **Platform Support**:
    - **Android Only**. iOS implementation is stubbed/missing.
    - Clean Architecture structure is ready for iOS, but `core/native` needs iOS-equivalent code.

## Tech Debt
- **Error Handling**: Currently using basic `try-catch` blocks and `SnackBar`. Needs a robust global error handling system (e.g., `Failure` classes).
- **Testing**: Native code (Kotlin) is currently untested via automation. Requires manual verification.
