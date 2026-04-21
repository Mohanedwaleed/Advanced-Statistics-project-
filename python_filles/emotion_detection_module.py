import cv2
from deepface import DeepFace

# Color map per emotion for overlay
EMOTION_COLORS = {
    'happy':     (0, 255, 128),
    'sad':       (255, 100, 0),
    'angry':     (0, 0, 255),
    'surprise':  (0, 200, 255),
    'fear':      (128, 0, 255),
    'disgust':   (0, 128, 0),
    'neutral':   (200, 200, 200),
}


def detect_emotion(frame, faces):
    """
    Analyse dominant emotion for each detected face region.

    Args:
        frame: BGR frame from OpenCV.
        faces: List of (x, y, w, h) from face_recognition_module.

    Returns:
        dominant_emotion (str): Emotion of the first/largest face, or 'none'.
        dominant_confidence (float): Confidence 0–100.
        annotated_frame: Frame with emotion labels drawn.
    """
    annotated = frame.copy()
    dominant_emotion = 'none'
    dominant_confidence = 0.0

    for (x, y, w, h) in faces:
        roi = frame[y:y + h, x:x + w]
        if roi.size == 0:
            continue
        try:
            result = DeepFace.analyze(
                roi,
                actions=['emotion'],
                enforce_detection=False,
                silent=True
            )
            if isinstance(result, list):
                result = result[0]

            emotion = result['dominant_emotion']
            confidence = result['emotion'][emotion]

            color = EMOTION_COLORS.get(emotion, (255, 255, 255))
            label = f"{emotion} ({confidence:.1f}%)"
            cv2.putText(annotated, label, (x, y + h + 20),
                        cv2.FONT_HERSHEY_SIMPLEX, 0.65, color, 2)

            # Track the first face as dominant
            if dominant_emotion == 'none':
                dominant_emotion = emotion
                dominant_confidence = confidence

        except Exception:
            pass  # Skip frame on analysis error

    return dominant_emotion, dominant_confidence, annotated