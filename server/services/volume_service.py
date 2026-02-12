"""뎁스맵 → 부피 변환 서비스"""
import numpy as np
from typing import Optional
from server.models.schemas import CameraParams


class VolumeService:
    """뎁스맵 기반 부피 추정"""

    def calculate_volume(
        self,
        depth_map: np.ndarray,
        camera_params: Optional[CameraParams] = None,
        reference_depth: Optional[float] = None,
    ) -> dict:
        """
        뎁스맵에서 쓰레기 부피 추정

        알고리즘:
        1. 기준 뎁스(빈 빗물받이)와 현재 뎁스 차이 계산
        2. 양수 영역 = 쓰레기가 쌓인 부분
        3. 카메라 캘리브레이션으로 실제 치수 변환
        4. 적분(∫∫ Δdepth * pixel_area)으로 부피 계산
        """
        h, w = depth_map.shape

        # 카메라 파라미터 기본값
        if camera_params is None:
            camera_params = CameraParams()

        # 기준 뎁스 (빈 빗물받이의 바닥 뎁스)
        if reference_depth is None:
            # 자동 추정: 상위 10%의 뎁스를 바닥으로 간주
            reference_depth = np.percentile(depth_map, 90)

        # 뎁스 차이 (쓰레기가 쌓인 부분)
        delta = reference_depth - depth_map
        delta = np.clip(delta, 0, None)  # 음수 제거 (바닥 아래는 무시)

        # 픽셀당 실제 면적 계산 (핀홀 카메라 모델)
        focal_length = camera_params.focal_length or 28.0  # mm
        sensor_w = camera_params.sensor_width or 6.17  # mm (일반 스마트폰)
        res_x = camera_params.resolution_x

        pixel_size_mm = sensor_w / res_x  # mm/pixel
        # 대략적 거리 (50cm 기준)
        working_distance_mm = 500.0
        scale = working_distance_mm / focal_length  # 실제 크기 / 센서 크기
        real_pixel_size_cm = (pixel_size_mm * scale) / 10.0  # cm/pixel

        pixel_area_cm2 = real_pixel_size_cm ** 2

        # 뎁스 차이를 실제 cm로 변환
        max_depth_range_cm = 30.0  # 빗물받이 최대 깊이 약 30cm
        depth_cm = delta * max_depth_range_cm

        # 부피 적분
        volume_cm3 = float(np.sum(depth_cm * pixel_area_cm2))

        # 신뢰도 계산 (쓰레기 영역 비율 기반)
        trash_pixels = np.sum(delta > 0.05)
        total_pixels = h * w
        coverage = trash_pixels / total_pixels

        # 너무 적거나(< 1%) 너무 많은(> 80%) 영역은 신뢰도 낮음
        if coverage < 0.01:
            confidence = 0.2
        elif coverage > 0.8:
            confidence = 0.3
        else:
            confidence = min(0.95, 0.5 + coverage)

    def calculate_volume_difference(
        self,
        before_depth: np.ndarray,
        after_depth: np.ndarray,
        camera_params: Optional[CameraParams] = None,
    ) -> dict:
        """
        청소 전/후 뎁스맵 대조를 통한 제거된 부피 계산 (Scenario B)
        """
        # 1. 뎁스맵 정렬 및 리사이징 (필요 시)
        if before_depth.shape != after_depth.shape:
            # 해상도가 다르면 무시하거나 보간 처리 (여기선 단순 예외)
            return {"error": "Depth map resolution mismatch", "confidence": 0.0}

        # 2. Before - After = 제거된 쓰레기의 뎁스 (Delta)
        # Note: 뎁스맵 값은 거리이므로, Before(멀음) - After(가까움)이 아니라 
        # Before(가까움/쓰레기있음) vs After(멀리있음/바닥보임) 순서에 주의
        # MiDaS 출력값(inverse depth) 기준: 클수록 가깝고 작을수록 멀다.
        # Trash Delta = (Before Close Value) - (After Far Value)
        delta = before_depth - after_depth
        delta = np.clip(delta, 0, None)  # 음수(오히려 더 쌓임)는 무시

        # 3. 기존 부피 계산 로직 재활용
        res = self.calculate_volume(delta, camera_params, reference_depth=0.0)
        
        # 4. 결과 보정 (비교 방식이므로 신뢰도 가중치 부여)
        res["volume_type"] = "differential"
        res["confidence"] = min(1.0, res["confidence"] * 1.2)
        
        return res
