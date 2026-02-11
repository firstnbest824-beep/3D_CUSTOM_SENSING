from fastapi import APIRouter, UploadFile, File
from app.services.scanner_service import ScannerService
import dio

router = APIRouter()
scanner_service = ScannerService()

@router.post("/scan")
async def scan(file: UploadFile = File(...)):
    image_data = await file.read()
    result = await scanner_service.process_scan(image_data)
    
    # Using Dio for streaming response
    return dio.create_response(
        data=result,
        status_code=200,
        headers={"Content-Type": "application/json"}
    )