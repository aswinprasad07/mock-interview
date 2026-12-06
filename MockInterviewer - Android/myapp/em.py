# import cv2
# import numpy as np
# from tensorflow.keras.models import model_from_json
# from tensorflow.keras.preprocessing import image
#
# face_cascade = cv2.CascadeClassifier(
#     r'C:\Users\VICTUS\PycharmProjects\MockInterviewer\model\haarcascade_frontalface_default.xml'
# )
#
# emotions = ('angry', 'disgust', 'fear', 'happy', 'sad', 'surprise', 'neutral')
#
#
# def camclick(img_path):
#     img = cv2.imread(img_path)
#
#     if img is None:
#         return 'neutral'
#
#     gray = cv2.cvtColor(img, cv2.COLOR_BGR2GRAY)
#     faces = face_cascade.detectMultiScale(gray, 1.3, 5)
#
#     for (x, y, w, h) in faces:
#         detected_face = img[y:y+h, x:x+w]
#         detected_face = cv2.cvtColor(detected_face, cv2.COLOR_BGR2GRAY)
#         detected_face = cv2.resize(detected_face, (48, 48))
#
#         img_pixels = image.img_to_array(detected_face)
#         img_pixels = np.expand_dims(img_pixels, axis=0)
#         img_pixels /= 255
#
#         model = model_from_json(
#             open(
#                 r"C:\Users\VICTUS\PycharmProjects\MockInterviewer\model\facial_expression_model_structure.json",
#                 "r"
#             ).read()
#         )
#
#         model.load_weights(
#             r'C:\Users\VICTUS\PycharmProjects\MockInterviewer\model\facial_expression_model_weights.h5'
#         )
#
#         predictions = model.predict(img_pixels)
#         max_index = np.argmax(predictions[0])
#
#         return emotions[max_index]
#
#     return 'neutral'
#
#
# # === CLI ENTRY ===
# if __name__ == "__main__":
#     r = input()
#     res = camclick(r)
#
#     with open(
#         r'C:\Users\VICTUS\PycharmProjects\MockInterviewer\sample.txt',
#         'w'
#     ) as file:
#         file.write(res)
#
#     print(res)
import cv2
import numpy as np
import os
from tensorflow.keras.models import model_from_json
from tensorflow.keras.preprocessing import image

# Load Face Cascade once
face_cascade = cv2.CascadeClassifier(
    r'C:\Users\VICTUS\PycharmProjects\MockInterviewer\model\haarcascade_frontalface_default.xml'
)

emotions = ('angry', 'disgust', 'fear', 'happy', 'sad', 'surprise', 'neutral')

# --- GLOBAL MODEL LOADING ---
# This loads the model into RAM once when the server starts
STRUCTURE_PATH = r"C:\Users\VICTUS\PycharmProjects\MockInterviewer\model\facial_expression_model_structure.json"
WEIGHTS_PATH = r'C:\Users\VICTUS\PycharmProjects\MockInterviewer\model\facial_expression_model_weights.h5'

print("Loading Emotion Model...")
with open(STRUCTURE_PATH, "r") as f:
    model = model_from_json(f.read())
model.load_weights(WEIGHTS_PATH)
print("Emotion Model Loaded Successfully.")

def camclick(img_path):
    img = cv2.imread(img_path)
    if img is None:
        return 'neutral'

    gray = cv2.cvtColor(img, cv2.COLOR_BGR2GRAY)
    faces = face_cascade.detectMultiScale(gray, 1.3, 5)

    for (x, y, w, h) in faces:
        detected_face = img[y:y+h, x:x+w]
        detected_face = cv2.cvtColor(detected_face, cv2.COLOR_BGR2GRAY)
        detected_face = cv2.resize(detected_face, (48, 48))

        img_pixels = image.img_to_array(detected_face)
        img_pixels = np.expand_dims(img_pixels, axis=0)
        img_pixels /= 255

        # Predict using the global model already in memory
        predictions = model.predict(img_pixels, verbose=0)
        max_index = np.argmax(predictions[0])
        return emotions[max_index]

    return 'neutral'

if __name__ == "__main__":
    # Support for CLI if you still need it
    r = input("Enter image path: ")
    print(camclick(r))