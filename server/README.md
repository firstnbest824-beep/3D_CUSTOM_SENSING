# Rain Gutter Trash Volume Estimation — Server
# FastAPI + RTX 5090/5080 GPU Inference

"""
server/
├── main.py              # FastAPI 엔트리포인트
├── config.py            # 서버 설정
├── routes/
│   ├── __init__.py
│   ├── health.py        # 헬스 체크
│   ├── scan.py          # /estimate 엔드포인트
│   └── upload.py        # 이미지 업로드
├── services/
│   ├── __init__.py
│   ├── depth_service.py # MiDaS 뎁스 추정
│   └── volume_service.py# 뎁스→부피 변환
├── models/
│   ├── __init__.py
│   └── schemas.py       # Pydantic 모델
├── middleware/
│   ├── __init__.py
│   ├── cors.py          # CORS
│   ├── rate_limit.py    # Rate Limiting
│   └── auth.py          # JWT 인증
├── utils/
│   ├── __init__.py
│   └── errors.py        # 에러 핸들링
├── mock/
│   └── mock_server.py   # 테스트용 Mock 서버
└── requirements.txt
"""
