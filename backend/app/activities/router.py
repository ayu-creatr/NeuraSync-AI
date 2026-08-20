"""
NeuraAI Activity Router Module
Exposes CRUD endpoints for activities.
"""
import uuid
from typing import List, Optional
from fastapi import APIRouter, Depends, HTTPException, status
from app.activities.schemas import ActivityCreate, ActivityUpdate, ActivityResponse
from app.activities.models import ActivityDifficulty
from app.auth.dependencies import get_current_token_payload, role_guard
from app.auth.models import UserRole
from app.common.response import APIResponse

activities_router = APIRouter()

# In-memory mock database of activities to ensure complete functionality
MOCK_ACTIVITIES = [
    {
        "id": uuid.UUID("a1111111-1111-1111-1111-111111111111"),
        "name": "Fold Towel",
        "category": "Bimanual Coordination",
        "difficulty": ActivityDifficulty.EASY,
        "description": "Patient folds a small hand towel using both hands on a table.",
        "instructions": "Place towel flat. Fold in half from left to right, then fold from bottom to top.",
        "required_objects": ["Towel", "Table"],
        "image_url": "towel_fold.png",
        "video_url": "https://example.com/videos/fold_towel.mp4",
        "is_active": True
    },
    {
        "id": uuid.UUID("a2222222-2222-2222-2222-222222222222"),
        "name": "Unscrew Bottle Cap",
        "category": "Fine Motor Skills",
        "difficulty": ActivityDifficulty.MEDIUM,
        "description": "Stabilize a bottle with the unaffected hand and unscrew the cap with the affected hand.",
        "instructions": "Hold bottle firmly. Grasp cap, rotate counter-clockwise to open, then clockwise to close.",
        "required_objects": ["Water Bottle"],
        "image_url": "bottle_cap.png",
        "video_url": "https://example.com/videos/bottle_cap.mp4",
        "is_active": True
    },
    {
        "id": uuid.UUID("a3333333-3333-3333-3333-333333333333"),
        "name": "Pour Water from Cup",
        "category": "Gross Motor Skills",
        "difficulty": ActivityDifficulty.HARD,
        "description": "Pour 100ml of water from one cup to another using the affected hand.",
        "instructions": "Grasp the handle of the water-filled cup. Lift and pour carefully into the empty cup without spilling.",
        "required_objects": ["Two Cups", "Water"],
        "image_url": "pour_water.png",
        "video_url": "https://example.com/videos/pour_water.mp4",
        "is_active": True
    }
]


@activities_router.get("", response_model=APIResponse[List[ActivityResponse]])
async def list_activities(
    search: Optional[str] = None,
    category: Optional[str] = None,
    difficulty: Optional[ActivityDifficulty] = None,
    payload: dict = Depends(get_current_token_payload)
):
    """Lists rehabilitation activities with optional filters."""
    filtered = [a for a in MOCK_ACTIVITIES if a["is_active"]]
    
    if category:
        filtered = [a for a in filtered if a["category"].lower() == category.lower()]
    if difficulty:
        filtered = [a for a in filtered if a["difficulty"] == difficulty]
    if search:
        search_lower = search.lower()
        filtered = [
            a for a in filtered
            if search_lower in a["name"].lower() or search_lower in a["description"].lower()
        ]
        
    return APIResponse.success_response(
        message="Activities retrieved successfully.",
        data=filtered
    )


@activities_router.get("/{activity_id}", response_model=APIResponse[ActivityResponse])
async def get_activity(
    activity_id: uuid.UUID,
    payload: dict = Depends(get_current_token_payload)
):
    """Retrieves details of a specific activity."""
    for activity in MOCK_ACTIVITIES:
        if activity["id"] == activity_id and activity["is_active"]:
            return APIResponse.success_response(
                message="Activity retrieved successfully.",
                data=activity
            )
    raise HTTPException(status_code=404, detail="Activity not found.")


@activities_router.post("", response_model=APIResponse[ActivityResponse], status_code=status.HTTP_201_CREATED)
async def create_activity(
    req: ActivityCreate,
    payload: dict = Depends(role_guard([UserRole.THERAPIST]))
):
    """Creates a new activity. Only therapists can create activities."""
    new_activity = {
        "id": uuid.uuid4(),
        **req.model_dump()
    }
    MOCK_ACTIVITIES.append(new_activity)
    return APIResponse.success_response(
        message="Activity created successfully.",
        data=new_activity
    )


@activities_router.put("/{activity_id}", response_model=APIResponse[ActivityResponse])
async def update_activity(
    activity_id: uuid.UUID,
    req: ActivityUpdate,
    payload: dict = Depends(role_guard([UserRole.THERAPIST]))
):
    """Updates an existing activity. Only therapists can update activities."""
    for activity in MOCK_ACTIVITIES:
        if activity["id"] == activity_id:
            update_data = req.model_dump(exclude_unset=True)
            activity.update(update_data)
            return APIResponse.success_response(
                message="Activity updated successfully.",
                data=activity
            )
    raise HTTPException(status_code=404, detail="Activity not found.")


@activities_router.delete("/{activity_id}", response_model=APIResponse[dict])
async def delete_activity(
    activity_id: uuid.UUID,
    payload: dict = Depends(role_guard([UserRole.THERAPIST]))
):
    """Deletes/deactivates an activity. Only therapists can delete activities."""
    for activity in MOCK_ACTIVITIES:
        if activity["id"] == activity_id:
            activity["is_active"] = False
            return APIResponse.success_response(
                message="Activity deleted successfully.",
                data={}
            )
    raise HTTPException(status_code=404, detail="Activity not found.")
