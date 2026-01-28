from typing import List
from fastapi import APIRouter, Depends, HTTPException, status, File, UploadFile
from sqlalchemy.orm import Session
from app.database.database import get_db
from app.models.models import Notification, User, Image, Prediction, HealthTip, UserToken
from app.services.auth_service import get_current_user, is_valid_token
from app.schemas.schemas import ForgotPasswordRequest, NotificationResponse, ResetPasswordRequest, UserResponse, ChangePasswordResponse, ChangePasswordRequest, ResendOtpResponse, ResendOtpRequest
import os
from datetime import datetime, timedelta
from app.services.user_service import send_reset_email, save_image, predict_image, save_prediction
from app.services.auth_service import SECRET_KEY, ALGORITHM
import random
from passlib.context import CryptContext
from fastapi.responses import FileResponse


router = APIRouter(
    prefix='/user',
    tags=['user']
)

UPLOAD_DIR = "uploads"
os.makedirs(UPLOAD_DIR, exist_ok=True)

bcrypt_context = CryptContext(schemes=["bcrypt"], deprecated="auto")


# --------------------- USER HISTORY --------------------- #
@router.get("/history/")
def get_user_history(current_user: User = Depends(is_valid_token), db: Session = Depends(get_db)):
    history = db.query(Prediction).filter_by(user_id=current_user.id).order_by(Prediction.created_at.desc()).all()


    result = []
    for pred in history:
        result.append(
            {
                "date": pred.created_at.strftime("%Y-%m-%d"),
                "result": "No signs of tongue cancer" if not pred.prediction else "Irregularity detected - advised recheck",
                "image_url": f"http://localhost:8000/uploads/{pred.image.filename}"
            }
        )

    return {
        "patient": {
            "id": current_user.id,
            "email": current_user.email,
            "age": current_user.age,
            "gender": current_user.gender,
        },
        "history": result,
    }


UPLOAD_DIR = "uploads"

@router.get("/images/{prediction_id}")
def get_prediction_image(prediction_id: int, current_user: User = Depends(is_valid_token), db: Session = Depends(get_db)):
    pred = db.query(Prediction).filter(Prediction.id == prediction_id).first()
    if not pred or not pred.image:
        raise HTTPException(status_code=404, detail="Image not found")

    file_path = os.path.join(UPLOAD_DIR, pred.image.filename)
    if not os.path.exists(file_path):
        raise HTTPException(status_code=404, detail="File not found")

    return FileResponse(file_path)



# --------------------- UPLOAD & PREDICT --------------------- #
from fastapi import APIRouter, File, UploadFile, Depends, HTTPException
from fastapi.responses import JSONResponse
from sqlalchemy.orm import Session
from PIL import Image as ImagePIL
import io


@router.post("/upload_predict/")
def upload_image(
    file: UploadFile = File(...),
    current_user: User = Depends(is_valid_token),
    db: Session = Depends(get_db)
):
    try:
        # ✅ Step 1: Check file type by MIME type
        allowed_types = ["image/jpeg", "image/png", "image/webp", "application/octet-stream"]
        if file.content_type not in allowed_types:
            raise HTTPException(
                status_code=400,
                detail="Invalid file type. Only JPEG, PNG, and WEBP images are allowed."
            )

        # ✅ Step 2: Check file size (optional but good practice)
        contents = file.file.read()
        max_size_mb = 5
        if len(contents) > max_size_mb * 1024 * 1024:
            raise HTTPException(
                status_code=400,
                detail=f"File too large. Max size is {max_size_mb} MB."
            )

        # ✅ Step 3: Check if it’s a valid image (not corrupted)
        try:
            ImagePIL.open(io.BytesIO(contents)).verify()
        except Exception:
            raise HTTPException(
                status_code=400,
                detail="Uploaded file is not a valid image or is corrupted."
            )

        # Reset file pointer after reading
        file.file.seek(0)

        # ✅ Step 4: Continue normal processing
        image_entry = save_image(file, current_user.id, db)
        prediction = predict_image(image_entry.filename)
        save_prediction(prediction, image_entry.id, current_user.id, db)

        return {
            "filename": image_entry.filename,
            "prediction": prediction,
            "message": "Image uploaded and prediction generated"
        }

    except HTTPException as e:
        # Return clean JSON for known validation errors
        return JSONResponse(status_code=e.status_code, content={"message": e.detail})

    except Exception as e:
        # Catch all other unexpected errors
        return JSONResponse(
            status_code=400,
            content={"message": f"Upload failed: {str(e)}"}
        )


