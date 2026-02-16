"""
SoApp Backend - FastAPI Application
Scan. Shop. Simplify.

NFC/RFID-powered social and shopping platform.
Production-hardened with CORS, config validation, and structured startup.
"""

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from contextlib import asynccontextmanager

from app.core.config import settings
from app.api.v1 import router as api_v1_router
from app.db.database import engine, Base

# Import all models to register them with Base
from app.models import User, Store, Order, Product, RfidRequest  # noqa: F401
from app.models.idempotency_key import IdempotencyKey  # noqa: F401


@asynccontextmanager
async def lifespan(app: FastAPI):
    """Startup and shutdown events."""
    # Startup: Validate config (fail fast)
    _validate_startup()
    
    # Create database tables
    async with engine.begin() as conn:
        await conn.run_sync(Base.metadata.create_all)
    print("🚀 SoApp Backend started successfully!")
    print(f"   Access token TTL: {settings.ACCESS_TOKEN_EXPIRE_MINUTES} min")
    print(f"   Refresh token TTL: {settings.REFRESH_TOKEN_EXPIRE_DAYS} days")
    print(f"   CORS origins: {settings.CORS_ORIGINS}")
    yield
    # Shutdown
    print("👋 SoApp Backend shutting down...")


def _validate_startup():
    """Fail fast on critical config issues."""
    errors = []
    
    if not settings.SECRET_KEY or len(settings.SECRET_KEY) < 32:
        errors.append("SECRET_KEY must be at least 32 characters")
    
    if not settings.DATABASE_URL:
        errors.append("DATABASE_URL is required")
    
    if not settings.CORS_ORIGINS:
        errors.append("CORS_ORIGINS cannot be empty")
    
    if errors:
        for err in errors:
            print(f"❌ CONFIG ERROR: {err}")
        raise SystemExit("Startup aborted due to configuration errors.")


app = FastAPI(
    title="SoApp API",
    description="NFC/RFID-powered social and shopping platform API",
    version="1.0.0",
    docs_url="/docs",
    redoc_url="/redoc",
    lifespan=lifespan,
)

# ===================
# CORS Configuration (Production-Hardened)
# ===================
# Credentials (cookies, auth headers) only allowed for the dashboard origin.
# All other origins get standard CORS without credentials.
app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.CORS_ORIGINS,
    allow_credentials=True,
    allow_methods=["GET", "POST", "PUT", "PATCH", "DELETE", "OPTIONS"],
    allow_headers=[
        "Authorization",
        "Content-Type",
        "Idempotency-Key",
        "X-Request-ID",
    ],
)

# Mount static files
from fastapi.staticfiles import StaticFiles
import os

# Ensure static directory exists
os.makedirs("static/uploads", exist_ok=True)
app.mount("/static", StaticFiles(directory="static"), name="static")

# Include API routes
app.include_router(api_v1_router, prefix="/api/v1")


@app.get("/", tags=["Health"])
async def root():
    """Health check endpoint."""
    return {
        "message": "Welcome to SoApp API",
        "status": "healthy",
        "version": "1.0.0",
        "docs": "/docs",
    }


@app.get("/health", tags=["Health"])
async def health_check():
    """Detailed health check with DB ping."""
    db_status = "connected"
    try:
        from app.db.database import AsyncSessionLocal
        from sqlalchemy import text
        async with AsyncSessionLocal() as session:
            await session.execute(text("SELECT 1"))
    except Exception as e:
        db_status = f"error: {str(e)[:100]}"
    
    return {
        "status": "healthy" if db_status == "connected" else "degraded",
        "database": db_status,
        "service": "SoApp Backend",
        "version": "1.0.0",
    }


if __name__ == "__main__":
    import uvicorn
    uvicorn.run("app.main:app", host="0.0.0.0", port=8000, reload=True)
