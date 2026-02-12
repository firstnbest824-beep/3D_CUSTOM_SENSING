from pydantic_settings import BaseSettings
from typing import Optional


class Settings(BaseSettings):
    """서버 전체 설정"""
    # ─── Server ───
    HOST: str = "0.0.0.0"
    PORT: int = 8080
    DEBUG: bool = True
    WORKERS: int = 1

    # ─── Auth ───
    SECRET_KEY: str = "nova-robotics-gutter-scanner-secret-2026"
    ALGORITHM: str = "HS256"
    ACCESS_TOKEN_EXPIRE_MINUTES: int = 30

    # ─── GPU ───
    PRIMARY_GPU: int = 0       # RTX 5090
    SECONDARY_GPU: int = 1     # RTX 5080
    MIDAS_MODEL: str = "DPT_Large"

    # ─── Rate Limiting ───
    RATE_LIMIT_PER_MINUTE: int = 60

    # ─── CORS ───
    ALLOWED_ORIGINS: list[str] = ["*"]

    # ─── Database ───
    DATABASE_URL: str = "postgresql://user:password@localhost:5432/database_name"

    class Config:
        env_file = ".env"


settings = Settings()
