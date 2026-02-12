from pydantic import BaseModel, Field
from typing import Optional
from datetime import datetime


class CameraParams(BaseModel):
    """카메라 파라미터"""
    focal_length: Optional[float] = None
    sensor_width: Optional[float] = None
    sensor_height: Optional[float] = None
    resolution_x: int = 1920
    resolution_y: int = 1080
    jpeg_quality: int = 85


class ScanMetadata(BaseModel):
    """스캔 메타데이터"""
    timestamp: str = Field(default_factory=lambda: datetime.utcnow().isoformat())
    camera_params: CameraParams = Field(default_factory=CameraParams)
    gps_lat: Optional[float] = None
    gps_lng: Optional[float] = None
    device_model: Optional[str] = None


class EstimateResponse(BaseModel):
    """부피 추정 응답"""
    volume_cm3: float = Field(..., description="추정 부피 (cm³)")
    confidence: float = Field(..., ge=0.0, le=1.0, description="신뢰도 (0~1)")
    depth_map_shape: list[int] = Field(..., description="뎁스맵 크기 [H, W]")
    processing_time_ms: float = Field(..., description="처리 시간 (ms)")
    metadata: dict = Field(default_factory=dict)


class ErrorResponse(BaseModel):
    """에러 응답"""
    error: str
    detail: Optional[str] = None
    status_code: int = 500
