from datetime import datetime
from sqlalchemy import Column, Enum, String, Integer, DateTime, func, ForeignKey, Boolean
from sqlalchemy.orm import relationship
from app.database.database import Base
import enum

# Enum for gender
class GenderEnum(enum.Enum):
    male = "male"
    female = "female"

class User(Base):
    __tablename__ = "users"

    id = Column(Integer, primary_key=True, index=True)
    first_name = Column(String, nullable=False)  # ✅ Added first_name
    last_name = Column(String, nullable=False)   # ✅ Added last_name
    email = Column(String, unique=True, index=True, nullable=False)
    phone = Column(String, nullable=False)
    hashed_password = Column(String, nullable=False)
    age = Column(Integer)
    gender = Column(Enum("male", "female", name="genderenum"))
    is_verified = Column(Boolean, default=False)
    otp = Column(String, nullable=True)
    otp_expiration = Column(DateTime, nullable=True)
    created_at = Column(DateTime, default=datetime.utcnow)
    role = Column(Enum("user", "admin", name="userrole"), default="user")  # role field

    # Relationships
    images = relationship("Image", back_populates="user")
    predictions = relationship("Prediction", back_populates="user")
    tokens = relationship("UserToken", back_populates="user")
    notifications = relationship("Notification", back_populates="user", cascade="all, delete")
    
class UserToken(Base):
    __tablename__ = "user_tokens"

    id = Column(Integer, primary_key=True, index=True)
    user_id = Column(Integer, ForeignKey("users.id", ondelete="CASCADE"))
    token = Column(String, nullable=False)
    created_at = Column(DateTime, default=func.now())
    expires_at = Column(DateTime, nullable=True)

    user = relationship("User", back_populates="tokens")

class Image(Base):
    __tablename__ = "images"

    id = Column(Integer, primary_key=True, index=True)
    filename = Column(String, unique=True, nullable=False)
    user_id = Column(Integer, ForeignKey("users.id"), nullable=False)
    upload_time = Column(DateTime, default=func.now())

    user = relationship("User", back_populates="images")
    predictions = relationship("Prediction", back_populates="image")

class Prediction(Base):
    __tablename__ = "predictions"

    id = Column(Integer, primary_key=True, index=True)
    is_tongue = Column(Boolean, nullable=False)
    is_suspicious = Column(Boolean, nullable=True)  # nullable if not a tongue
    image_id = Column(Integer, ForeignKey("images.id"), nullable=False)
    user_id = Column(Integer, ForeignKey("users.id"), nullable=False)
    created_at = Column(DateTime, default=func.now())

    user = relationship("User", back_populates="predictions")
    image = relationship("Image", back_populates="predictions")

    @property
    def image_url(self) -> str:
        # Adjust this URL depending on how/where your images are served
        return f"http://127.0.0.1:8000/static/images/{self.filename}"
    

class Notification(Base):
    __tablename__ = "notifications"

    id = Column(Integer, primary_key=True, index=True)
    message = Column(String, nullable=False)
    is_read = Column(Boolean, default=False)
    created_at = Column(DateTime, default=datetime.utcnow)

    user_id = Column(Integer, ForeignKey("users.id"))
    user = relationship("User", back_populates="notifications")


# models.py
from sqlalchemy import Column, Integer, String, DateTime, Boolean
from sqlalchemy.sql import func

class HealthTip(Base):
    __tablename__ = "health_tips"
    
    id = Column(Integer, primary_key=True, index=True)
    content = Column(String, nullable=False)
    created_at = Column(DateTime(timezone=True), server_default=func.now())
    is_active = Column(Boolean, default=True)  # Allow admins to disable tips
    created_by = Column(Integer, ForeignKey("users.id"))  # Track which admin created it