"""Rain Gutter Trash Volume Estimation Server"""
import uvicorn
from fastapi import FastAPI
from contextlib import asynccontextmanager

from server.config import settings
from server.middleware.cors import add_cors
from server.middleware.rate_limit import RateLimitMiddleware
from server.routes import health, scan, upload, sessions, logs
from server.database import engine, Base


@asynccontextmanager
async def lifespan(app: FastAPI):
    """서버 시작/종료 시 리소스 관리"""
    print(f"🚀 서버 시작 — GPU {settings.PRIMARY_GPU} (RTX 5090)")
    
    # DB 테이블 생성
    print("🗄️  데이터베이스 테이블 확인/생성...")
    Base.metadata.create_all(bind=engine)
    
    yield

    print("🛑 서버 종료 — GPU 리소스 해제")


app = FastAPI(
    title="Rain Gutter Scanner API",
    description="빗물받이 쓰레기 부피 추정 API — RTX 5090/5080 기반",
    version="1.0.0",
    lifespan=lifespan,
)

# ─── Middleware ───
add_cors(app)
app.add_middleware(RateLimitMiddleware, max_requests=settings.RATE_LIMIT_PER_MINUTE)

# ─── Routes ───
app.include_router(health.router, tags=["Health"])
app.include_router(scan.router, prefix="/api/v1", tags=["Scan"])
app.include_router(upload.router, prefix="/api/v1", tags=["Upload"])
app.include_router(sessions.router, prefix="/api/v1", tags=["Session"])
app.include_router(logs.router, prefix="/api/v1", tags=["Logs"])


if __name__ == "__main__":
    uvicorn.run(
        "server.main:app",
        host=settings.HOST,
        port=settings.PORT,
        reload=settings.DEBUG,
        workers=settings.WORKERS,
    )