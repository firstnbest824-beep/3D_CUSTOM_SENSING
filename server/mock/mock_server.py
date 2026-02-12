"""Mock 서버 — 레이턴시 및 처리량 테스트용"""
import time
import asyncio
from fastapi import FastAPI, File, UploadFile, Form
from typing import Optional

app = FastAPI(title="Mock Gutter Scanner Server")


@app.get("/health")
async def health():
    return {"status": "ok", "mode": "mock"}


@app.post("/api/v1/estimate")
async def mock_estimate(
    image: UploadFile = File(...),
    metadata: str = Form("{}"),
    delay_ms: Optional[int] = None,
):
    """
    Mock 추정 — 설정 가능한 지연 + 고정 응답
    delay_ms 파라미터로 네트워크 레이턴시 시뮬레이션
    """
    if delay_ms:
        await asyncio.sleep(delay_ms / 1000.0)

    image_bytes = await image.read()

    return {
        "volume_cm3": 42.5,
        "confidence": 0.85,
        "depth_map_shape": [384, 384],
        "processing_time_ms": delay_ms or 50,
        "metadata": {},
        "mock": True,
        "received_bytes": len(image_bytes),
    }


@app.post("/api/v1/upload")
async def mock_upload(
    image: UploadFile = File(...),
    metadata: str = Form("{}"),
    delay_ms: Optional[int] = None,
):
    if delay_ms:
        await asyncio.sleep(delay_ms / 1000.0)

    data = await image.read()
    return {
        "status": "ok",
        "size_bytes": len(data),
        "mock": True,
    }


if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8081)
