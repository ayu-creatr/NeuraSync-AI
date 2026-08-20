"""
NeuraAI Camera Router Module
Exposes endpoints to upload captured frames and session videos.
"""
import os
from fastapi import APIRouter, UploadFile, File, Form
from app.common.response import APIResponse

camera_router = APIRouter()

# Define local directories to store uploaded files
UPLOAD_DIR = os.path.join(os.path.dirname(os.path.dirname(os.path.dirname(__file__))), "uploads")
FRAMES_DIR = os.path.join(UPLOAD_DIR, "frames")
VIDEOS_DIR = os.path.join(UPLOAD_DIR, "videos")

os.makedirs(FRAMES_DIR, exist_ok=True)
os.makedirs(VIDEOS_DIR, exist_ok=True)


@camera_router.post("/upload-frame", response_model=APIResponse[dict])
async def upload_frame(
    file: UploadFile = File(...),
    session_id: str = Form("default_session"),
    patient_id: str = Form("default_patient")
):
    """
    Saves a captured session frame to disk.
    """
    try:
        # Generate filename
        filename = f"{patient_id}_{session_id}_{int(os.times()[4] * 1000)}_{file.filename}"
        filepath = os.path.join(FRAMES_DIR, filename)
        
        # Read and write content
        content = await file.read()
        with open(filepath, "wb") as f:
            f.write(content)
            
        return APIResponse.success_response(
            data={"filename": filename, "filepath": filepath, "size": len(content)},
            message="Frame uploaded successfully."
        )
    except Exception as e:
        return APIResponse.error_response(
            message=f"Failed to upload frame: {str(e)}"
        )


@camera_router.post("/upload-video", response_model=APIResponse[dict])
async def upload_video(
    file: UploadFile = File(...),
    session_id: str = Form("default_session"),
    patient_id: str = Form("default_patient")
):
    """
    Saves an activity session video recording to disk.
    """
    try:
        # Generate filename
        filename = f"{patient_id}_{session_id}_{file.filename}"
        filepath = os.path.join(VIDEOS_DIR, filename)
        
        # Read and write content
        content = await file.read()
        with open(filepath, "wb") as f:
            f.write(content)
            
        return APIResponse.success_response(
            data={"filename": filename, "filepath": filepath, "size": len(content)},
            message="Video uploaded successfully."
        )
    except Exception as e:
        return APIResponse.error_response(
            message=f"Failed to upload video: {str(e)}"
        )

