import cv2
import mediapipe as mp
import numpy as np

# Initialize MediaPipe Face Mesh
mp_face_mesh = mp.solutions.face_mesh
face_mesh = mp_face_mesh.FaceMesh(
    static_image_mode=False,
    max_num_faces=1,
    refine_landmarks=True
)

# Drawing utils (optional, kept)
mp_drawing = mp.solutions.drawing_utils
drawing_spec = mp_drawing.DrawingSpec(thickness=1, circle_radius=1)

# Face direction thresholds
YAW_THRESHOLD = 0.03
PITCH_THRESHOLD_UP = 0.07
PITCH_THRESHOLD_DOWN = 0.12


def detect_face_direction(image_path):
    frame = cv2.imread(image_path)

    if frame is None:
        return "No face"

    image_rgb = cv2.cvtColor(frame, cv2.COLOR_BGR2RGB)
    results = face_mesh.process(image_rgb)

    if results.multi_face_landmarks:
        for face_landmarks in results.multi_face_landmarks:
            landmark_list = face_landmarks.landmark

            nose_tip = landmark_list[1]
            forehead = landmark_list[168]

            yaw = nose_tip.x - forehead.x
            pitch = nose_tip.y - forehead.y

            if yaw < -YAW_THRESHOLD:
                return "Looking Right"
            elif yaw > YAW_THRESHOLD:
                return "Looking Left"
            elif pitch > PITCH_THRESHOLD_DOWN:
                return "Looking Down"
            elif pitch < PITCH_THRESHOLD_UP:
                return "Looking Up"
            else:
                return "Facing Forward"

    return "No face"
