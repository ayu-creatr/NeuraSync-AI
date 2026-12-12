"""
NeuraAI Vision Service
Runs MediaPipe Hand Detection, Pose Detection, and YOLOv8 Object Detection on image frames.
Supports both MediaPipe 0.10.x (mp.solutions API) and 1.x (Tasks API).
No evaluation logic — outputs raw detections only (Phase 9).
"""
import time
import numpy as np
import cv2

# Lazy-initialised singletons
_hands_solution = None
_pose_solution = None
_yolo_model = None
_yolo_frame_count = 0
_yolo_last_objects = []
_pose_frame_count = 0
_pose_last_result = []

# Detected API style: "solutions" | "tasks" | "none"
_mp_api_style = None

# POSE landmark name map (subset used in rehab context)
POSE_LANDMARK_NAMES = {
    11: "left_shoulder",
    12: "right_shoulder",
    13: "left_elbow",
    14: "right_elbow",
    15: "left_wrist",
    16: "right_wrist",
    23: "left_hip",
    24: "right_hip",
}

# YOLO classes relevant to rehab activities
REHAB_OBJECT_LABELS = {"bottle", "cup", "book", "scissors", "knife", "fork", "spoon", "vase"}


# ── API Detection ────────────────────────────────────────────────────────────

def _detect_mp_api() -> str:
    """Detect which MediaPipe API style is available and cache result."""
    global _mp_api_style
    if _mp_api_style is not None:
        return _mp_api_style

    # Try old solutions API (MediaPipe <= 0.10.x)
    try:
        import mediapipe as mp
        _ = mp.solutions.hands  # raises AttributeError if not present
        _mp_api_style = "solutions"
        print("[Vision] Using MediaPipe Solutions API (0.10.x style)")
        return _mp_api_style
    except Exception:
        pass

    # Try new Tasks API (MediaPipe 1.x)
    try:
        import mediapipe.tasks.python.vision as _mv  # noqa
        _mp_api_style = "tasks"
        print("[Vision] Using MediaPipe Tasks API (1.x style)")
        return _mp_api_style
    except Exception:
        pass

    _mp_api_style = "none"
    print("[Vision] WARNING: No supported MediaPipe API found.")
    return _mp_api_style


# ── Solutions API helpers (MediaPipe 0.10.x) ─────────────────────────────────

def _get_hands_solutions():
    global _hands_solution
    if _hands_solution is None:
        import mediapipe as mp
        _hands_solution = mp.solutions.hands.Hands(
            static_image_mode=False,
            max_num_hands=2,
            min_detection_confidence=0.5,
            min_tracking_confidence=0.5,
        )
    return _hands_solution


def _get_pose_solutions():
    global _pose_solution
    if _pose_solution is None:
        import mediapipe as mp
        _pose_solution = mp.solutions.pose.Pose(
            static_image_mode=False,
            model_complexity=0,
            min_detection_confidence=0.5,
            min_tracking_confidence=0.5,
        )
    return _pose_solution


# ── Tasks API helpers (MediaPipe 1.x) ────────────────────────────────────────

def _get_hands_tasks():
    global _hands_solution
    if _hands_solution is None:
        import mediapipe.tasks.python.vision as mp_vision
        import mediapipe.tasks.python as mp_tasks
        base_options = mp_tasks.BaseOptions(delegate=mp_tasks.BaseOptions.Delegate.CPU)
        options = mp_vision.HandLandmarkerOptions(
            base_options=base_options,
            num_hands=2,
            min_hand_detection_confidence=0.5,
            min_hand_presence_confidence=0.5,
            min_tracking_confidence=0.5,
        )
        _hands_solution = mp_vision.HandLandmarker.create_from_options(options)
    return _hands_solution


def _get_pose_tasks():
    global _pose_solution
    if _pose_solution is None:
        import mediapipe.tasks.python.vision as mp_vision
        import mediapipe.tasks.python as mp_tasks
        base_options = mp_tasks.BaseOptions(delegate=mp_tasks.BaseOptions.Delegate.CPU)
        options = mp_vision.PoseLandmarkerOptions(
            base_options=base_options,
            min_pose_detection_confidence=0.5,
            min_tracking_confidence=0.5,
        )
        _pose_solution = mp_vision.PoseLandmarker.create_from_options(options)
    return _pose_solution


# ── YOLO ─────────────────────────────────────────────────────────────────────

def _get_yolo():
    global _yolo_model
    if _yolo_model is None:
        from ultralytics import YOLO
        _yolo_model = YOLO("yolov8n.pt")
    return _yolo_model


# ── Per-API detection helpers ─────────────────────────────────────────────────

def _detect_hands_solutions(image_rgb: np.ndarray) -> list:
    hands_result = []
    output = _get_hands_solutions().process(image_rgb)
    if output.multi_hand_landmarks and output.multi_handedness:
        for hand_lms, handedness_info in zip(
            output.multi_hand_landmarks,
            output.multi_handedness
        ):
            label = handedness_info.classification[0].label
            landmarks = [
                {"x": lm.x, "y": lm.y, "z": lm.z, "visibility": 1.0}
                for lm in hand_lms.landmark
            ]
            hands_result.append({"handedness": label, "landmarks": landmarks})
    return hands_result


def _detect_hands_tasks(image_rgb: np.ndarray) -> list:
    import mediapipe as mp
    hands_result = []
    mp_image = mp.Image(image_format=mp.ImageFormat.SRGB, data=image_rgb)
    output = _get_hands_tasks().detect(mp_image)
    if output.hand_landmarks and output.handedness:
        for hand_lms, handedness_info in zip(output.hand_landmarks, output.handedness):
            label = handedness_info[0].display_name
            landmarks = [
                {"x": lm.x, "y": lm.y, "z": lm.z, "visibility": 1.0}
                for lm in hand_lms
            ]
            hands_result.append({"handedness": label, "landmarks": landmarks})
    return hands_result


