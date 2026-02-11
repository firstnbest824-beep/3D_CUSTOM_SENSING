from fastapi import FastAPI
from fastapi.background import BackgroundTask
from fastapi import Form
import time
from typing import Optional
from .config import Settings

app = FastAPI()

settings = Settings()

@app.post("/health")
async def health_check():
    return {"status": "ok"}

@app.post("/latency")
async def add_latency(delay: int = Form(...), background_task: BackgroundTask = BackgroundTask()):
    background_task.add_task(lambda: time.sleep(delay))
    return {"message": "Latency added successfully"}

@app.post("/upload")
async def upload_file(
    file: bytes = Form(...), 
    delay: Optional[int] = None,
    background_task: BackgroundTask = BackgroundTask()
):
    if delay is not None:
        background_task.add_task(lambda: time.sleep(delay))
    # Simulate upload processing time
    time.sleep(1)
    return {"message": "File uploaded successfully"}