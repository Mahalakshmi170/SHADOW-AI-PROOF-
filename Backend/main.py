"""
ShadowAIProof
Privacy-First AI Digital Evidence Intelligence Platform
Hackathon MVP - Complete Backend

Features:
- User Registration
- Secure Password Hashing
- JWT Authentication
- AI Risk Analysis for Messages
- Evidence Upload
- SHA-256 Evidence Fingerprint
- Evidence Integrity Verification
- Incident Management
- Incident Timeline
- Evidence Vault
- Dashboard Statistics
- Security Headers
- File Validation
- Explainable AI Risk Signals

NOTE:
The AI engine is an explainable heuristic MVP.
It is NOT a trained deepfake detection model.
A real ML model can later replace the AI engine
without changing the frontend API structure.
"""

# ============================================================
# IMPORTS
# ============================================================

import os
import re
import hmac
import uuid
import shutil
import hashlib
import secrets
from pathlib import Path
from datetime import datetime, timedelta, timezone
from enum import Enum
from typing import List, Optional

from fastapi import (
    FastAPI,
    Depends,
    HTTPException,
    status,
    UploadFile,
    File,
    Request,
)
from fastapi.middleware.cors import CORSMiddleware
from fastapi.security import OAuth2PasswordBearer
from fastapi.responses import JSONResponse

from pydantic import BaseModel, Field

from sqlalchemy import (
    create_engine,
    Column,
    Integer,
    String,
    Float,
    Boolean,
    DateTime,
    ForeignKey,
    Text,
    func,
)
from sqlalchemy.orm import (
    declarative_base,
    sessionmaker,
    Session,
    relationship,
)

from jose import jwt, JWTError


# ============================================================
# CONFIGURATION
# ============================================================

APP_NAME = "ShadowAIProof"
VERSION = "1.0.0-MVP"

BASE_DIR = Path(__file__).resolve().parent

DATABASE_URL = f"sqlite:///{BASE_DIR / 'shadowai.db'}"

UPLOAD_DIR = BASE_DIR / "uploads"
UPLOAD_DIR.mkdir(exist_ok=True)

MAX_UPLOAD_SIZE = 50 * 1024 * 1024

SECRET_KEY = os.getenv(
    "SECRET_KEY",
    secrets.token_hex(32)
)

ALGORITHM = "HS256"

ACCESS_TOKEN_EXPIRE_MINUTES = 60


ALLOWED_EXTENSIONS = {
    ".jpg",
    ".jpeg",
    ".png",
    ".gif",
    ".webp",
    ".bmp",
    ".heic",
    ".mp4",
    ".mov",
    ".avi",
    ".mkv",
    ".webm",
    ".pdf",
    ".doc",
    ".docx",
    ".txt",
    ".rtf",
    ".odt",
}


# ============================================================
# FASTAPI APPLICATION
# ============================================================

app = FastAPI(
    title="ShadowAIProof AI Evidence Engine",
    description=(
        "Privacy-first digital evidence intelligence API "
        "with explainable AI risk analysis."
    ),
    version=VERSION,
)


# ============================================================
# CORS
# ============================================================

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=False,
    allow_methods=["*"],
    allow_headers=["*"],
)


# ============================================================
# SECURITY HEADERS
# ============================================================

@app.middleware("http")
async def security_headers(request: Request, call_next):

    response = await call_next(request)

    response.headers["X-Content-Type-Options"] = "nosniff"
    response.headers["X-Frame-Options"] = "DENY"
    response.headers["X-XSS-Protection"] = "1; mode=block"
    response.headers["Referrer-Policy"] = "no-referrer"

    return response


# ============================================================
# DATABASE
# ============================================================

engine = create_engine(
    DATABASE_URL,
    connect_args={"check_same_thread": False},
)

SessionLocal = sessionmaker(
    autocommit=False,
    autoflush=False,
    bind=engine,
)

Base = declarative_base()


def get_db():

    db = SessionLocal()

    try:
        yield db

    finally:
        db.close()


# ============================================================
# DATABASE MODELS
# ============================================================

class User(Base):

    __tablename__ = "users"

    id = Column(
        Integer,
        primary_key=True,
        index=True
    )

    username = Column(
        String(64),
        unique=True,
        index=True,
        nullable=False
    )

    email = Column(
        String(128),
        unique=True,
        index=True,
        nullable=False
    )

    password_hash = Column(
        String(256),
        nullable=False
    )

    is_active = Column(
        Boolean,
        default=True
    )

    created_at = Column(
        DateTime,
        default=lambda: datetime.now(timezone.utc)
    )

    evidence_items = relationship(
        "Evidence",
        back_populates="owner",
        cascade="all, delete-orphan"
    )

    incidents = relationship(
        "Incident",
        back_populates="owner",
        cascade="all, delete-orphan"
    )

    analyses = relationship(
        "MessageAnalysis",
        back_populates="owner",
        cascade="all, delete-orphan"
    )


