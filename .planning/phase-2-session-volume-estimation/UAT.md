# UAT: Phase 2 - Session-based Before/After Volume Estimation

## Acceptance Criteria

### 1. 세션 생성 및 Before 데이터 저장
- [ ] `POST /api/v1/sessions` 호출 시 `session_id`가 발급되어야 한다.
- [ ] 서버 로그에 "Session created"와 뎁스맵 저장 경로가 기록되어야 한다.

### 2. 세션 기반 비교 분석 (Estimate)
- [ ] `POST /api/v1/sessions/{session_id}/estimate` 호출 시 성공적으로 응답([200 OK])을 반환해야 한다.
- [ ] 응답에 `volume_cm3`, `confidence`, `trash_removed_pct`가 포함되어야 한다.
- [ ] 청소 후 사진에서 쓰레기가 확실히 줄어들었을 경우 `volume_cm3`가 양수로 계산되어야 한다.

### 3. 예외 처리
- [ ] 존재하지 않는 `session_id`로 요청 시 [404 Not Found]를 반환해야 한다.
- [ ] 두 사진의 해상도나 카메라 파라미터가 다를 경우 적절한 오류 메시지를 반환해야 한다.
