import csv
import os
from datetime import datetime

LOG_PATH = os.path.join(os.path.dirname(__file__), '..', 'data', 'detections_log.csv')
HEADERS = ['timestamp', 'face_detected', 'face_count', 'emotion', 'emotion_confidence', 'sign_label', 'sign_confidence']


def ensure_log_exists():
    """Create the CSV file with headers if it doesn't exist."""
    os.makedirs(os.path.dirname(LOG_PATH), exist_ok=True)
    if not os.path.exists(LOG_PATH):
        with open(LOG_PATH, 'w', newline='') as f:
            writer = csv.DictWriter(f, fieldnames=HEADERS)
            writer.writeheader()


def log_detection(face_detected: bool, face_count: int, emotion: str,
                  emotion_confidence: float, sign_label: str, sign_confidence: float):
    """Append one row to the CSV log."""
    ensure_log_exists()
    row = {
        'timestamp': datetime.now().strftime('%Y-%m-%d %H:%M:%S'),
        'face_detected': int(face_detected),
        'face_count': face_count,
        'emotion': emotion if emotion else 'none',
        'emotion_confidence': round(emotion_confidence, 4) if emotion_confidence else 0.0,
        'sign_label': sign_label if sign_label else 'none',
        'sign_confidence': round(sign_confidence, 4) if sign_confidence else 0.0,
    }
    with open(LOG_PATH, 'a', newline='') as f:
        writer = csv.DictWriter(f, fieldnames=HEADERS)
        writer.writerow(row)