class Incident(Base):

    __tablename__ = "incidents"

    id = Column(
        Integer,
        primary_key=True,
        index=True
    )

    user_id = Column(
        Integer,
        ForeignKey("users.id"),
        nullable=False,
        index=True
    )

    title = Column(
        String(256),
        nullable=False
    )

    description = Column(
        Text,
        default=""
    )

    severity = Column(
        String(32),
        default="LOW"
    )

    status = Column(
        String(32),
        default="OPEN"
    )

    created_at = Column(
        DateTime,
        default=lambda: datetime.now(timezone.utc)
    )

    updated_at = Column(
        DateTime,
        default=lambda: datetime.now(timezone.utc)
    )

    owner = relationship(
        "User",
        back_populates="incidents"
    )

    evidence_items = relationship(
        "Evidence",
        back_populates="incident",
        cascade="all, delete-orphan"
    )


class Evidence(Base):

    __tablename__ = "evidence"

    id = Column(
        Integer,
        primary_key=True,
        index=True
    )

    user_id = Column(
        Integer,
        ForeignKey("users.id"),
        nullable=False,
        index=True
    )

    incident_id = Column(
        Integer,
        ForeignKey("incidents.id"),
        nullable=True,
        index=True
    )

    original_filename = Column(
        String(512),
        nullable=False
    )

    stored_filename = Column(
        String(512),
        nullable=False
    )

    file_type = Column(
        String(64),
        nullable=False
    )

    file_size = Column(
        Integer,
        nullable=False
    )

    sha256_hash = Column(
        String(64),
        nullable=False,
        index=True
    )

    short_fingerprint = Column(
        String(32),
        nullable=False
    )

    risk_score = Column(
        Integer,
        default=0
    )

    risk_level = Column(
        String(32),
        default="LOW"
    )

    confidence = Column(
        Integer,
        default=0
    )

    classification = Column(
        String(64),
        default="UNKNOWN"
    )

    explanation = Column(
        Text,
        default=""
    )

    created_at = Column(
        DateTime,
        default=lambda: datetime.now(timezone.utc)
    )

    owner = relationship(
        "User",
        back_populates="evidence_items"
    )

    incident = relationship(
        "Incident",
        back_populates="evidence_items"
    )

    verification_logs = relationship(
        "VerificationLog",
        back_populates="evidence",
        cascade="all, delete-orphan"
    )


class MessageAnalysis(Base):

    __tablename__ = "message_analyses"

    id = Column(
        Integer,
        primary_key=True,
        index=True
    )

    user_id = Column(
        Integer,
        ForeignKey("users.id"),
        nullable=False,
        index=True
    )

    message = Column(
        Text,
        nullable=False
    )

    risk_score = Column(
        Integer,
        default=0
    )

    risk_level = Column(
        String(32),
        default="LOW"
    )

    confidence = Column(
        Integer,
        default=0
    )

    signals = Column(
        Text,
        default=""
    )

    explanation = Column(
        Text,
        default=""
    )

    created_at = Column(
        DateTime,
        default=lambda: datetime.now(timezone.utc)
    )

    owner = relationship(
        "User",
        back_populates="analyses"
    )


class VerificationLog(Base):

    __tablename__ = "verification_logs"

    id = Column(
        Integer,
        primary_key=True,
        index=True
    )

    evidence_id = Column(
        Integer,
        ForeignKey("evidence.id"),
        nullable=False,
        index=True
    )

    original_hash = Column(
        String(64),
        nullable=False
    )

    current_hash = Column(
        String(64),
        nullable=False
    )

    verified = Column(
        Boolean,
        default=False
    )

    verified_at = Column(
        DateTime,
        default=lambda: datetime.now(timezone.utc)
    )

    evidence = relationship(
        "Evidence",
        back_populates="verification_logs"
    )


Base.metadata.create_all(bind=engine)


# ============================================================
# ENUMS
# ============================================================

class RiskLevel(str, Enum):

    LOW = "LOW"
    MEDIUM = "MEDIUM"
    HIGH = "HIGH"
    CRITICAL = "CRITICAL"


