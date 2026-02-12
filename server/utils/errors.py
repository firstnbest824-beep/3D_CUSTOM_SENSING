"""에러 핸들링 유틸"""
from fastapi import HTTPException


class ScannerError(HTTPException):
    """스캐너 전용 에러"""
    def __init__(self, message: str, status_code: int = 400):
        super().__init__(status_code=status_code, detail=message)


class GPUError(HTTPException):
    """GPU 관련 에러"""
    def __init__(self, message: str = "GPU 리소스 부족"):
        super().__init__(status_code=503, detail=message)


def error_response(message: str, status_code: int = 500) -> dict:
    return {"error": message, "status_code": status_code}
