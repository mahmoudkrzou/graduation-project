from datetime import datetime, timedelta
import random
from fastapi import APIRouter, Depends, HTTPException, Request, status
from fastapi.security import OAuth2PasswordBearer, OAuth2PasswordRequestForm
from sqlalchemy.orm import Session
from passlib.context import CryptContext
from typing import Union
import re
from app.database.database import get_db
from app.models.models import User, UserToken
from app.schemas.schemas import CreatedUserRequest, LoginRequest, TokenResponse, VerifyOTPRequest
from app.services.auth_service import (
    create_access_token,
    verify_password,
    get_current_user
)
from app.services.user_service import send_reset_email

router = APIRouter(
    prefix="/auth",
    tags=["auth"]
)

bcrypt_context = CryptContext(schemes=["bcrypt"], deprecated="auto")
oauth2_scheme = OAuth2PasswordBearer(tokenUrl="auth/signin")

# -------------------------------
# 1. Send OTP to signup email
# -------------------------------
@router.post("/signup")
def send_signup_otp(user: CreatedUserRequest, db: Session = Depends(get_db)):
    # Check if email is already registered
    existing_user = db.query(User).filter(User.email == user.email).first()
    
    if existing_user:
        if existing_user.is_verified:
            raise HTTPException(status_code=400, detail="Email already registered and verified")
        else:
            # Update existing unverified user with all required fields
            existing_user.first_name = user.first_name
            existing_user.last_name = user.last_name
            existing_user.phone = user.phone
            existing_user.age = user.age
            existing_user.gender = user.gender
            existing_user.hashed_password = bcrypt_context.hash(user.password)
            existing_user.otp = str(random.randint(100000, 999999))
            existing_user.otp_expiration = datetime.utcnow() + timedelta(minutes=5)
            
            db.commit()
            
            # Send OTP to the actual user email
            send_reset_email(existing_user.email, existing_user.otp, db)
            
            return {"message": "OTP re-sent to email. Expires in 5 minutes."}

    # Generate OTP for new user
    otp = str(random.randint(100000, 999999))
    otp_expiration = datetime.utcnow() + timedelta(minutes=5)

    # Save new user with OTP and is_verified=False
    new_user = User(
        first_name=user.first_name,
        last_name=user.last_name,
        email=user.email,
        phone=user.phone,
        age=user.age,
        gender=user.gender,
        hashed_password=bcrypt_context.hash(user.password),
        is_verified=False,
        otp=otp,
        otp_expiration=otp_expiration
    )
    db.add(new_user)
    db.commit()
    db.refresh(new_user)

    # Send OTP to the actual user email
    send_reset_email(new_user.email, otp, db)

    return {"message": "OTP sent to email. Expires in 5 minutes."}
# -------------------------------
# 2. Verify OTP
# -------------------------------
@router.post("/verify-otp")
def verify_signup_otp(request: VerifyOTPRequest, db: Session = Depends(get_db)):
    # Access validated parameters
    email = request.email
    otp = request.otp

    user = db.query(User).filter(User.email == email).first()
    if not user:
        raise HTTPException(status_code=404, detail="User not found")
    if user.is_verified:
        raise HTTPException(status_code=400, detail="User already verified")
    if user.otp != otp or user.otp_expiration < datetime.utcnow():
        raise HTTPException(status_code=400, detail="Invalid or expired OTP")

    # Mark user as verified
    user.is_verified = True
    user.otp = None
    user.otp_expiration = None
    db.commit()
    db.refresh(user)

    return {"message": "Email verified successfully!"}

# -------------------------------
# 3. Login (OAuth2 compatible)
# -------------------------------
# Email regex for validation
EMAIL_REGEX = r"^[\w\.-]+@[\w\.-]+\.\w+$"

@router.post("/signin", response_model=TokenResponse)
def login(
    form_data: OAuth2PasswordRequestForm = Depends(),
    db: Session = Depends(get_db)
):
    email = form_data.username.strip().lower()
    password = form_data.password

    # Validate email format
    if not re.match(EMAIL_REGEX, email):
        raise HTTPException(status_code=422, detail="Invalid email format")

    # Validate password not empty
    if not password or not password.strip():
        raise HTTPException(status_code=422, detail="Password cannot be empty")

    # Check user in DB
    user = db.query(User).filter(User.email == email).first()
    if not user:
        raise HTTPException(status_code=404, detail="User not found")
    if not user.is_verified:
        raise HTTPException(status_code=401, detail="Email not verified")
    if not verify_password(password, user.hashed_password):
        raise HTTPException(status_code=401, detail="Invalid credentials")

    # Create access token
    access_token = create_access_token(
        email=user.email,
        user_id=user.id,
        expires_delta=timedelta(days= 30*2) # 2 months
    )

    # Save token in DB
    new_token = UserToken(
        user_id=user.id,
        token=access_token,
        created_at=datetime.utcnow(),
        expires_at=datetime.utcnow() + timedelta(days= 30*2)
    )
    db.add(new_token)
    db.commit()
    db.refresh(new_token)

    # Return response matching TokenResponse
    return {"access_token": access_token, "token_type": "bearer"}

# -------------------------------
# 4. Logout
# -------------------------------


def get_current_token(request: Request):
    auth_header = request.headers.get("Authorization")
    if not auth_header or not auth_header.startswith("Bearer "):
        raise HTTPException(status_code=401, detail="Missing or invalid token")
    token = auth_header.split(" ")[1]
    return token

@router.post("/logout")
def logout(
    current_user: User = Depends(get_current_user),  # get User object
    token: str = Depends(get_current_token),        # get raw token string
    db: Session = Depends(get_db)
):
    """
    Logout user by revoking the access token.
    """
    # Make sure token exists and belongs to this user
    token_entry = db.query(UserToken).filter(
        UserToken.user_id == current_user.id,
        UserToken.token == token
    ).first()

    if not token_entry:
        raise HTTPException(status_code=404, detail="Token not found or already revoked")

    db.delete(token_entry)
    db.commit()

    return {"message": "Logout successful, token revoked."}