class IncidentSeverity(str, Enum):

    LOW = "LOW"
    MEDIUM = "MEDIUM"
    HIGH = "HIGH"
    CRITICAL = "CRITICAL"


class IncidentStatus(str, Enum):

    OPEN = "OPEN"
    INVESTIGATING = "INVESTIGATING"
    RESOLVED = "RESOLVED"
    CLOSED = "CLOSED"


# ============================================================
# PYDANTIC SCHEMAS
# ============================================================

class RegisterRequest(BaseModel):

    username: str = Field(
        ...,
        min_length=3,
        max_length=64
    )

    email: str

    password: str = Field(
        ...,
        min_length=6,
        max_length=128
    )


class LoginRequest(BaseModel):

    username: str

    password: str


class MessageRequest(BaseModel):

    message: str = Field(
        ...,
        min_length=1,
        max_length=5000
    )


class IncidentRequest(BaseModel):

    title: str = Field(
        ...,
        min_length=1,
        max_length=256
    )

    description: str = ""

    severity: IncidentSeverity = IncidentSeverity.LOW

    status: IncidentStatus = IncidentStatus.OPEN


class IncidentUpdateRequest(BaseModel):

    title: Optional[str] = None

    description: Optional[str] = None

    severity: Optional[IncidentSeverity] = None

    status: Optional[IncidentStatus] = None


class VerifyRequest(BaseModel):

    evidence_id: int


# ============================================================
# PASSWORD SECURITY
# ============================================================

PBKDF2_ITERATIONS = 260000


def hash_password(password: str) -> str:

    salt = secrets.token_bytes(16)

    derived = hashlib.pbkdf2_hmac(
        "sha256",
        password.encode("utf-8"),
        salt,
        PBKDF2_ITERATIONS
    )

    return (
        f"pbkdf2_sha256$"
        f"{PBKDF2_ITERATIONS}$"
        f"{salt.hex()}$"
        f"{derived.hex()}"
    )


def verify_password(
    password: str,
    stored_hash: str
) -> bool:

    try:

        scheme, iterations, salt_hex, digest = stored_hash.split("$")

        if scheme != "pbkdf2_sha256":
            return False

        salt = bytes.fromhex(salt_hex)

        derived = hashlib.pbkdf2_hmac(
            "sha256",
            password.encode("utf-8"),
            salt,
            int(iterations)
        )

        return hmac.compare_digest(
            derived.hex(),
            digest
        )

    except Exception:

        return False


# ============================================================
# JWT AUTHENTICATION
# ============================================================

oauth2_scheme = OAuth2PasswordBearer(
    tokenUrl="auth/login"
)


def create_token(user_id: int) -> str:

    expire = (
        datetime.now(timezone.utc)
        + timedelta(
            minutes=ACCESS_TOKEN_EXPIRE_MINUTES
        )
    )

    payload = {
        "sub": str(user_id),
        "exp": expire,
    }

    return jwt.encode(
        payload,
        SECRET_KEY,
        algorithm=ALGORITHM
    )


def get_current_user(
    token: str = Depends(oauth2_scheme),
    db: Session = Depends(get_db)
):

    try:

        payload = jwt.decode(
            token,
            SECRET_KEY,
            algorithms=[ALGORITHM]
        )

        user_id = payload.get("sub")

        if not user_id:
            raise HTTPException(
                status_code=401,
                detail="Invalid authentication token"
            )

        user = (
            db.query(User)
            .filter(User.id == int(user_id))
            .first()
        )

        if not user:
            raise HTTPException(
                status_code=401,
                detail="User not found"
            )

        if not user.is_active:
            raise HTTPException(
                status_code=403,
                detail="User account is inactive"
            )

        return user

    except JWTError:

        raise HTTPException(
            status_code=401,
            detail="Invalid or expired token"
        )


# ============================================================
# SHA-256 EVIDENCE FINGERPRINT
# ============================================================

def calculate_sha256(file_path: Path) -> str:

    sha256 = hashlib.sha256()

    with open(file_path, "rb") as file:

        while True:

            chunk = file.read(1024 * 1024)

            if not chunk:
                break

            sha256.update(chunk)

    return sha256.hexdigest()


def short_fingerprint(full_hash: str) -> str:

    return (
        full_hash[:8]
        + "..."
        + full_hash[-8:]
    )


# ============================================================
# AI RISK ENGINE
# ============================================================

