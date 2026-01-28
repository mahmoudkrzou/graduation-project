from datetime import datetime, timedelta
import random
from fastapi import APIRouter, Depends, HTTPException, Request
from sqlalchemy import or_
from sqlalchemy.orm import Session, joinedload
from typing import List
import os
from app.database.database import get_db
from app.models.models import User, Image, Prediction, HealthTip
from app.schemas.schemas import AdminCreateRequest, BroadcastMessage, ImageResponse, ResendOtpResponse, UserBasic, UserDemoteUpdate, UserDetail, HealthTipResponse, HealthTipCreate, UserRoleUpdate, VerifyOTPRequest
from app.services.auth_service import get_current_user, get_password_hash
from app.services.user_service import send_reset_email

router = APIRouter(
    prefix='/admin',
    tags=['admin']
)

# -----------------------------
# Dependency to check admin role
# -----------------------------
def admin_required(current_user: User = Depends(get_current_user)):
    if current_user.role != "admin":
        raise HTTPException(status_code=403, detail="Admin access required")
    return current_user

# -----------------------------
# Admin Endpoints
# -----------------------------

@router.get("/images/by_email/{email}", response_model=List[ImageResponse])
def get_images_by_email(
    email: str,
    request: Request,
    db: Session = Depends(get_db),
    _: User = Depends(admin_required)
):
    images = (
        db.query(Image)
        .join(User)
        .filter(User.email == email)
        .options(joinedload(Image.user))
        .all()
    )
    if not images:
        raise HTTPException(status_code=404, detail="No images found for this email")

    result = []
    for img in images:
        prediction = (
            db.query(Prediction)
            .filter(Prediction.image_id == img.id)
            .first()
        )

        if prediction:
            if prediction.is_tongue:
                pred_value = "Tongue"
                if prediction.is_suspicious is not None:
                    pred_value += " - Suspicious" if prediction.is_suspicious else " - Normal"
            else:
                pred_value = "Not a tongue"
        else:
            pred_value = "N/A"

        img_url = str(request.base_url) + "uploads/" + img.filename

        user_data = {
            "email": img.user.email,
            "phone": img.user.phone,
            "age": img.user.age,
            "gender": img.user.gender,
        }

        result.append({
            "id": img.id,
            "filename": img.filename,
            "upload_time": img.upload_time,
            "user": user_data,
            "image_url": img_url,
            "prediction": pred_value,
        })
    return result


@router.get("/users/", response_model=List[UserDetail])
def get_all_users(
    skip: int = 0,
    limit: int = 100,
    search: str = None,
    db: Session = Depends(get_db),
    _: User = Depends(admin_required)
):
    query = db.query(User)
    
    # إضافة إمكانية البحث
    if search:
        query = query.filter(
            or_(
                User.email.ilike(f"%{search}%"),
                User.first_name.ilike(f"%{search}%"),
                User.last_name.ilike(f"%{search}%"),
                User.phone.ilike(f"%{search}%")
            )
        )
    
    users = query.offset(skip).limit(limit).all()
    return users


@router.delete("/users/{user_id}")
def delete_user(
    user_id: int,
    db: Session = Depends(get_db),
    _: User = Depends(admin_required)  # only admin can access
):
    # Find user
    user = db.query(User).filter(User.id == user_id).first()
    if not user:
        raise HTTPException(status_code=404, detail="User not found")

    db.query(Image).filter(Image.user_id == user_id).delete()

    db.query(Prediction).filter(Prediction.user_id == user_id).delete()

    db.query(Notification).filter(Notification.user_id == user_id).delete()

    # Delete the user record
    db.delete(user)
    db.commit()

    return {"message": "User deleted successfully"}

@router.delete("/images/{image_id}")
def delete_image(
    image_id: int,
    db: Session = Depends(get_db),
    _: User = Depends(admin_required)  # only admin can access
):
    image = db.query(Image).filter(Image.id == image_id).first()
    if not image:
        raise HTTPException(status_code=404, detail="Image not found")

    # Delete the image file from disk
    file_path = f"uploads/{image.filename}"
    if os.path.exists(file_path):
        os.remove(file_path)

    # Delete predictions linked to this image
    db.query(Prediction).filter(Prediction.image_id == image_id).delete()

    # Delete the image record
    db.delete(image)
    db.commit()

    return {"message": "Image deleted successfully"}





# app/routers/admin.py
from fastapi import WebSocket
from app.models.models import Notification
from app.schemas.schemas import NotificationCreate, NotificationResponse

active_connections: dict[int, WebSocket] = {}  # user_id -> WebSocket

@router.post("/notifications/", response_model=NotificationResponse)
def create_notification(
    notification: NotificationCreate,
    db: Session = Depends(get_db),
    _: User = Depends(admin_required)
):
    new_notification = Notification(
        user_id=notification.user_id,
        message=notification.message
    )
    db.add(new_notification)
    db.commit()
    db.refresh(new_notification)

    # 🔔 Push instantly if user is online via WebSocket
    if notification.user_id in active_connections:
        ws = active_connections[notification.user_id]
        import asyncio
        asyncio.create_task(ws.send_json({
            "id": new_notification.id,
            "message": new_notification.message,
            "created_at": str(new_notification.created_at)
        }))

    return new_notification


@router.delete("/delete-notification/{notification_id}")
def delete_notification(
    notification_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(admin_required)
):
    """
    Delete a notification by ID (Admin only)
    """
    # Find the notification
    notification = db.query(Notification).filter(
        Notification.id == notification_id
    ).first()
    
    # Check if notification exists
    if not notification:
        raise HTTPException(
            status_code=404, 
            detail=f"Notification with id {notification_id} not found"
        )
    
    # Delete the notification
    db.delete(notification)
    db.commit()
    
    return {
        "success": True,
        "message": f"Notification {notification_id} deleted successfully",
        "deleted_id": notification_id
    }



