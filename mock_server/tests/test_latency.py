import pytest
import httpx

@pytest.mark.asyncio
async def test_latency_endpoint():
    async with httpx.AsyncClient() as client:
        response = await client.post("http://localhost:8000/latency", data={"delay": 1})
        assert response.status_code == 200
        assert response.json() == {"message": "Latency added successfully"}

@pytest.mark.asyncio
async def test_upload_endpoint():
    async with httpx.AsyncClient() as client:
        response = await client.post("http://localhost:8000/upload", data={"file": b"test_file", "delay": 0.5})
        assert response.status_code == 200
        assert response.json() == {"message": "File uploaded successfully"}