class AIRiskEngine:

    SIGNALS = {

        "THREAT_LANGUAGE": {
            "weight": 25,
            "keywords": [
                "kill you",
                "hurt you",
                "harm you",
                "beat you",
                "destroy you",
                "threat",
                "threaten",
                "you will regret",
                "you will pay",
            ],
        },

        "BLACKMAIL": {
            "weight": 30,
            "keywords": [
                "blackmail",
                "or else",
                "expose you",
                "leak your",
                "release your photos",
                "release the photos",
                "everyone will see",
                "i will post",
                "i will share",
            ],
        },

        "FINANCIAL_MANIPULATION": {
            "weight": 20,
            "keywords": [
                "send money",
                "transfer money",
                "wire transfer",
                "bank account",
                "gift card",
                "bitcoin",
                "crypto",
                "urgent payment",
                "processing fee",
                "pay now",
            ],
        },

        "URGENCY_PRESSURE": {
            "weight": 15,
            "keywords": [
                "urgent",
                "immediately",
                "right now",
                "act now",
                "last chance",
                "final warning",
                "act fast",
                "within 24 hours",
            ],
        },

        "ACCOUNT_TAKEOVER": {
            "weight": 25,
            "keywords": [
                "otp",
                "one time password",
                "verification code",
                "your password",
                "reset your password",
                "share your pin",
                "security code",
            ],
        },

        "IMPERSONATION": {
            "weight": 20,
            "keywords": [
                "this is your bank",
                "official notice",
                "government agency",
                "police department",
                "income tax department",
                "tech support",
                "microsoft support",
                "amazon security team",
            ],
        },

        "COERCION": {
            "weight": 20,
            "keywords": [
                "you must",
                "you have no choice",
                "forced to",
                "do as i say",
                "no other option",
            ],
        },

        "PRIVACY_INVASION": {
            "weight": 25,
            "keywords": [
                "your home address",
                "we know where you live",
                "your location",
                "found your address",
                "your personal details",
                "your workplace",
            ],
        },

        "PLATFORM_SWITCH": {
            "weight": 10,
            "keywords": [
                "message me on whatsapp",
                "contact me on telegram",
                "move to signal",
                "text me on",
            ],
        },
    }

    URL_PATTERN = re.compile(
        r"https?://\S+|www\.\S+",
        re.IGNORECASE
    )

    SHORT_URL_PATTERN = re.compile(
        r"bit\.ly|tinyurl|t\.co|goo\.gl|ow\.ly",
        re.IGNORECASE
    )

    REPEATED_PUNCTUATION = re.compile(
        r"[!?]{3,}"
    )

    @classmethod
    def analyze(cls, message: str):

        text = message.lower()

        score = 0

        signals = []

        for signal_name, rule in cls.SIGNALS.items():

            for keyword in rule["keywords"]:

                if keyword in text:

                    signals.append(signal_name)

                    score += rule["weight"]

                    break

        if cls.URL_PATTERN.search(message):

            signals.append("SUSPICIOUS_LINK")

            score += 10

            if cls.SHORT_URL_PATTERN.search(message):

                signals.append(
                    "SHORTENED_LINK"
                )

                score += 10

        if cls.REPEATED_PUNCTUATION.search(message):

            signals.append(
                "PRESSURE_PUNCTUATION"
            )

            score += 5

        score = min(score, 100)

        if score >= 85:

            level = "CRITICAL"

        elif score >= 60:

            level = "HIGH"

        elif score >= 30:

            level = "MEDIUM"

        else:

            level = "LOW"

        if signals:

            confidence = min(
                98,
                45 + len(signals) * 10
            )

        else:

            confidence = 25

        if signals:

            explanation = (
                "AI Risk Radar detected "
                + ", ".join(sorted(set(signals)))
                + ". The message contains patterns "
                "associated with digital threats, "
                "manipulation, fraud or privacy risks."
            )

        else:

            explanation = (
                "No strong known threat pattern was "
                "detected by the current heuristic "
                "AI engine. This does not guarantee "
                "that the message is completely safe."
            )

        actions = []

        if level in ["HIGH", "CRITICAL"]:

            actions.extend([
                "Do not respond immediately.",
                "Do not share OTP, password or financial details.",
                "Preserve the original message as evidence.",
                "Create an incident and attach evidence.",
            ])

        elif level == "MEDIUM":

            actions.extend([
                "Verify the sender independently.",
                "Avoid clicking unknown links.",
                "Preserve the message for future reference.",
            ])

        else:

            actions.extend([
                "Continue normal caution.",
                "Do not share sensitive information unnecessarily.",
            ])

        return {
            "risk_score": score,
            "risk_level": level,
            "confidence": confidence,
            "signals": sorted(set(signals)),
            "explanation": explanation,
            "recommended_actions": actions,
        }


