from fastapi import FastAPI, Request
from fastapi.middleware.cors import CORSMiddleware
import time
from typing import Optional

app = FastAPI()

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

@app.post("/analyze")
async def analyze(request: Request):
    start_time = time.time()
    data = await request.body()
    # Process the data here
    # Simulate processing time
    processing_time = time.time() - start_time
    if processing_time < 0.5:
        # Add delay if necessary
        time.sleep(max(0.5 - processing_time, 0))
    return {"result": "success"}