from fastapi import APIRouter, File, Form, UploadFile, HTTPException
from typing import Optional
import json
from datetime import datetime

router = APIRouter()


@router.post("/upload")
async def upload_image(
    image: UploadFile = File(...),
    metadata: str = Form("{}"),
):
    """
    이미지 업로드 (실시간 스트리밍 수신용)
    - 클라이언트에서 Dio 스트리밍으로 전송한 프레임 수신
    - 메타데이터 (timestamp, camera params, GPS) 함께 처리
    """
    try:
        image_bytes = await image.read()
        if len(image_bytes) == 0:
            raise HTTPException(status_code=400, detail="빈 이미지 파일")

        meta = json.loads(metadata)

        return {
            "status": "ok",
            "filename": image.filename,
            "size_bytes": len(image_bytes),
            "timestamp": meta.get("timestamp", datetime.utcnow().isoformat()),
            "has_gps": "gps" in meta,
        }

    except json.JSONDecodeError:
        raise HTTPException(status_code=400, detail="잘못된 메타데이터 JSON")
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))
