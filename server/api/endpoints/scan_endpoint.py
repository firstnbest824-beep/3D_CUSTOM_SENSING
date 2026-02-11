from fastapi import APIRouter, File, UploadFile
from fastapi import Depends
from datetime import datetime

router = APIRouter()

@router.post("/upload")
async def upload_image(
    image: UploadFile = File(...),
    metadata: Metadata = Depends(),
):
    # Process image and metadata
    return {"message": "Image and metadata received successfully"}