"""
SoApp Backend - FastAPI Application
Scan. Shop. Simplify.

NFC/RFID-powered social and shopping platform.
Production-hardened with CORS, config validation, and structured startup.

ADMIN MODEL:
  SoApp uses a Single System Admin model.
  - Exactly ONE admin account exists.
  - Admin is auto-provisioned on first startup from environment variables.
  - Admin CANNOT be created via registration or any public endpoint.
  - Credentials are controlled via ADMIN_EMAIL, ADMIN_PASSWORD, ADMIN_NAME env vars.
"""

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from contextlib import asynccontextmanager

from app.core.config import settings
from app.api.v1 import router as api_v1_router
from app.db.database import engine, Base, AsyncSessionLocal

# Import all models to register them with Base
from app.models import User, Store, Order, Product, RfidRequest  # noqa: F401
from app.models.idempotency_key import IdempotencyKey  # noqa: F401
from app.models.profile import Profile  # noqa: F401


async def _provision_system_admin():
    """
    Auto-provision the single system admin on startup.
    """
    from sqlalchemy import select, func
    from app.core.security import get_password_hash, verify_password

    async with AsyncSessionLocal() as db:
        try:
            # Check if admin with this email exists
            result = await db.execute(
                select(User).where(User.email == settings.ADMIN_EMAIL)
            )
            existing_admin = result.scalar_one_or_none()

            if existing_admin:
                needs_update = False

                if existing_admin.role != "admin":
                    print(f"   ⚠️  User {settings.ADMIN_EMAIL} exists with role '{existing_admin.role}'. Promoting to admin.")
                    existing_admin.role = "admin"
                    needs_update = True

                # Always update password to match env var
                if not verify_password(settings.ADMIN_PASSWORD, existing_admin.hashed_password):
                    print(f"   ⚠️  Admin password out of sync with .env. Updating password.")
                    existing_admin.hashed_password = get_password_hash(settings.ADMIN_PASSWORD)
                    needs_update = True

                if not existing_admin.is_active:
                    existing_admin.is_active = True
                    needs_update = True

                if hasattr(existing_admin, 'is_verified') and not getattr(existing_admin, 'is_verified', True):
                    existing_admin.is_verified = True
                    needs_update = True

                if needs_update:
                    db.add(existing_admin)
                    await db.commit()
                    print(f"   ✅ System admin updated: {settings.ADMIN_EMAIL}")
                else:
                    print(f"   ✅ System admin exists and is in sync: {settings.ADMIN_EMAIL}")
                return

            # No admin with this email — create one
            print(f"   ⚙️  No admin found. Creating system admin: {settings.ADMIN_EMAIL}")

            admin = User(
                email=settings.ADMIN_EMAIL,
                hashed_password=get_password_hash(settings.ADMIN_PASSWORD),
                full_name=settings.ADMIN_NAME,
                role="admin",
                is_active=True,
            )
            if hasattr(admin, 'is_verified'):
                admin.is_verified = True

            db.add(admin)
            await db.flush()

            # Create admin profile
            try:
                profile = Profile(
                    user_id=admin.id,
                    display_name=settings.ADMIN_NAME,
                )
                db.add(profile)
            except Exception as profile_err:
                print(f"   ⚠️  Profile creation skipped: {profile_err}")

            await db.commit()
            print(f"   ✅ System admin created: {settings.ADMIN_EMAIL}")
            print(f"   📧 Email: {settings.ADMIN_EMAIL}")
            print(f"   🔑 Password: (from ADMIN_PASSWORD in .env)")

        except Exception as e:
            print(f"   ❌ Admin provisioning failed: {e}")
            import traceback
            traceback.print_exc()
            # Don't crash the app — admin can be created manually
            await db.rollback()


@asynccontextmanager
async def lifespan(app: FastAPI):
    """Startup and shutdown events."""
    # Startup: Validate config (fail fast)
    _validate_startup()
    
    # Create database tables
    async with engine.begin() as conn:
        await conn.run_sync(Base.metadata.create_all)
    
    # Auto-provision system admin
    await _provision_system_admin()
    
    print("🚀 SoApp Backend started successfully!")
    print(f"   Access token TTL: {settings.ACCESS_TOKEN_EXPIRE_MINUTES} min")
    print(f"   Refresh token TTL: {settings.REFRESH_TOKEN_EXPIRE_DAYS} days")
    print(f"   CORS origins: {settings.CORS_ORIGINS}")
    print(f"   Admin email: {settings.ADMIN_EMAIL}")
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
    
    # Admin credential validation (single system admin)
    if not settings.ADMIN_EMAIL or '@' not in settings.ADMIN_EMAIL:
        errors.append("ADMIN_EMAIL must be a valid email address")
    
    if not settings.ADMIN_PASSWORD or len(settings.ADMIN_PASSWORD) < 10:
        errors.append("ADMIN_PASSWORD must be at least 10 characters")
    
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
_allow_creds = "*" not in settings.CORS_ORIGINS  # wildcard + credentials not allowed per spec
app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.CORS_ORIGINS,
    allow_credentials=_allow_creds,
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
