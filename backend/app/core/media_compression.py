"""
NeuraAI Media Compression Utility
Phase 19: Image optimization and compression to reduce storage & transmission latency.
"""
import io
from typing import Tuple, Optional

try:
    from PIL import Image
    HAS_PIL = True
except ImportError:
    HAS_PIL = False


class ImageCompressor:
    @staticmethod
    def compress_image_bytes(
        image_bytes: bytes,
        max_dimension: int = 1280,
        quality: int = 80
    ) -> Tuple[bytes, int, int]:
        """
        Compresses image bytes, scales down dimensions if larger than max_dimension,
        and saves in optimized JPEG/PNG format.
        Returns: (compressed_bytes, new_width, new_height)
        """
        if not HAS_PIL:
            # Fallback if Pillow is not installed
            return image_bytes, 0, 0

        try:
            image = Image.open(io.BytesIO(image_bytes))
            
            # Convert RGBA to RGB for JPEG optimization if needed
            if image.mode in ("RGBA", "P"):
                image = image.convert("RGB")

            width, height = image.size
            if max(width, height) > max_dimension:
                if width > height:
                    new_width = max_dimension
                    new_height = int(height * (max_dimension / width))
                else:
                    new_height = max_dimension
                    new_width = int(width * (max_dimension / height))
                image = image.resize((new_width, new_height), Image.Resampling.LANCZOS)
            else:
                new_width, new_height = width, height

            out_buffer = io.BytesIO()
            image.save(out_buffer, format="JPEG", quality=quality, optimize=True)
            compressed_data = out_buffer.getvalue()
            return compressed_data, new_width, new_height
        except Exception:
            return image_bytes, 0, 0