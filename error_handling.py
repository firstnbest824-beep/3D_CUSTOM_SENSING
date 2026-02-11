from fastapi import HTTPException
from typing import Dict

class CustomError(HTTPException):
    def __init__(self, message: str, status_code: int = 400):
        super().__init__(status_code=status_code, detail=message)

def create_error_response(message: str, status_code: int) -> Dict:
    return {"error": message, "status_code": status_code}