from fastapi import Request

@router.get("/user-images")
def get_user_images(
    request: Request,
    current_user: User = Depends(is_valid_token),
    db: Session = Depends(get_db)
):
    preds = (
        db.query(Prediction)
        .filter(Prediction.user_id == current_user.id)
        .order_by(Prediction.created_at.desc())
        .all()
    )
    
    images = []
    for p in preds:
        if p.image:
            # Create prediction object (not string)
            prediction_result = {
                'is_tongue': p.is_tongue,
                'is_suspicious': p.is_suspicious
            }
            
            # Create user-friendly text based on prediction
            if not p.is_tongue:
                prediction_text = "Not a tongue image"
            elif p.is_suspicious == True:
                prediction_text = "Suspicious findings detected"
            elif p.is_suspicious == False:
                prediction_text = "No suspicious findings"
            else:
                prediction_text = "Analysis pending"
            
            # Get the actual base URL from the request
            base_url = str(request.base_url).rstrip('/')
            
            images.append({
                "id": str(p.id),
                "image_url": f"{base_url}/user/images/{p.id}",
                "prediction": prediction_text,  # User-friendly text
                "prediction_raw": prediction_result,  # Keep raw data as dict, not string
                "confidence": float(p.confidence) if hasattr(p, 'confidence') and p.confidence else 0.0,
                "upload_date": p.created_at.isoformat() if hasattr(p, 'created_at') and p.created_at else datetime.now().isoformat(),
                "filename": p.image.filename if p.image else None,
            })

    return {"images": images}

# --------------------- FORGOT PASSWORD (OTP) --------------------- #
@router.post("/forgot-password", status_code=status.HTTP_200_OK)
async def forgot_password(request: ForgotPasswordRequest, db: Session = Depends(get_db)):
    email = request.email.strip()

    # Look for the user in DB
    user = db.query(User).filter(User.email == email).first()

    # Check if email is not registered
    if not user:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Email not registered"
        )

    # Generate and send OTP for registered users
    otp = random.randint(100000, 999999)
    user.otp = str(otp)
    user.otp_expiration = datetime.utcnow() + timedelta(minutes=5)
    db.commit()
    
    # Send reset email
    send_reset_email(user.email, otp, db)

    return {
        "message": "An OTP has been sent to your email"
    }


# --------------------- RESET PASSWORD USING OTP --------------------- #
@router.post("/reset-password")
async def reset_password(request: ResetPasswordRequest, db: Session = Depends(get_db)):
    # Find user by OTP
    user = db.query(User).filter(User.otp == request.otp).first()

    if not user:
        raise HTTPException(status_code=404, detail="Invalid OTP")

    # Check OTP expiration
    if not user.otp_expiration or datetime.utcnow() > user.otp_expiration:
        raise HTTPException(status_code=400, detail="OTP has expired")

    # Update password
    user.hashed_password = bcrypt_context.hash(request.new_password)

    # Clear OTP fields
    user.otp = None
    user.otp_expiration = None

    db.commit()

    return {"message": "Password has been reset successfully"}



# app/routers/user.py