# ============================================================
# FILE CLASSIFICATION
# ============================================================

def classify_file(
    filename: str,
    size: int
):

    extension = Path(filename).suffix.lower()

    if extension in {
        ".jpg",
        ".jpeg",
        ".png",
        ".gif",
        ".webp",
        ".bmp",
        ".heic",
    }:

        classification = "IMAGE"

    elif extension in {
        ".mp4",
        ".mov",
        ".avi",
        ".mkv",
        ".webm",
    }:

        classification = "VIDEO"

    elif extension in {
        ".pdf",
        ".doc",
        ".docx",
        ".txt",
        ".rtf",
        ".odt",
    }:

        classification = "DOCUMENT"

    else:

        classification = "UNKNOWN"

    if size > 20 * 1024 * 1024:

        score = 20

        level = "MEDIUM"

        confidence = 60

        explanation = (
            "Large evidence file detected. "
            "The file is preserved, but additional "
            "AI analysis may be required."
        )

    else:

        score = 0

        level = "LOW"

        confidence = 70

        explanation = (
            f"Evidence classified as {classification}. "
            "Cryptographic SHA-256 fingerprint generated "
            "for integrity verification."
        )

    return {
        "classification": classification,
        "risk_score": score,
        "risk_level": level,
        "confidence": confidence,
        "explanation": explanation,
    }


# ============================================================
# ROOT
# ============================================================

@app.get("/")
def root():

    return {
        "app": APP_NAME,
        "version": VERSION,
        "status": "online",
        "message": "ShadowAIProof backend is running.",
    }


# ============================================================
# HEALTH CHECK
# ============================================================

@app.get("/health")
def health():

    return {
        "status": "healthy",
        "service": APP_NAME,
        "timestamp": datetime.now(timezone.utc),
    }


# ============================================================
# AI STATUS
# ============================================================

@app.get("/ai/status")
def ai_status():

    return {
        "engine": "ShadowAIProof-HeuristicEngine-v1",
        "type": "Explainable Rule-Based AI",
        "status": "ready",
        "deepfake_model": False,
        "message": (
            "AI Risk Engine is ready. "
            "A trained ML/deepfake model can be integrated later."
        ),
    }


# ============================================================
# REGISTER
# ============================================================

@app.post("/auth/register")
def register(
    data: RegisterRequest,
    db: Session = Depends(get_db)
):

    username = data.username.strip()

    email = data.email.strip().lower()

    if not re.match(
        r"^[A-Za-z0-9_.-]+$",
        username
    ):

        raise HTTPException(
            status_code=400,
            detail="Username contains invalid characters."
        )

    if not re.match(
        r"^[^@\s]+@[^@\s]+\.[^@\s]+$",
        email
    ):

        raise HTTPException(
            status_code=400,
            detail="Invalid email address."
        )

    existing_username = (
        db.query(User)
        .filter(User.username == username)
        .first()
    )

    if existing_username:

        raise HTTPException(
            status_code=400,
            detail="Username already exists."
        )

    existing_email = (
        db.query(User)
        .filter(User.email == email)
        .first()
    )

    if existing_email:

        raise HTTPException(
            status_code=400,
            detail="Email already exists."
        )

    user = User(
        username=username,
        email=email,
        password_hash=hash_password(
            data.password
        ),
    )

    db.add(user)

    db.commit()

    db.refresh(user)

    return {
        "message": "Account created successfully.",
        "user": {
            "id": user.id,
            "username": user.username,
            "email": user.email,
        },
    }


# ============================================================
# LOGIN
# ============================================================

@app.post("/auth/login")
def login(
    data: LoginRequest,
    db: Session = Depends(get_db)
):

    user = (
        db.query(User)
        .filter(
            User.username == data.username
        )
        .first()
    )

    if not user:

        raise HTTPException(
            status_code=401,
            detail="Invalid username or password."
        )

    if not verify_password(
        data.password,
        user.password_hash
    ):

        raise HTTPException(
            status_code=401,
            detail="Invalid username or password."
        )

    token = create_token(user.id)

    return {
        "access_token": token,
        "token_type": "bearer",
        "expires_in_minutes": ACCESS_TOKEN_EXPIRE_MINUTES,
        "user": {
            "id": user.id,
            "username": user.username,
            "email": user.email,
        },
    }


# ============================================================
# CURRENT USER
# ============================================================

@app.get("/auth/me")
def current_user(
    user: User = Depends(get_current_user)
):

    return {
        "id": user.id,
        "username": user.username,
        "email": user.email,
        "created_at": user.created_at,
        "is_active": user.is_active,
    }


