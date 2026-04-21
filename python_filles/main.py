import cv2
import time
import sys, os
sys.path.insert(0, os.path.dirname(__file__))
from face_recognition_module import detect_faces
from emotion_detection_module import detect_emotion
from sign_language_module import detect_sign
from csv_logger import log_detection, ensure_log_exists

# ── Configuration ──────────────────────────────────────────────────────────────
CAMERA_INDEX = 0          # Change to 1, 2... if using external webcam
LOG_INTERVAL_SEC = 1.0    # Log to CSV every N seconds (avoid giant files)
SHOW_WINDOW = True        # Show live OpenCV window


def run():
    ensure_log_exists()
    cap = cv2.VideoCapture(CAMERA_INDEX)

    if not cap.isOpened():
        print(f"[ERROR] Cannot open camera at index {CAMERA_INDEX}")
        return

    print("[INFO] Starting AI Vision Pipeline. Press 'q' to quit.")

    last_log_time = 0.0
    frame_count = 0

    while True:
        ret, frame = cap.read()
        if not ret:
            print("[ERROR] Failed to grab frame.")
            break

        frame_count += 1

        # ── 1. Face Detection ──────────────────────────────────────────────────
        faces, frame = detect_faces(frame)
        face_detected = len(faces) > 0

        # ── 2. Emotion Detection (only when faces present) ─────────────────────
        emotion, emotion_conf, frame = ('none', 0.0, frame)
        if face_detected:
            emotion, emotion_conf, frame = detect_emotion(frame, faces)

        # ── 3. Sign Language Detection ─────────────────────────────────────────
        sign_label, sign_conf, frame = detect_sign(frame)

        # ── 4. HUD Overlay ─────────────────────────────────────────────────────
        info_lines = [
            f"Faces: {len(faces)}",
            f"Emotion: {emotion}",
            f"Sign: {sign_label}",
            f"Frame: {frame_count}",
        ]
        for i, line in enumerate(info_lines):
            cv2.putText(frame, line, (10, 25 + i * 28),
                        cv2.FONT_HERSHEY_SIMPLEX, 0.7, (255, 255, 0), 2)

        # ── 5. CSV Logging (throttled) ─────────────────────────────────────────
        now = time.time()
        if now - last_log_time >= LOG_INTERVAL_SEC:
            log_detection(
                face_detected=face_detected,
                face_count=len(faces),
                emotion=emotion,
                emotion_confidence=emotion_conf,
                sign_label=sign_label,
                sign_confidence=sign_conf
            )
            last_log_time = now

        # ── 6. Display ─────────────────────────────────────────────────────────
        if SHOW_WINDOW:
            cv2.imshow('AI Vision Pipeline', frame)
            if cv2.waitKey(1) & 0xFF == ord('q'):
                print("[INFO] Quit signal received.")
                break

    cap.release()
    cv2.destroyAllWindows()
    print("[INFO] Pipeline stopped.")


if __name__ == '__main__':
    run()