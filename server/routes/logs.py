from fastapi import APIRouter, Depends, HTTPException, status
from fastapi.responses import JSONResponse
from sqlalchemy.orm import Session
from datetime import datetime
from typing import List

from server.database import get_db
from server.models.db import SessionLog

router = APIRouter()

@router.post("/log-session")
async def log_session(
    timestamp: str,
    volume: float,
    blockage_percentage: float,
    db: Session = Depends(get_db)
):
    """세션 로그 기록"""
    try:
        parsed_timestamp = datetime.fromisoformat(timestamp)
        
        session_log = SessionLog(
            id=str(parsed_timestamp.timestamp()),
            timestamp=parsed_timestamp,
            volume=volume,
            blockage_percentage=blockage_percentage
        )
        db.add(session_log)
        db.commit()
        
        return {"message": "Session logged successfully"}
    except Exception as e:
        db.rollback()
        raise HTTPException(status_code=500, detail=str(e))

@router.get("/historical-data")
async def get_historical_data(
    start_date: str,
    end_date: str,
    db: Session = Depends(get_db)
):
    """지정된 기간의 세션 로그 조회"""
    try:
        start = datetime.fromisoformat(start_date)
        end = datetime.fromisoformat(end_date)
        
        logs = db.query(SessionLog).filter(
            SessionLog.timestamp >= start,
            SessionLog.timestamp <= end
        ).all()
        
        return [
            {
                "timestamp": log.timestamp.isoformat(),
                "volume": log.volume,
                "blockage_percentage": log.blockage_percentage
            } for log in logs
        ]
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))
