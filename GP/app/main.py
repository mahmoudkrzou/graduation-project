from fastapi import FastAPI, Depends
from sqlalchemy.orm import Session
from app.database.database import SessionLocal, Base, engine
from app.routers import auth, admin, user
from app.services.auth_service import is_valid_token
from fastapi.middleware.cors import CORSMiddleware
from fastapi.staticfiles import StaticFiles
from passlib.context import CryptContext
from app.models.models import User
import os

app = FastAPI()

app.mount("/uploads", StaticFiles(directory="uploads"), name="uploads")

# ------------------- CORS ------------------- #
origins = [
    "http://localhost:54268",
    "http://127.0.0.1:54268",
]

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# ------------------- Routers ------------------- #
app.include_router(auth.router)
app.include_router(user.router)
app.include_router(admin.router)

# ------------------- Static files ------------------- #
os.makedirs("uploads", exist_ok=True)
app.mount("/uploads", StaticFiles(directory="uploads"), name="uploads")

# ------------------- DB & Bcrypt ------------------- #
def get_db():
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()

bcrypt_context = CryptContext(schemes=["bcrypt"], deprecated="auto")
Base.metadata.create_all(bind=engine)

# ------------------- Startup Event ------------------- #
@app.on_event("startup")
def create_default_admin():
    db = SessionLocal()
    try:
        admin_email = "admin@example.com"
        admin_user = db.query(User).filter(User.email == admin_email).first()
        if not admin_user:
            admin_user = User(
                email=admin_email,
                phone="0000000000",
                first_name="Admin",
                last_name="Robe",
                is_verified=True,
                hashed_password=bcrypt_context.hash("Admin123!"),  # default password
                age=30,
                gender="male",
                role="admin"
            )
            db.add(admin_user)
            db.commit()
            print(f"Admin user created: {admin_email} / Admin123!")
        else:
            print(f"Admin already exists: {admin_email}")
    finally:
        db.close()
