# CONTEXT: Phase 2 - Session-based Before/After Volume Estimation

## 개요
기존의 단일 이미지 기반 부피 추정(Heuristic) 방식에서 탈피하여, 청소 전(Before)과 청소 후(After) 이미지를 비교(Comparison)하여 더 정확한 쓰레기 부피 및 청소 이행 여부를 확인하는 기능을 구현한다.

## 시나리오 (Scenario B: Session Storage)
1. **[Before] 촬영**: 사용자가 청소 전 빗물받이를 촬영하여 서버로 전송한다. 서버는 세션을 생성하고 뎁스맵을 생성/저장한다.
2. **[After] 촬영**: 청소 완료 후 사용자가 동일한 세션 ID로 촬영한다.
3. **[Comparison] 분석**: 서버는 'Before' 뎁스맵과 'After' 뎁스맵을 대조하여 실제 제거된 쓰레기 부피를 계산한다.

## 핵심 요구사항
- **Session Persistence**: 서버 메모리 또는 파일 시스템에 세션별 'Before' 뎁스맵 저장.
- **Comparison Engine**: 두 뎁스맵 간의 수학적 차이(Delta)를 기반으로 부피 적분 로직 강화.
- **REST API**:
    - `POST /api/v1/sessions`: 세션 생성 및 Before 이미지 수신.
    - `POST /api/v1/sessions/{session_id}/estimate`: After 이미지 수신 및 부피 추정 결과 반환.

## 기술 스택
- **FastAPI**: 세션 관리 및 이미지 수신.
- **NumPy**: 뎁스맵 행렬 연산 (Comparison).
- **MiDaS (torch)**: RTX 5090 기반 뎁스 추정.
