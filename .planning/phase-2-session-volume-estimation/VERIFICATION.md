# VERIFICATION: Phase 2 - Session-based Before/After Volume Estimation

## 검증 방법

### 1. API 단위 테스트 (Pytest)
```bash
pytest server/tests/test_session_api.py
```
- 세션 생성 성공 여부 확인
- 비교 분석 알고리즘의 수학적 정확도 확인

### 2. 수동 검증 (Mock Data)
- `before.jpg`와 `after.jpg` (쓰레기 일부 제거됨) 샘플을 사용하여 `server/mock/mock_server.py` 또는 실제 서버에서 부피 변화량 확인.

### 3. 로그 분석
- `server/main.py` 로그에서 `Before Map Shape`와 `After Map Shape`가 일치하는지 확인.
- RTX 5090 GPU 메모리 사용량이 세션 생성 시 급증하지 않고 안정적으로 유지되는지 확인.