# ============================================================
# MESSAGE AI ANALYSIS
# ============================================================

@app.post("/analyze/message")
def analyze_message(
    data: MessageRequest,
    db: Session = Depends(get_db),
    user: User = Depends(get_current_user)
):

    result = AIRiskEngine.analyze(
        data.message
    )

    analysis = MessageAnalysis(
        user_id=user.id,
        message=data.message,
        risk_score=result["risk_score"],
        risk_level=result["risk_level"],
        confidence=result["confidence"],
        signals=",".join(
            result["signals"]
        ),
        explanation=result["explanation"],
    )

    db.add(analysis)

    db.commit()

    db.refresh(analysis)

    return {
        "analysis_id": analysis.id,
        "input_type": "text_message",
        "engine": "ShadowAIProof-HeuristicEngine-v1",
        **result,
    }


# ============================================================
# UPLOAD EVIDENCE
# ============================================================

@app.post("/evidence/upload")
async def upload_evidence(
    file: UploadFile = File(...),
    incident_id: Optional[int] = None,
    db: Session = Depends(get_db),
    user: User = Depends(get_current_user)
):

    original_filename = file.filename or "unknown"

    extension = Path(
        original_filename
    ).suffix.lower()

    if extension not in ALLOWED_EXTENSIONS:

        raise HTTPException(
            status_code=400,
            detail=(
                "Unsupported evidence file type."
            )
        )

    if incident_id is not None:

        incident = (
            db.query(Incident)
            .filter(
                Incident.id == incident_id,
                Incident.user_id == user.id
            )
            .first()
        )

        if not incident:

            raise HTTPException(
                status_code=404,
                detail="Incident not found."
            )

    safe_name = (
        f"{uuid.uuid4().hex}"
        f"{extension}"
    )

    destination = UPLOAD_DIR / safe_name

    total_size = 0

    try:

        with open(
            destination,
            "wb"
        ) as buffer:

            while True:

                chunk = await file.read(
                    1024 * 1024
                )

                if not chunk:
                    break

                total_size += len(chunk)

                if total_size > MAX_UPLOAD_SIZE:

                    buffer.close()

                    destination.unlink(
                        missing_ok=True
                    )

                    raise HTTPException(
                        status_code=413,
                        detail=(
                            "File exceeds the 50 MB "
                            "upload limit."
                        )
                    )

                buffer.write(chunk)

    except HTTPException:

        raise

    except Exception as error:

        destination.unlink(
            missing_ok=True
        )

        raise HTTPException(
            status_code=500,
            detail=f"Upload failed: {error}"
        )

    file_hash = calculate_sha256(
        destination
    )

    fingerprint = short_fingerprint(
        file_hash
    )

    analysis = classify_file(
        original_filename,
        total_size
    )

    evidence = Evidence(
        user_id=user.id,
        incident_id=incident_id,
        original_filename=original_filename,
        stored_filename=safe_name,
        file_type=extension,
        file_size=total_size,
        sha256_hash=file_hash,
        short_fingerprint=fingerprint,
        risk_score=analysis["risk_score"],
        risk_level=analysis["risk_level"],
        confidence=analysis["confidence"],
        classification=analysis["classification"],
        explanation=analysis["explanation"],
    )

    db.add(evidence)

    db.commit()

    db.refresh(evidence)

    return {
        "message": "Evidence securely stored.",
        "evidence_id": evidence.id,
        "filename": original_filename,
        "classification": analysis["classification"],
        "file_size": total_size,
        "sha256": file_hash,
        "fingerprint": fingerprint,
        "risk_score": analysis["risk_score"],
        "risk_level": analysis["risk_level"],
        "confidence": analysis["confidence"],
        "explanation": analysis["explanation"],
        "integrity": "SHA-256 fingerprint created",
    }


# ============================================================
# EVIDENCE VAULT
# ============================================================

@app.get("/evidence/vault")
def evidence_vault(
    db: Session = Depends(get_db),
    user: User = Depends(get_current_user)
):

    evidence_items = (
        db.query(Evidence)
        .filter(
            Evidence.user_id == user.id
        )
        .order_by(
            Evidence.created_at.desc()
        )
        .all()
    )

    return {
        "count": len(evidence_items),
        "items": [
            {
                "id": item.id,
                "filename": item.original_filename,
                "type": item.file_type,
                "classification": item.classification,
                "size": item.file_size,
                "sha256": item.sha256_hash,
                "fingerprint": item.short_fingerprint,
                "risk_score": item.risk_score,
                "risk_level": item.risk_level,
                "confidence": item.confidence,
                "incident_id": item.incident_id,
                "created_at": item.created_at,
            }
            for item in evidence_items
        ],
    }


