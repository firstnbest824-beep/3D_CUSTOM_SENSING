"""Session-based image comparison routes (Scenario B)"""
import os
import uuid
import numpy as np
from fastapi import APIRouter, UploadFile, File, HTTPException
from typing import Dict

from server.models.schemas import ScanMetadata, EstimateResponse
from server.services.depth_service import DepthService
from server.services.volume_service import VolumeService

router = APIRouter()
depth_service = DepthService()
volume_service = VolumeService()

# In-memory session storage (실제 운영 시 Redis/DB 권장)
session_storage: Dict[str, np.ndarray] = {}

@router.post("/sessions", response_model=Dict[str, str])
async def create_session(file: UploadFile = File(...)):
    """청소 전(Before) 사진을 수신하여 세션 생성"""
    session_id = str(uuid.uuid4())
    
    try:
        content = await file.read()
        # 1. 뎁스 추출
        depth_map = depth_service.estimate_depth(content)
        # 2. 세션 저장
        session_storage[session_id] = depth_map
        
        return {"session_id": session_id, "status": "before_registered"}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@router.post("/sessions/{session_id}/estimate", response_model=EstimateResponse)
async def estimate_differential_volume(session_id: str, file: UploadFile = File(...)):
    """청소 후(After) 사진을 수신하여 기존 세션과 대조 분석"""
    if session_id not in session_storage:
        raise HTTPException(status_code=404, detail="Session not found")
        
    try:
        content = await file.read()
        # 1. After 뎁칙 추출
        after_depth = depth_service.estimate_depth(content)
        
        # 2. Before 뎁스 호출
        before_depth = session_storage[session_id]
        
        # 3. 차이 기반 부피 계산
        res = volume_service.calculate_volume_difference(before_depth, after_depth)
        
        # 4. 세션 삭제 (일회용 권장)
        del session_storage[session_id]
        
        return EstimateResponse(
            volume_cm3=res["volume_cm3"],
            confidence=res["confidence"],
            blockage_pct=res["trash_coverage_pct"],
            metadata={"source": "differential_analysis"}
        )
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))
