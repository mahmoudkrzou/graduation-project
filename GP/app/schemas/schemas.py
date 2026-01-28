from pydantic import BaseModel, EmailStr, conint, StrictStr, Field, field_validator, model_validator
from datetime import datetime
from typing import Optional, Literal
import re

# -------------------------
# Reusable Base Schema for User Creation (Consolidating validation logic)
# -------------------------

class UserCreateBase(BaseModel):
    # --- Common Fields ---
    first_name: str = Field(..., min_length=1, max_length=50)
    last_name: str = Field(..., min_length=1, max_length=50)
    email: EmailStr
    phone: StrictStr
    password: str
    password_confirm: str
    age: conint(ge=6, le=120)
    gender: Literal["male", "female"]

    # --- Common Field Validators ---
    
    @field_validator('email')
    @classmethod
    def normalize_email(cls, v: str) -> str:
        return v.lower()

    @field_validator('phone')
    @classmethod
    def validate_phone(cls, v: str) -> str:
        if not re.match(r'^\+?\d{7,15}$', v):
            raise ValueError('Invalid phone number.')
        return v

    @field_validator('password')
    @classmethod
    def validate_password(cls, v: str) -> str:
        v = v.strip()
        if len(v) < 6 or not re.search(r'\d', v) or not re.search(r'[A-Za-z]', v):
            raise ValueError(
                "Password must be at least 6 characters long, contain at least one letter, and at least one number."
            )
        return v
    
    @field_validator('first_name', 'last_name')
    @classmethod
    def validate_name(cls, v: str) -> str:
        v = v.strip()
        if not v or len(v) > 50:
            raise ValueError('Name must be between 1 and 50 characters.')
        if not re.match(r'^[A-Za-z\s\-]+$', v):
            raise ValueError('Name can only contain letters, spaces, and hyphens.')
        return v

    # --- Cross-Field Validator ---
    @model_validator(mode="after")
    def check_passwords_match(self):
        if self.password != self.password_confirm:
            raise ValueError('Passwords do not match.')
        return self

    class Config:
        from_attributes = True


# -------------------------
# User Schemas (Using Base)
# -------------------------

# This replaces the original CreatedUserRequest and maintains all validations
class CreatedUserRequest(UserCreateBase):
    """Schema for standard user registration (inherits validation from UserCreateBase)"""
    pass

# This schema is used when a super admin registers a new admin.
# It uses the same fields and validations as the standard user, as requested.
class AdminCreateRequest(UserCreateBase):
    """Schema for admin registration (inherits validation from UserCreateBase)"""
    pass


class VerifyOTPRequest(BaseModel):
    email: EmailStr
    otp: str

    @field_validator('otp')
    @classmethod
    def validate_otp(cls, v):
        v = v.strip()
        if len(v) != 6 or not v.isdigit():
            raise ValueError('OTP must be exactly 6 digits long and contain only digits')
        return v


class UserResponse(BaseModel):
    id: int
    first_name: str
    last_name: str
    email: str
    phone: str
    age: int
    gender: str
    is_verified: bool
    role: str
    created_at: datetime
    
    @field_validator('created_at', mode='before')
    @classmethod
    def format_created_at(cls, v):
        if isinstance(v, datetime):
            return v.isoformat()
        return v
    
    class Config:
        from_attributes = True

class UserBasic(BaseModel):
    email: str

    class Config:
        from_attributes = True


class UserDetail(BaseModel):
    id: int
    first_name: str
    last_name: str
    email: str
    phone: str
    age: int
    gender: str
    is_verified: bool
    role: str
    created_at: datetime
    
    class Config:
        from_attributes = True


# -------------------------
# Authentication Schemas
# -------------------------

class UserTokenResponse(BaseModel):
    id: int
    user_id: int
    token: str
    created_at: datetime
    expires_at: datetime

    class Config:
        from_attributes = True


