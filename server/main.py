from fastapi import FastAPI
from server.api.depth_map_api import router

app = FastAPI()
app.include_router(router)