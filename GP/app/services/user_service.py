import smtplib
from email.mime.text import MIMEText
from email.mime.multipart import MIMEMultipart
from fastapi import HTTPException
import os
import shutil
from sqlalchemy.orm import Session
from app.models.models import Image, Prediction, User
from PIL import Image as PILImage
import numpy as np
import uuid
import shutil

import os
import torch
import torch.nn as nn
import numpy as np
from torchvision import models
from PIL import Image as PILImage



def send_reset_email(user_email: str, reset_token: int, db: Session) -> None:
    # Replace with your email and password
    sender_email = "adelalhaj3@gmail.com"
    sender_password = "mghijvglubrazpxh"

    # Verify the user exists in the database
    user = db.query(User).filter(User.email == user_email).first()
    
    if not user:
        raise HTTPException(status_code=404, detail="User not found")
    
    recipient_email = user.email  # Use the actual user's email

    # Email content
    subject = "Password Reset Request"
    body = f"Dear User,\n\nYour password reset token is: {reset_token}\n\nPlease use this token to reset your password. This token will expire in 5 minutes.\n\nBest regards,\nSupport Team"

    # Set up the MIME structure for the email
    msg = MIMEMultipart()
    msg["From"] = sender_email
    msg["To"] = recipient_email
    msg["Subject"] = subject

    # Attach the body text
    msg.attach(MIMEText(body, "plain"))

    try:
        # Set up the SMTP server and send the email
        with smtplib.SMTP("smtp.gmail.com", 587) as server:
            server.starttls()  # Secure the connection
            server.login(sender_email, sender_password)  # Login with your credentials
            server.sendmail(sender_email, recipient_email, msg.as_string())  # Send email

        print(f"Reset token sent to {recipient_email}")

    except Exception as e:
        print(f"Error sending email: {e}")
        raise HTTPException(status_code=500, detail="Failed to send reset email")
    

UPLOAD_DIR = "uploads"

MODEL_TONGUE_PATH = "ai_models/tongue_mobilenetv2.pt"
MODEL_SUSPICIOUS_PATH = "ai_models/resnet34_best.pth"

device = torch.device("cuda" if torch.cuda.is_available() else "cpu")


tongue_model = models.mobilenet_v2(pretrained=False)
tongue_model.classifier[1] = nn.Linear(
    tongue_model.classifier[1].in_features, 2
)

tongue_model.load_state_dict(
    torch.load(MODEL_TONGUE_PATH, map_location=device)
)

tongue_model.to(device)
tongue_model.eval()


# efficientnet_b0
# suspicious_model = models.efficientnet_b0(pretrained=False)

# # 🔴 CHANGE num_classes to what you trained with
# suspicious_model.classifier[1] = nn.Linear(
#     suspicious_model.classifier[1].in_features,
#     2   # example: binary classification
# )

# suspicious_model.load_state_dict(
#     torch.load("ai_models/efficientnet_b0_best.pth", map_location=device)
# )

# suspicious_model.to(device)
# suspicious_model.eval()



# Resnet
suspicious_model = models.resnet34(pretrained=False)
suspicious_model.fc = nn.Linear(
    suspicious_model.fc.in_features, 2
)

suspicious_model.load_state_dict(
    torch.load(MODEL_SUSPICIOUS_PATH, map_location=device)
)

suspicious_model.to(device)
suspicious_model.eval()



# Preprocessing function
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



def save_image(file, user_id: int, db: Session):
    os.makedirs(UPLOAD_DIR, exist_ok=True)
    unique_filename = f"{uuid.uuid4().hex}_{file.filename}"
    file_path = os.path.join(UPLOAD_DIR, unique_filename)
    with open(file_path, "wb") as buffer:
        shutil.copyfileobj(file.file, buffer)

    image_entry = Image(filename=unique_filename, user_id=user_id)
    db.add(image_entry)
    db.commit()
    db.refresh(image_entry)
    return image_entry


def predict_image(filename: str):
    file_path = os.path.join(UPLOAD_DIR, filename)

    try:
        input_tensor = preprocess_image(file_path)

        with torch.no_grad():
            # =========================
            # Step 1: Tongue detection
            # =========================
            tongue_outputs = tongue_model(input_tensor)
            is_tongue = int(torch.argmax(tongue_outputs, dim=1).item())

            if is_tongue == 0:
                return {"tongue": False, "suspicious": None}

            # =========================
            # Step 2: Suspicious detection
            # =========================
            suspicious_outputs = suspicious_model(input_tensor)
            is_suspicious = int(torch.argmax(suspicious_outputs, dim=1).item())

        return {
            "tongue": True,
            "suspicious": bool(is_suspicious)
        }

    except Exception as e:
        return {"error": str(e)}



def save_prediction(prediction_result: dict, image_id: int, user_id: int, db: Session):
    prediction_entry = Prediction(
        is_tongue=prediction_result["tongue"],
        is_suspicious=prediction_result["suspicious"],
        image_id=image_id,
        user_id=user_id
    )
    db.add(prediction_entry)
    db.commit()
    db.refresh(prediction_entry)
    return prediction_entry