# ============================================================
# VERIFY EVIDENCE INTEGRITY
# ============================================================

@app.post("/evidence/verify")
def verify_evidence(
    data: VerifyRequest,
    db: Session = Depends(get_db),
    user: User = Depends(get_current_user)
):

    evidence = (
        db.query(Evidence)
        .filter(
            Evidence.id == data.evidence_id,
            Evidence.user_id == user.id
        )
        .first()
    )

    if not evidence:

        raise HTTPException(
            status_code=404,
            detail="Evidence not found."
        )

    file_path = (
        UPLOAD_DIR
        / evidence.stored_filename
    )

    if not file_path.exists():

        raise HTTPException(
            status_code=404,
            detail="Stored evidence file is missing."
        )

    current_hash = calculate_sha256(
        file_path
    )

    verified = hmac.compare_digest(
        evidence.sha256_hash,
        current_hash
    )

    log = VerificationLog(
        evidence_id=evidence.id,
        original_hash=evidence.sha256_hash,
        current_hash=current_hash,
        verified=verified,
    )

    db.add(log)

    db.commit()

    return {
        "evidence_id": evidence.id,
        "verified": verified,
        "original_hash": evidence.sha256_hash,
        "current_hash": current_hash,
        "integrity_status": (
            "INTEGRITY VERIFIED"
            if verified
            else "TAMPER DETECTED"
        ),
        "verification_timestamp": log.verified_at,
    }


# ============================================================
# CREATE INCIDENT
# ============================================================

@app.post("/incidents")
def create_incident(
    data: IncidentRequest,
    db: Session = Depends(get_db),
    user: User = Depends(get_current_user)
):

    incident = Incident(
        user_id=user.id,
        title=data.title,
        description=data.description,
        severity=data.severity.value,
        status=data.status.value,
    )

    db.add(incident)

    db.commit()

    db.refresh(incident)

    return {
        "message": "Incident created successfully.",
        "incident": {
            "id": incident.id,
            "title": incident.title,
            "description": incident.description,
            "severity": incident.severity,
            "status": incident.status,
            "created_at": incident.created_at,
        },
    }


# ============================================================
# LIST INCIDENTS
# ============================================================

@app.get("/incidents")
def list_incidents(
    db: Session = Depends(get_db),
    user: User = Depends(get_current_user)
):

    incidents = (
        db.query(Incident)
        .filter(
            Incident.user_id == user.id
        )
        .order_by(
            Incident.created_at.desc()
        )
        .all()
    )

    return {
        "count": len(incidents),
        "items": [
            {
                "id": incident.id,
                "title": incident.title,
                "description": incident.description,
                "severity": incident.severity,
                "status": incident.status,
                "created_at": incident.created_at,
                "updated_at": incident.updated_at,
                "evidence_count": len(
                    incident.evidence_items
                ),
            }
            for incident in incidents
        ],
    }


# ============================================================
# UPDATE INCIDENT
# ============================================================

@app.put("/incidents/{incident_id}")
def update_incident(
    incident_id: int,
    data: IncidentUpdateRequest,
    db: Session = Depends(get_db),
    user: User = Depends(get_current_user)
):

    incident = (
        db.query(Incident)
        .filter(
            Incident.id == incident_id,
            Incident.user_id == user.id
        )
        .first()
    )

    if not incident:

        raise HTTPException(
            status_code=404,
            detail="Incident not found."
        )

    if data.title is not None:

        incident.title = data.title

    if data.description is not None:

        incident.description = data.description

    if data.severity is not None:

        incident.severity = data.severity.value

    if data.status is not None:

        incident.status = data.status.value

    incident.updated_at = (
        datetime.now(timezone.utc)
    )

    db.commit()

    db.refresh(incident)

    return {
        "message": "Incident updated.",
        "incident_id": incident.id,
        "severity": incident.severity,
        "status": incident.status,
    }


# ============================================================
# INCIDENT TIMELINE
# ============================================================

