from fastapi import FastAPI, Request
from fastapi.middleware.cors import CORSMiddleware
from fastapi_rate_limit import FastAPIRateLimit
from fastapi import HTTPException
import logging
from your_app.error_handling import CustomError, create_error_response

app = FastAPI()

# CORS Configuration
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Rate Limiting Configuration
@app.on_event("startup")
async def startup():
    await FastAPIRateLimit.init()

@app.exception_handler(CustomError)
async def custom_error_handler(request: Request, exc: CustomError):
    return JSONResponse(
        status_code=exc.status_code,
        content={"error": exc.detail},
    )

@app.exception_handler(Exception)
async def handle_generic_error(request: Request, exc: Exception):
    logging.error(f"Unexpected error: {str(exc)}")
    return JSONResponse(
        status_code=500,
        content={"error": "An unexpected error occurred"},
    )