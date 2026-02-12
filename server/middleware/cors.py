from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from server.config import settings


def add_cors(app: FastAPI):
    """CORS 미들웨어 추가"""
    app.add_middleware(
        CORSMiddleware,
        allow_origins=settings.ALLOWED_ORIGINS,
        allow_credentials=True,
        allow_methods=["*"],
        allow_headers=["*"],
    )
