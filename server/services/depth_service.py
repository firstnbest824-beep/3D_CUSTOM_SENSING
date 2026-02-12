"""MiDaS 뎁스 추정 서비스 — RTX 5090/5080 GPU 가속"""
import numpy as np
from typing import Optional
import io

# GPU 관련 import는 실제 환경에서 활성화
try:
    import torch
    TORCH_AVAILABLE = True
except ImportError:
    TORCH_AVAILABLE = False

try:
    from PIL import Image
    PIL_AVAILABLE = True
except ImportError:
    PIL_AVAILABLE = False


class DepthService:
    """MiDaS 기반 뎁스 추정 서비스"""

    def __init__(self, model_type: str = "DPT_Large", device_id: int = 0):
        self.model_type = model_type
        self.device_id = device_id
        self.model = None
        self.transform = None
        self._device = None

    def _lazy_load(self):
        """필요시 모델 로딩 (Lazy Init)"""
        if self.model is not None:
            return

        if not TORCH_AVAILABLE:
            print("⚠️  PyTorch 미설치 — Mock 모드로 동작")
            return

        self._device = torch.device(
            f"cuda:{self.device_id}" if torch.cuda.is_available() else "cpu"
        )
        print(f"🔧 MiDaS 모델 로딩 ({self.model_type}) → {self._device}")

        self.model = torch.hub.load("intel-isl/MiDaS", self.model_type)
        self.model.to(self._device)
        self.model.eval()

        midas_transforms = torch.hub.load("intel-isl/MiDaS", "transforms")
        if self.model_type in ("DPT_Large", "DPT_Hybrid"):
            self.transform = midas_transforms.dpt_transform
        else:
            self.transform = midas_transforms.small_transform

        print(f"✅ MiDaS 로딩 완료 ({self._device})")

    async def estimate_depth(self, image_bytes: bytes) -> np.ndarray:
        """
        JPEG 바이트에서 뎁스맵 생성

        Returns:
            np.ndarray: (H, W) float32 뎁스맵
        """
        self._lazy_load()

        if not TORCH_AVAILABLE or self.model is None:
            # Mock: 랜덤 뎁스맵 (테스트용)
            return np.random.rand(384, 384).astype(np.float32)

        # 이미지 로딩
        img = Image.open(io.BytesIO(image_bytes)).convert("RGB")
        img_np = np.array(img)

        # Transform & Inference
        input_batch = self.transform(img_np).to(self._device)

        with torch.no_grad():
            prediction = self.model(input_batch)
            prediction = torch.nn.functional.interpolate(
                prediction.unsqueeze(1),
                size=img_np.shape[:2],
                mode="bicubic",
                align_corners=False,
            ).squeeze()

        depth_map = prediction.cpu().numpy()
        return depth_map.astype(np.float32)

    async def post_process(self, depth_map: np.ndarray) -> np.ndarray:
        """
        뎁스맵 후처리
        1. 가우시안 노이즈 제거
        2. 엣지 강화 (Sobel)
        3. 정규화 (0~1)
        """
        try:
            from scipy.ndimage import gaussian_filter, sobel
            HAS_SCIPY = True
        except ImportError:
            HAS_SCIPY = False

        # 1. 노이즈 제거
        if HAS_SCIPY:
            smoothed = gaussian_filter(depth_map, sigma=1.5)
        else:
            smoothed = depth_map

        # 2. 엣지 강화
        if HAS_SCIPY:
            edges_x = sobel(smoothed, axis=0)
            edges_y = sobel(smoothed, axis=1)
            edge_magnitude = np.sqrt(edges_x**2 + edges_y**2)
            # 엣지 가중치 적용 (엣지 부분에서 뎁스 변화를 살림)
            enhanced = smoothed + 0.3 * edge_magnitude
        else:
            enhanced = smoothed

        # 3. 정규화 (0~1)
        d_min, d_max = enhanced.min(), enhanced.max()
        if d_max - d_min > 1e-6:
            normalized = (enhanced - d_min) / (d_max - d_min)
        else:
            normalized = np.zeros_like(enhanced)

        return normalized.astype(np.float32)
