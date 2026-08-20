"""
NeuraAI AI-HABIT Sensor Fusion Engine
Phase 11: Fuses Computer Vision (Phase 9) and IMU Motion Analysis (Phase 10)
to evaluate stroke rehabilitation therapy sessions in real time.
"""
import math
from typing import List, Optional, Tuple
from app.vision.schemas import VisionResult, HandLandmarks, Landmark, PoseLandmark, DetectedObject
from app.imu.schemas import MotionAnalysisResult
from app.ai_habit.schemas import AIHABITEvaluationRequest, AIHABITEvaluationResult


def calculate_hand_object_distance(
    hands: List[HandLandmarks],
    objects: List[DetectedObject],
    target_object: Optional[str] = None
) -> Tuple[bool, Optional[float]]:
    """
    Calculates normalized Euclidean distance between hand landmarks and target object bounding boxes.
    Returns (object_interaction_detected, min_distance).
    """
    if not hands or not objects:
        return False, None

    min_dist = float('inf')
    target_label = target_object.lower() if target_object else None

    for obj in objects:
        # Match target object label if specified, otherwise check any detected object
        if target_label and target_label not in obj.label.lower():
            continue

        if len(obj.bbox) < 4:
            continue

        # Object center in normalized 0..1 coordinates
        obj_cx = (obj.bbox[0] + obj.bbox[2]) / 2.0
        obj_cy = (obj.bbox[1] + obj.bbox[3]) / 2.0

        for hand in hands:
            for lm in hand.landmarks:
                # Euclidean distance between landmark and object center
                dist = math.sqrt((lm.x - obj_cx)**2 + (lm.y - obj_cy)**2)
                if dist < min_dist:
                    min_dist = dist

    if min_dist == float('inf'):
        return False, None

    min_dist_rounded = round(min_dist, 3)
    # Distance < 0.18 normalized screen units indicates hand-object grasp / proximity interaction
    interaction_detected = min_dist_rounded <= 0.18
    return interaction_detected, min_dist_rounded


def detect_posture_compensation(pose_landmarks: List[PoseLandmark]) -> bool:
    """
    Detects posture compensation (e.g. shoulder hiking or excessive trunk leaning)
    by analyzing shoulder landmark height disparity.
    """
    if not pose_landmarks:
        return False

    left_shoulder = None
    right_shoulder = None

    for lm in pose_landmarks:
        if lm.name == "left_shoulder":
            left_shoulder = lm
        elif lm.name == "right_shoulder":
            right_shoulder = lm

    if left_shoulder and right_shoulder:
        # Height (y-coordinate) disparity > 0.08 normalized units indicates shoulder hiking
        disparity = abs(left_shoulder.y - right_shoulder.y)
        if disparity > 0.08:
            return True

    return False


def calculate_bimanual_participation(
    imu_analysis: MotionAnalysisResult,
    hands: List[HandLandmarks],
    affected_arm: str = "right"
) -> float:
    """
    Calculates affected arm participation percentage (0.0% to 100.0%).
    Combines IMU symmetry with vision hand detection presence.
    """
    base_participation = 50.0

    # 1. IMU Symmetry contribution
    if imu_analysis.symmetry_index is not None:
        base_participation = float(imu_analysis.symmetry_index * 100.0)

    # 2. Vision Hand presence bonus
    affected_label = affected_arm.capitalize()  # "Left" or "Right"
    affected_hand_visible = any(h.handedness.capitalize() == affected_label for h in hands)

    if affected_hand_visible:
        base_participation = min(100.0, base_participation + 15.0)

    return round(max(0.0, min(100.0, base_participation)), 1)


def evaluate_ai_habit_session(req: AIHABITEvaluationRequest) -> AIHABITEvaluationResult:
    """
    Main AI-HABIT Sensor Fusion evaluator.
    Fuses Vision (Phase 9) + IMU (Phase 10) inputs into composite metrics and feedback.
    """
    vision = req.vision_data
    imu = req.imu_analysis

    # 1. Hand-Object Proximity Interaction
    interaction_detected, min_dist = calculate_hand_object_distance(
        hands=vision.hands,
        objects=vision.detected_objects,
        target_object=req.target_object
    )

    # 2. Posture Compensation Detection
    compensation_detected = detect_posture_compensation(vision.pose_landmarks)

    # 3. Affected Arm Participation %
    participation_pct = calculate_bimanual_participation(
        imu_analysis=imu,
        hands=vision.hands,
        affected_arm=req.affected_arm
    )

    # 4. Symmetry score
    symmetry_score = imu.symmetry_index if imu.symmetry_index is not None else 0.85

    # 5. Composite Mission Score (0 - 100)
    # Weights: Movement Quality (30%), Repetition Progress (25%), Participation (25%), Object Interaction (20%)
    rep_target = 5  # Target repetitions per session
    rep_score = min(100.0, (imu.repetition_count / float(rep_target)) * 100.0)
    interaction_score = 100.0 if interaction_detected else 50.0
    compensation_penalty = 10.0 if compensation_detected else 0.0

    composite_score = (
        0.30 * imu.movement_quality_score +
        0.25 * rep_score +
        0.25 * participation_pct +
        0.20 * interaction_score
    ) - compensation_penalty

    overall_score = round(max(0.0, min(100.0, composite_score)), 1)

    # 6. Completion Status
    if overall_score >= 70.0 and imu.repetition_count >= 3:
        status = "COMPLETED"
    elif overall_score >= 40.0 or imu.repetition_count >= 1:
        status = "PARTIAL"
    else:
        status = "INCOMPLETE"

    # 7. Clinical Feedback Generation
    feedback: List[str] = []
    if interaction_detected:
        feedback.append("Excellent hand-to-object grasp and reach interaction detected!")
    elif req.target_object:
        feedback.append(f"Try to reach closer towards the {req.target_object} with your affected hand.")

    if compensation_detected:
        feedback.append("Shoulder elevation detected. Relax your shoulders and keep your spine aligned.")
    else:
        feedback.append("Great posture! No trunk compensation detected during movement.")

    if participation_pct >= 65.0:
        feedback.append(f"Strong affected arm participation ({participation_pct}%). Keep it up!")
    else:
        feedback.append(f"Focus on engaging your affected arm more actively (Current participation: {participation_pct}%).")

    if imu.smoothness_score >= 60.0:
        feedback.append("Movement trajectory was fluid and controlled.")
    else:
        feedback.append("Try moving in slow, steady motions to improve movement smoothness.")

    return AIHABITEvaluationResult(
        overall_score=overall_score,
        completion_status=status,
        object_interaction_detected=interaction_detected,
        affected_arm_participation_pct=participation_pct,
        compensation_detected=compensation_detected,
        symmetry_score=round(symmetry_score, 3),
        movement_quality_score=imu.movement_quality_score,
        repetition_count=imu.repetition_count,
        min_hand_object_distance=min_dist,
        clinical_feedback=feedback
    )
