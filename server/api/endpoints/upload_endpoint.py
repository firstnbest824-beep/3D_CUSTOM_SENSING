from fastapi import APIRouter, File, UploadFile
from fastapi import HTTPException
from typing import Optional
import json
from datetime import datetime

router = APIRouter()

@router.post("/upload")
async def upload_image(
    image: UploadFile = File(...),
    metadata: str = Form(...)
):
    try:
        # Process image
        image_file = await image.file()
        
        # Process metadata
        metadata_dict = json.loads(metadata)
        
        # Save metadata
        timestamp = datetime.fromisoformat(metadata_dict['timestamp'])
        camera_params = metadata_dict.get('cameraParams', {})
        gps = metadata_dict.get('gps', None)
        
        # Save to database or process as needed
        return {"message": "Image and metadata uploaded successfully"}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))