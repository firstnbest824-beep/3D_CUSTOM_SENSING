from fastapi import APIRouter, Depends, HTTPException
from typing import List
import numpy as np

router = APIRouter()

@router.post("/session/comparison")
async def compare_session(
    session_id: str,
    comparison_data: List[float],
):
    try:
        # 세션 데이터 로드 및 비교
        result = process_comparison_data(session_id, comparison_data)
        return {"result": result}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))