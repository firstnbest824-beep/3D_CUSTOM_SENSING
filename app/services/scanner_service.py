from models.scanner_data import ScannerData
from utils.image_processor import compress_image

class ScannerService:
    async def process_scan(self, image_data: bytes) -> dict:
        compressed_image = compress_image(image_data)
        return {
            "id": "scan_001",
            "name": "processed_image",
            "data": compressed_image.decode('latin-1')  # Convert bytes to string for JSON serialization
        }