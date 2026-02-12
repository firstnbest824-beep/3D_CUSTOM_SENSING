from fastapi import FastAPI, File, UploadFile
from fastapi.middleware.cors import CORSMiddleware
import cv2
import numpy as np
import time
from your_model import YourModel

app = FastAPI()

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["*"],
    allow_headers=["*"],
)

@app.post("/replicate")
async def replicate(image: bytes = File(...)):
    start_time = time.time()
    
    nparr = np.frombuffer(image, np.uint8)
    img = cv2.imdecode(nparr, cv2.IMREAD_COLOR)
    
    result = YourModel().replicate(img)
    
    processing_time = time.time() - start_time
    
    return {
        "result_data": result,
        "confidence": 0.95,
        "processing_time": processing_time
    }