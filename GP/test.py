import os
import torch
import torch.nn as nn
import numpy as np
from torchvision import models
from PIL import Image as PILImage

# 👇 NEW imports for file picker
import tkinter as tk
from tkinter import filedialog


# =========================
# Model paths & device
# =========================
MODEL_TONGUE_PATH = "ai_models/tongue_mobilenetv2.pt"
#MODEL_SUSPICIOUS_PATH = "ai_models/resnet34_best.pth"
MODEL_SUSPICIOUS_PATH = "ai_models/efficientnet_b0_best (1).pth"

device = torch.device("cuda" if torch.cuda.is_available() else "cpu")


# =========================
# Load Tongue model
# =========================
tongue_model = models.mobilenet_v2(pretrained=False)
tongue_model.classifier[1] = nn.Linear(
    tongue_model.classifier[1].in_features, 2
)

tongue_model.load_state_dict(
    torch.load(MODEL_TONGUE_PATH, map_location=device)
)

tongue_model.to(device)
tongue_model.eval()


# =========================
# Load Suspicious model
# =========================

#suspicious_model = models.resnet34(pretrained=False)
#suspicious_model.fc = nn.Linear(
#    suspicious_model.fc.in_features, 2
#)
#
#suspicious_model.load_state_dict(
#    torch.load(MODEL_SUSPICIOUS_PATH, map_location=device)
#)
#
#suspicious_model.to(device)
#suspicious_model.eval()


#suspicious_model = models.mobilenet_v2(pretrained=False)

 # 🔴 IMPORTANT: set this to the same num_classes used in training
#suspicious_model.classifier[1] = nn.Linear(
#    suspicious_model.classifier[1].in_features,
#    2   # example: binary classification
#)

#suspicious_model.load_state_dict(
#    torch.load("ai_models/mobilenet_v2_best.pth", map_location=device)
#)

#suspicious_model.to(device)
#suspicious_model.eval()


suspicious_model = models.efficientnet_b0(pretrained=False)

suspicious_model.classifier[1] = nn.Linear(
    suspicious_model.classifier[1].in_features,
    2   # example: binary classification
)

suspicious_model.load_state_dict(
    torch.load(MODEL_SUSPICIOUS_PATH, map_location=device)
)

suspicious_model.to(device)
suspicious_model.eval()



# =========================
# Preprocessing
# =========================
def preprocess_image(file_path: str):
    img = PILImage.open(file_path).convert("RGB")
    img = img.resize((224, 224))

    img_array = np.array(img).astype(np.float32) / 255.0
    mean = np.array([0.485, 0.456, 0.406], dtype=np.float32)
    std = np.array([0.229, 0.224, 0.225], dtype=np.float32)

    img_array = (img_array - mean) / std
    img_array = np.transpose(img_array, (2, 0, 1))  # CHW
    img_array = np.expand_dims(img_array, axis=0)   # NCHW

    return torch.from_numpy(img_array).to(device)


# =========================
# Prediction
# =========================
def predict_image(file_path: str):
    input_tensor = preprocess_image(file_path)

    with torch.no_grad():
        # Step 1: Tongue detection
        tongue_outputs = tongue_model(input_tensor)
        is_tongue = int(torch.argmax(tongue_outputs, dim=1).item())

        #if is_tongue == 0:
        #    return {"tongue": False, "suspicious": None}

        # Step 2: Suspicious detection
        suspicious_outputs = suspicious_model(input_tensor)
        is_suspicious = int(torch.argmax(suspicious_outputs, dim=1).item())

    return {
        "tongue": True,
        "suspicious": bool(is_suspicious)
    }


# =========================
# File picker + test runner
# =========================
def main():
  while(True):
    root = tk.Tk()
    root.withdraw()  # hide main window

    file_path = filedialog.askopenfilename(
        title="Select an image",
        filetypes=[
            #("Image files", "*.jpg *.jpeg *.png *.bmp *.webp"),
            ("All files", "*.*")
        ]
    )

    if not file_path:
        print("❌ No image selected.")
        return

    print(f"\n📸 Selected image: {file_path}")

    result = predict_image(file_path)

    print("\n🧠 Prediction result:")
    #print(f"   Tongue detected: {result['tongue']}")

    if result["tongue"]:
        print(f"   Suspicious: {result['suspicious']}")


if __name__ == "__main__":
    main()
