from fastapi import APIRouter, Depends, HTTPException
from fastapi_rate_limit import FastAPIRateLimit
from your_app.error_handling import CustomError, create_error_response
from your_app.models import YourModel

router = APIRouter()

@router.post("/your-route/")
@FastAPIRateLimit(limit=100, time_window=60)
async def your_endpoint(request_data: YourModel):
    try:
        # Process request_data
        if invalid_data:
            raise CustomError("Invalid data provided", 400)
        return {"message": "Data processed successfully"}
    except CustomError as e:
        return create_error_response(e.detail, e.status_code)