def _detect_pose_solutions(image_rgb: np.ndarray) -> list:
    pose_result = []
    output = _get_pose_solutions().process(image_rgb)
    if output.pose_landmarks:
        for idx, lm in enumerate(output.pose_landmarks.landmark):
            if idx in POSE_LANDMARK_NAMES:
                pose_result.append({
                    "index": idx,
                    "name": POSE_LANDMARK_NAMES[idx],
                    "x": lm.x, "y": lm.y, "z": lm.z,
                    "visibility": lm.visibility,
                })
    return pose_result


def _detect_pose_tasks(image_rgb: np.ndarray) -> list:
    import mediapipe as mp
    pose_result = []
    mp_image = mp.Image(image_format=mp.ImageFormat.SRGB, data=image_rgb)
    output = _get_pose_tasks().detect(mp_image)
    if output.pose_landmarks:
        for pose_lms in output.pose_landmarks:
            for idx, lm in enumerate(pose_lms):
                if idx in POSE_LANDMARK_NAMES:
                    pose_result.append({
                        "index": idx,
                        "name": POSE_LANDMARK_NAMES[idx],
                        "x": lm.x, "y": lm.y, "z": lm.z,
                        "visibility": getattr(lm, "visibility", 1.0),
                    })
    return pose_result


# ── Main public function ──────────────────────────────────────────────────────

def analyze_frame(image_bytes: bytes) -> dict:
    """
    Analyze a raw image for hand landmarks, pose landmarks, and objects.
    Returns a dict compatible with VisionResult schema.
    """
    start_time = time.time()

    nparr = np.frombuffer(image_bytes, np.uint8)
    image_bgr = cv2.imdecode(nparr, cv2.IMREAD_COLOR)
    if image_bgr is None:
        return {
            "hands": [], "pose_landmarks": [], "detected_objects": [],
            "frame_width": 0, "frame_height": 0, "processing_time_ms": 0.0,
        }

    h, w = image_bgr.shape[:2]

    # Downscale high-resolution frames to 320px max for low-latency CPU model inference
    max_dim = 320
    if max(h, w) > max_dim:
        scale = max_dim / float(max(h, w))
        infer_w, infer_h = int(w * scale), int(h * scale)
        infer_bgr = cv2.resize(image_bgr, (infer_w, infer_h), interpolation=cv2.INTER_AREA)
    else:
        infer_w, infer_h = w, h
        infer_bgr = image_bgr

    image_rgb = cv2.cvtColor(infer_bgr, cv2.COLOR_BGR2RGB)

    api = _detect_mp_api()
    hands_result = []
    pose_result = []

    # ── MediaPipe Hands (Every Frame — Critical for real-time tracking) ──
    try:
        if api == "solutions":
            hands_result = _detect_hands_solutions(image_rgb)
        elif api == "tasks":
            hands_result = _detect_hands_tasks(image_rgb)
    except Exception as e:
        print(f"[Vision] Hand detection error: {e}")

    # ── MediaPipe Pose (Throttled: runs every 2nd frame) ───────────────
    global _pose_frame_count, _pose_last_result
    _pose_frame_count += 1
    if _pose_frame_count % 2 == 1:
        try:
            if api == "solutions":
                _pose_last_result = _detect_pose_solutions(image_rgb)
            elif api == "tasks":
                _pose_last_result = _detect_pose_tasks(image_rgb)
        except Exception as e:
            print(f"[Vision] Pose detection error: {e}")
    pose_result = _pose_last_result

    # ── YOLO Object Detection (Throttled: runs every 5th frame) ───────
    global _yolo_frame_count, _yolo_last_objects
    _yolo_frame_count += 1
    if _yolo_frame_count % 5 == 1:
        try:
            yolo = _get_yolo()
            results = yolo.predict(image_rgb, imgsz=320, verbose=False, conf=0.35)
            new_objects = []
            if results and len(results) > 0:
                for box in results[0].boxes:
                    cls_id = int(box.cls[0])
                    label = results[0].names.get(cls_id, "unknown")
                    if label.lower() != "person":
                        conf = float(box.conf[0])
                        x1, y1, x2, y2 = box.xyxy[0].tolist()
                        new_objects.append({
                            "label": label,
                            "confidence": round(conf, 3),
                            "bbox": [
                                round(x1 / infer_w, 4), round(y1 / infer_h, 4),
                                round(x2 / infer_w, 4), round(y2 / infer_h, 4),
                            ],
                        })
            _yolo_last_objects = new_objects
        except Exception as e:
            print(f"[Vision] YOLO detection error: {e}")
    
    objects_result = _yolo_last_objects

    processing_ms = round((time.time() - start_time) * 1000, 2)

    return {
        "hands": hands_result,
        "pose_landmarks": pose_result,
        "detected_objects": objects_result,
        "frame_width": w,
        "frame_height": h,
        "processing_time_ms": processing_ms,
    }


def warmup_vision_models() -> None:
    """Pre-load MediaPipe and YOLO models on startup to avoid first-frame latency."""
    api = _detect_mp_api()
    try:
        if api == "solutions":
            _get_hands_solutions()
            _get_pose_solutions()
        elif api == "tasks":
            _get_hands_tasks()
            _get_pose_tasks()
    except Exception as e:
        print(f"[Vision] MediaPipe warmup error: {e}")

    try:
        _get_yolo()
    except Exception as e:
        print(f"[Vision] YOLO warmup error: {e}")


