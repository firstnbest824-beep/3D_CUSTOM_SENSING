from fastapi import APIRouter, File, Form, UploadFile, HTTPException
from typing import Optional
import json
import time

from server.models.schemas import EstimateResponse, ScanMetadata
from server.services.depth_service import DepthService
from server.services.volume_service import VolumeService

router = APIRouter()
depth_service = DepthService()
volume_service = VolumeService()


@router.post("/estimate", response_model=EstimateResponse)
async def estimate_volume(
    image: UploadFile = File(..., description="빗물받이 JPEG 이미지"),
    metadata: str = Form("{}"),
):
    """
    빗물받이 쓰레기 부피 추정 엔드포인트

    1. JPEG 이미지 수신
    2. MiDaS로 뎁스맵 생성 (RTX 5090)
    3. 뎁스맵 후처리 (노이즈 제거 + 엣지 강화)
    4. 뎁스→부피 변환
    5. 결과 반환
    """
    start_time = time.time()

    try:
        # 메타데이터 파싱
        meta = ScanMetadata(**json.loads(metadata))

        # 이미지 읽기
        image_bytes = await image.read()
        if len(image_bytes) == 0:
            raise HTTPException(status_code=400, detail="빈 이미지 파일")

        # Step 1: 뎁스맵 생성 (MiDaS)
        depth_map = await depth_service.estimate_depth(image_bytes)

        # Step 2: 뎁스맵 후처리
        processed_depth = await depth_service.post_process(depth_map)

        # Step 3: 부피 계산
        volume_result = volume_service.calculate_volume(
            depth_map=processed_depth,
            camera_params=meta.camera_params,
        )

        elapsed_ms = (time.time() - start_time) * 1000

        return EstimateResponse(
            volume_cm3=volume_result["volume_cm3"],
            confidence=volume_result["confidence"],
            depth_map_shape=list(processed_depth.shape),
            processing_time_ms=round(elapsed_ms, 1),
            metadata=meta.model_dump(),
        )

    except json.JSONDecodeError:
        raise HTTPException(status_code=400, detail="잘못된 메타데이터 JSON")
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"추정 실패: {str(e)}")