@router.get("/my-notifications", response_model=List[NotificationResponse])
def get_my_notifications(
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    return db.query(Notification).filter(Notification.user_id == current_user.id).all()

@router.post("/notifications/{notification_id}/read")
def mark_as_read(
    notification_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    notification = db.query(Notification).filter(
        Notification.id == notification_id,
        Notification.user_id == current_user.id
    ).first()

    if not notification:
        raise HTTPException(status_code=404, detail="Notification not found")

    notification.is_read = True
    db.commit()
    db.refresh(notification)

    return {"msg": "Notification marked as read", "id": notification.id}

@router.get("/notifications/unread-count")
def unread_count(
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    count = db.query(Notification).filter(
        Notification.user_id == current_user.id,
        Notification.is_read == False
    ).count()
    return {"unread_count": count}



from fastapi import WebSocket, WebSocketDisconnect, Depends
from app.services.auth_service import get_current_user
from app.models.models import User
from app.utils.connection_manager import manager
import uuid

@router.websocket("/ws/notifications/user")
async def ws_user_notifications(websocket: WebSocket, current_user: User = Depends(get_current_user)):
    await manager.connect_user(current_user.id, websocket)
    try:
        while True:
            await websocket.receive_text()  # keep connection alive
    except WebSocketDisconnect:
        manager.disconnect_user(current_user.id)


@router.websocket("/ws/notifications/guest")
async def ws_guest_notifications(websocket: WebSocket):
    guest_id = str(uuid.uuid4())  # unique ID per guest
    await manager.connect_guest(guest_id, websocket)
    try:
        while True:
            await websocket.receive_text()
    except WebSocketDisconnect:
        manager.disconnect_guest(guest_id)

# GET endpoint - retrieve tips from database
@router.get("/health-tip")
async def get_health_tip(db: Session = Depends(get_db)):
    """Get a random health tip from database"""
    
    # Get all active tips from database
    tips = db.query(HealthTip).filter(HealthTip.is_active == True).all()
    
    if not tips:
        # Fallback if no tips in database
        return {"tip": "Regular oral health checkups are important. Early detection saves lives!"}
    
    # Return random tip
    import random
    selected_tip = random.choice(tips)
    return {
        "tip": selected_tip.content,
        "id": selected_tip.id,
        "created_at": selected_tip.created_at.isoformat()
    }

@router.get("/me", response_model=UserResponse)
def get_current_user_info(
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    # إعادة تحميل المستخدم من قاعدة البيانات للتأكد من وجود أحدث البيانات
    user = db.query(User).filter(User.id == current_user.id).first()
    if not user:
        raise HTTPException(status_code=404, detail="User not found")
    return user

from sqlalchemy.exc import IntegrityError
from app.models.models import Image
@router.delete("/delete-account")
def delete_account(
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    try:
        # Reload user from DB to ensure session binding
        user = db.query(User).filter(User.id == current_user.id).first()
        if not user:
            raise HTTPException(status_code=404, detail="User not found")

        # Explicitly delete related records (if cascade not set)
        db.query(Image).filter(Image.user_id == user.id).delete()
        db.query(Prediction).filter(Prediction.user_id == user.id).delete()
        db.query(UserToken).filter(UserToken.user_id == user.id).delete()
        db.query(Notification).filter(Notification.user_id == user.id).delete()

        # Delete user
        db.delete(user)
        db.commit()

        return {"success": True, "message": "Account deleted successfully"}
    
    except IntegrityError as e:
        db.rollback()
        raise HTTPException(
            status_code=400,
            detail=f"Database integrity error: {str(e)}"
        )
    except Exception as e:
        db.rollback()
        raise HTTPException(
            status_code=500,
            detail=f"Failed to delete account: {str(e)}"
        )

# routers/auth.py
@router.post("/change-password", response_model=ChangePasswordResponse)
def change_password(
    payload: ChangePasswordRequest,
    db: Session = Depends(get_db),
):
    # 1. Validate OTP (example, adjust to your OTP logic)
    user = db.query(User).filter(User.otp == payload.otp).first()
    if not user:
        raise HTTPException(status_code=400, detail="Invalid OTP")

    # 2. Update password
    user.hashed_password = hash_password(payload.new_password)
    user.otp = None  # clear OTP after use
    db.add(user)
    db.commit()
    db.refresh(user)

    return {"message": "Password updated successfully"}

@router.post("/resend-otp", response_model=ResendOtpResponse)
def resend_otp(payload: ResendOtpRequest, db: Session = Depends(get_db)):
    user = db.query(User).filter(User.email == payload.email.lower()).first()
    if not user:
        raise HTTPException(status_code=404, detail="User not found")
    if user.is_verified:
        raise HTTPException(status_code=400, detail="Email already verified")

    # generate new OTP
    otp = random.randint(100000, 999999)
    user.otp = str(otp)   # assuming user.otp is a String column
    db.add(user)
    db.commit()

    # ✅ Send email with existing function
    send_reset_email(user_email=user.email, reset_token=otp, db=db)

    return {"message": "OTP resent successfully"}