class LoginRequest(BaseModel):
    email: EmailStr
    password: str

    @field_validator("email")
    @classmethod
    def normalize_email(cls, v: str) -> str:
        return v.lower()

    @field_validator("password")
    @classmethod
    def password_not_empty(cls, v: str) -> str:
        if not v.strip():
            raise ValueError("Password cannot be empty or whitespace")
        return v


# -------------------------
# Image Schemas
# -------------------------

class ImageResponse(BaseModel):
    id: int
    filename: str
    upload_time: datetime
    user: UserBasic
    image_url: str
    prediction: str

    class Config:
        from_attributes = True


# -------------------------
# Password Reset Schemas (OTP-based)
# -------------------------

class ForgotPasswordRequest(BaseModel):
    email: EmailStr

    @field_validator("email")
    @classmethod
    def normalize_email(cls, v: str) -> str:
        return v.lower()


class ResetPasswordRequest(BaseModel):
    otp: str
    new_password: str
    confirm_password: str

    @field_validator("otp")
    @classmethod
    def validate_otp(cls, v: str) -> str:
        v = v.strip()
        if not re.fullmatch(r"\d{6}", v):
            raise ValueError("OTP must be a 6-digit number")
        return v

    @field_validator("new_password")
    @classmethod
    def validate_password(cls, v: str) -> str:
        v = v.strip()
        if len(v) < 6:
            raise ValueError("Password must be at least 6 characters long")
        if not re.search(r"[A-Za-z]", v):
            raise ValueError("Password must contain at least one letter")
        if not re.search(r"\d", v):
            raise ValueError("Password must contain at least one number")
        return v

    @model_validator(mode="after")
    def check_passwords_match_reset(self):
        if self.new_password != self.confirm_password:
            raise ValueError("Confirm password must match new password")
        return self


class TokenResponse(BaseModel):
    access_token: str
    token_type: str


# -------------------------
# Notification & Tip Schemas
# -------------------------

class NotificationCreate(BaseModel):
    user_id: int
    message: str

class NotificationResponse(BaseModel):
    id: int
    message: str
    is_read: bool
    created_at: datetime

    class Config:
        from_attributes = True

class BroadcastMessage(BaseModel):
    message: str

class HealthTipCreate(BaseModel):
    content: str

class HealthTipResponse(BaseModel):
    tip: str
    id: Optional[int] = None
    created_at: Optional[datetime] = None
    
    class Config:
        from_attributes = True

# -------------------------
# Password Change Schemas (for logged-in users)
# -------------------------
class ChangePasswordRequest(BaseModel):
    otp: str = Field(..., min_length=4, max_length=8)
    new_password: str
    confirm_new_password: str

    @field_validator("new_password")
    @classmethod
    def validate_password_strength(cls, v):
        if len(v) < 6:
            raise ValueError("Password must be at least 6 characters long")
        if not re.search(r"[A-Za-z]", v):
            raise ValueError("Password must contain at least one letter")
        if not re.search(r"\d", v):
            raise ValueError("Password must contain at least one number")
        return v
    
    # REMOVED the old @field_validator for password matching
    
    # ADDED: Correct Pydantic V2 model validator for cross-field comparison
    @model_validator(mode="after")
    def check_passwords_match_change(self):
        if self.new_password != self.confirm_new_password:
            raise ValueError("Confirm password must match new password")
        return self

class ChangePasswordResponse(BaseModel):
    message: str


class ResendOtpRequest(BaseModel):
    email: EmailStr

class ResendOtpResponse(BaseModel):
    message: str

# -------------------------
# NOTE: The provided AdminCreateData is effectively identical to UserCreateBase
# and AdminCreateRequest, so AdminCreateRequest is used for the endpoint.
# -------------------------


class UserRoleUpdate(BaseModel):
    # This field defines the new role to be assigned.
    # We restrict it to 'admin' for this specific endpoint's purpose.
    new_role: Literal["admin"]

class UserDemoteUpdate(BaseModel):
    # This field defines the new role to be assigned.
    new_role: Literal["user"]