@app.get("/timeline/{incident_id}")
def incident_timeline(
    incident_id: int,
    db: Session = Depends(get_db),
    user: User = Depends(get_current_user)
):

    incident = (
        db.query(Incident)
        .filter(
            Incident.id == incident_id,
            Incident.user_id == user.id
        )
        .first()
    )

    if not incident:

        raise HTTPException(
            status_code=404,
            detail="Incident not found."
        )

    timeline = []

    timeline.append({
        "event": "INCIDENT_CREATED",
        "timestamp": incident.created_at,
        "title": incident.title,
        "severity": incident.severity,
    })

    for evidence in incident.evidence_items:

        timeline.append({
            "event": "EVIDENCE_ADDED",
            "timestamp": evidence.created_at,
            "evidence_id": evidence.id,
            "filename": evidence.original_filename,
            "classification": evidence.classification,
            "risk_level": evidence.risk_level,
            "fingerprint": evidence.short_fingerprint,
        })

    timeline.sort(
        key=lambda item: item["timestamp"]
    )

    return {
        "incident_id": incident.id,
        "title": incident.title,
        "status": incident.status,
        "severity": incident.severity,
        "timeline": timeline,
    }


# ============================================================
# DASHBOARD
# ============================================================

@app.get("/dashboard")
def dashboard(
    db: Session = Depends(get_db),
    user: User = Depends(get_current_user)
):

    evidence_count = (
        db.query(Evidence)
        .filter(
            Evidence.user_id == user.id
        )
        .count()
    )

    incident_count = (
        db.query(Incident)
        .filter(
            Incident.user_id == user.id
        )
        .count()
    )

    analysis_count = (
        db.query(MessageAnalysis)
        .filter(
            MessageAnalysis.user_id == user.id
        )
        .count()
    )

    high_risk_evidence = (
        db.query(Evidence)
        .filter(
            Evidence.user_id == user.id,
            Evidence.risk_level.in_([
                "HIGH",
                "CRITICAL"
            ])
        )
        .count()
    )

    high_risk_messages = (
        db.query(MessageAnalysis)
        .filter(
            MessageAnalysis.user_id == user.id,
            MessageAnalysis.risk_level.in_([
                "HIGH",
                "CRITICAL"
            ])
        )
        .count()
    )

    open_incidents = (
        db.query(Incident)
        .filter(
            Incident.user_id == user.id,
            Incident.status.in_([
                "OPEN",
                "INVESTIGATING"
            ])
        )
        .count()
    )

    return {
        "user": user.username,
        "dashboard": {
            "total_evidence": evidence_count,
            "total_incidents": incident_count,
            "total_ai_analyses": analysis_count,
            "high_risk_evidence": high_risk_evidence,
            "high_risk_messages": high_risk_messages,
            "open_incidents": open_incidents,
        },
        "security": {
            "evidence_fingerprinting": True,
            "sha256_integrity": True,
            "password_hashing": True,
            "jwt_authentication": True,
        },
        "ai": {
            "engine": "ShadowAIProof-HeuristicEngine-v1",
            "explainable": True,
            "deepfake_model_connected": False,
        },
    }


# ============================================================
# RECENT ACTIVITY
# ============================================================

@app.get("/activity/recent")
def recent_activity(
    db: Session = Depends(get_db),
    user: User = Depends(get_current_user)
):

    evidence = (
        db.query(Evidence)
        .filter(
            Evidence.user_id == user.id
        )
        .order_by(
            Evidence.created_at.desc()
        )
        .limit(10)
        .all()
    )

    analyses = (
        db.query(MessageAnalysis)
        .filter(
            MessageAnalysis.user_id == user.id
        )
        .order_by(
            MessageAnalysis.created_at.desc()
        )
        .limit(10)
        .all()
    )

    activities = []

    for item in evidence:

        activities.append({
            "type": "EVIDENCE",
            "title": item.original_filename,
            "risk_level": item.risk_level,
            "timestamp": item.created_at,
        })

    for item in analyses:

        activities.append({
            "type": "AI_ANALYSIS",
            "title": "Message Risk Analysis",
            "risk_level": item.risk_level,
            "risk_score": item.risk_score,
            "timestamp": item.created_at,
        })

    activities.sort(
        key=lambda item: item["timestamp"],
        reverse=True
    )

    return {
        "activities": activities[:15]
    }


# ============================================================
# GLOBAL ERROR HANDLER
# ============================================================

@app.exception_handler(Exception)
async def global_exception_handler(
    request: Request,
    exc: Exception
):

    print(
        f"Unhandled error: {exc}"
    )

    return JSONResponse(
        status_code=500,
        content={
            "error": "Internal server error",
            "message": (
                "The backend encountered an "
                "unexpected error."
            ),
        },
    )


# ============================================================
# SERVER ENTRY POINT
# ============================================================

if __name__ == "__main__":

    import uvicorn

    uvicorn.run(
        "main:app",
        host="0.0.0.0",
        port=8000,
        reload=True,
    )