@router.get("/notifications/{user_id}", response_model=List[NotificationResponse])
def get_user_notifications(
    user_id: int,
    db: Session = Depends(get_db),
    _: User = Depends(admin_required)
):
    return db.query(Notification).filter(Notification.user_id == user_id).all()




from app.models.models import Notification
from app.schemas.schemas import NotificationResponse
from app.utils.connection_manager import manager


# @router.post("/notifications/broadcast")
# async def broadcast_notification(
#     broadcast_data: BroadcastMessage,  # Change to use the Pydantic model
#     db: Session = Depends(get_db),
#     _: User = Depends(admin_required)
# ):
#     # Only send to registered users (exclude guests)
#     users = db.query(User).filter(User.role != "guest").all()

#     notifications = []
#     for u in users:
#         notif = Notification(user_id=u.id, message=broadcast_data.message)  # Use broadcast_data.message
#         db.add(notif)
#         notifications.append(notif)
#     db.commit()

#     for n in notifications:
#         db.refresh(n)

#     # Real-time broadcast to online users only
#     await manager.broadcast({
#         "type": "broadcast",
#         "message": broadcast_data.message  # Use broadcast_data.message
#     })

#     return {"message": f"Broadcast sent to {len(users)} registered users"}


# POST endpoint - admin creates tip
@router.post("/health-tip")
async def create_health_tip(
    tip_data: HealthTipCreate,  # Pydantic model for request
    db: Session = Depends(get_db),
    current_user: User = Depends(admin_required)
):
    """Create a new health tip (admin only)"""
    
    # Create new tip in database
    db_tip = HealthTip(
        content=tip_data.content,
        created_by=current_user.email,
        is_active=True
    )
    
    db.add(db_tip)
    db.commit()
    db.refresh(db_tip)
    
    return {
        "message": "Health tip created successfully",
        "tip": db_tip.content,
        "id": db_tip.id
    }

# Optional: GET all tips for admin management
@router.get("/health-tips")
async def get_all_health_tips(
    db: Session = Depends(get_db),
    _: User = Depends(admin_required)
):
    """Get all health tips for admin management"""
    tips = db.query(HealthTip).order_by(HealthTip.created_at.desc()).all()
    return {"tips": tips}

@router.delete("/health-tip/{tip_id}")
async def delete_health_tip(
    tip_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(admin_required)
):
    """Delete a health tip (admin only)"""

    tip = db.query(HealthTip).filter(HealthTip.id == tip_id).first()

    if not tip:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Health tip not found"
        )

    db.delete(tip)
    db.commit()

    return {
        "message": "Health tip deleted successfully",
        "id": tip_id
    }



# --- TEMPORARY IN-MEMORY STORAGE for Admin Creation Requests ---
# In a real app, this should use a separate database table (AdminCreationQueue) 
# or a cache like Redis, but for simplicity, we use an in-memory dictionary.
# Key: New Admin Email, Value: Temporary User object data + OTP info
admin_creation_queue = {}


# ----------------------------------------
# 1. ADMIN REGISTRATION REQUEST (Step 1)
# ----------------------------------------
@router.patch("/users/{email}/promote", response_model=UserDetail)
def promote_user_to_admin(
    email: str, # Changed path parameter from user_id: int to email: str
    role_update: UserRoleUpdate,
    db: Session = Depends(get_db),
    # Only an existing admin can perform this promotion
    current_admin: User = Depends(admin_required) 
):
    """
    Promotes an existing user, identified by their email, to the specified role (only 'admin' allowed by schema).
    """
    # 1. Find the target user using email
    user = db.query(User).filter(User.email == email).first()
    
    if not user:
        raise HTTPException(status_code=404, detail=f"User with email '{email}' not found")

    # 2. Prevent promotion if the user is the requesting admin (safety check)
    if user.id == current_admin.id:
        raise HTTPException(status_code=400, detail="Cannot promote yourself.")
        
    # 3. Prevent promotion if the user is already an admin
    if user.role == "admin":
        raise HTTPException(status_code=400, detail="User is already an admin.")
    
    # 4. Update the role
    user.role = role_update.new_role # Will be "admin" based on schema
    
    # 5. Commit changes
    db.add(user)
    db.commit()
    db.refresh(user)
    
    return user


@router.patch("/users/{email}/demote", response_model=UserDetail)
def demote_admin_to_user(
    email: str, 
    role_update: UserDemoteUpdate, # Expects {"new_role": "user"}
    db: Session = Depends(get_db),
    # Only an existing admin can perform this demotion
    current_admin: User = Depends(admin_required) 
):
    """
    Demotes an existing admin user, identified by their email, back to a standard 'user' role.
    """
    # 1. Find the target user using email
    user = db.query(User).filter(User.email == email).first()
    
    if not user:
        raise HTTPException(status_code=404, detail=f"User with email '{email}' not found")

    # 2. Prevent demoting the current requesting admin (HIGHLY CRITICAL SAFETY CHECK)
    if user.id == current_admin.id:
        raise HTTPException(status_code=400, detail="Cannot demote yourself while logged in.")
        
    # 3. Prevent demoting if the user is already a standard user
    if user.role != "admin":
        raise HTTPException(status_code=400, detail=f"User is currently '{user.role}', not an admin.")
    
    # 4. Update the role
    user.role = role_update.new_role # Sets role to "user"
    
    # 5. Commit changes
    db.add(user)
    db.commit()
    db.refresh(user)
    
    return user