"""
NeuraAI Vision Router
Exposes the /analyze-frame endpoint for real-time Computer Vision processing.
"""
import asyncio
from fastapi import APIRouter, UploadFile, File, HTTPException
from app.common.response import APIResponse
from app.vision.schemas import VisionResult
from app.vision import service as vision_service

vision_router = APIRouter()


@vision_router.post("/analyze-frame", response_model=APIResponse[VisionResult])
async def analyze_frame(file: UploadFile = File(...)):
    """
    Accepts a JPEG/PNG image frame, runs MediaPipe + YOLO analysis,
    and returns detected hand landmarks, pose landmarks, and objects.
    
    No evaluation logic — raw detections only (Phase 9).
    """
    try:
        image_bytes = await file.read()
        if not image_bytes:
            raise HTTPException(status_code=400, detail="Empty image file.")

        # Run in thread pool to avoid blocking the event loop
        loop = asyncio.get_event_loop()
        result_dict = await loop.run_in_executor(
            None,
            vision_service.analyze_frame,
            image_bytes
        )

        vision_result = VisionResult(**result_dict)

        return APIResponse.success_response(
            data=vision_result,
            message=f"Frame analyzed in {vision_result.processing_time_ms}ms."
        )

    except HTTPException:
        raise
    except Exception as e:
        return APIResponse.error_response(
            message=f"Vision analysis failed: {str(e)}"
        )
