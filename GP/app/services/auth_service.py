from datetime import datetime, timedelta
from typing import Annotated
import bcrypt
from fastapi import Depends, HTTPException, status
from fastapi.security import OAuth2PasswordBearer
from jose import jwt, JWTError
from sqlalchemy.orm import Session
from passlib.context import CryptContext
from app.database.database import get_db
from app.models.models import User

# JWT config
SECRET_KEY = '197b2c37c391bed93fe80344fe73b806947a65e36206e05a1a23c2fa12702fe31'
ALGORITHM = 'HS256'

# Password hashing context
pwd_context = CryptContext(schemes=["bcrypt"], deprecated="auto")

# OAuth2 scheme for extracting token 
oauth2_bearer = OAuth2PasswordBearer(tokenUrl="auth/signin")

# ----------------------------
# 🔐 Password Hashing Functions
# ----------------------------

def get_password_hash(password: str) -> str:
    password_bytes = password.encode("utf-8")[:72]  # truncate to 72 bytes
    return pwd_context.hash(password_bytes)

def verify_password(plain_password: str, hashed_password: str) -> bool:
    plain_bytes = plain_password.encode("utf-8")[:72]  # truncate to 72 bytes
    return pwd_context.verify(plain_bytes, hashed_password)


# ----------------------------
# 🔑 Token Creation
# ----------------------------

def create_access_token(email: str, user_id: int, expires_delta: timedelta) -> str:
    expire_time = datetime.utcnow() + expires_delta
    payload = {
        "sub": email,
        "id": user_id,
        "exp": expire_time
    }
    return jwt.encode(payload, SECRET_KEY, algorithm=ALGORITHM)

# ----------------------------
# 👤 Sign In First
# ----------------------------

def sign_in(username: str, password: str, db: Session):
    user = db.query(User).filter(User.email == username).first()    

    if not user:
        return False

    if not bcrypt.checkpw(password.encode('utf-8'), user.hashed_password.encode('utf-8')):
        return False

    return user

# ----------------------------
# 👤 Then Check If Token Is Valid
# ----------------------------

def is_valid_token(
    token: Annotated[str, Depends(oauth2_bearer)],
    db: Session = Depends(get_db)
) -> User:
    try:
        # Decode token and extract fields
        payload = jwt.decode(token, SECRET_KEY, algorithms=[ALGORITHM])
        email: str = payload.get("sub")
        user_id: int = payload.get("id")
        exp: int = payload.get("exp")

        if email is None or user_id is None:
            raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail="Invalid token.")

        # Expiry check (extra safety, JWT already enforces it too)
        if exp and datetime.utcfromtimestamp(exp) < datetime.utcnow():
            raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail="Token has expired.")

        # Lookup user in DB
        user = db.query(User).filter(User.id == user_id, User.email == email).first()
        if not user:
            raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail="User not found.")

        # Optional: refresh token expiration stored in DB
        user.token_expiration = datetime.utcnow() + timedelta(minutes=5)
        db.commit()

        return user

    except JWTError:
        raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail="Could not validate token.")



from fastapi import Depends, HTTPException, status
from fastapi.security import OAuth2PasswordBearer
from sqlalchemy.orm import Session
from jose import jwt, JWTError
from datetime import datetime
from app.database.database import get_db
from app.models.models import User, UserToken
from app.services.auth_service import SECRET_KEY, ALGORITHM

oauth2_scheme = OAuth2PasswordBearer(tokenUrl="/auth/signin")

def get_current_user(token: str = Depends(oauth2_scheme), db: Session = Depends(get_db)) -> User:
    """
    Extracts the current user from JWT token and verifies:
        1. Token is valid
        2. Token exists in the DB (not revoked)
        3. Token has not expired
        4. User exists in the database
    Returns the User object if valid.
    Raises 401 if token invalid/revoked/expired, 404 if user not found.
    """
    try:
        # Decode JWT
        payload = jwt.decode(token, SECRET_KEY, algorithms=[ALGORITHM])
        user_id: int = payload.get("id")
        email: str = payload.get("sub")
        if not user_id or not email:
            raise HTTPException(
                status_code=status.HTTP_401_UNAUTHORIZED,
                detail="Invalid authentication credentials"
            )
    except JWTError:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid token"
        )

    # Check if token is still active in DB
    token_entry = db.query(UserToken).filter(
        UserToken.user_id == user_id,
        UserToken.token == token,
        UserToken.expires_at > datetime.utcnow()
    ).first()

    if not token_entry:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Token has been revoked or expired"
        )

    # Get user object from DB
    user = db.query(User).filter(User.id == user_id).first()
    if not user:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="User not found"
        )

    return user