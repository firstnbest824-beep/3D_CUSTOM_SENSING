from PIL import Image
import io

def compress_image(image_data: bytes, quality: int = 85) -> bytes:
    image = Image.open(io.BytesIO(image_data))
    resized_image = image.resize((800, 600))  # Resize to standard dimensions
    buffer = io.BytesIO()
    resized_image.save(buffer, format="JPEG", quality=quality)
    return buffer.getvalue()