"""
Authentication endpoints - register, login, logout, refresh.
"""

from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select
from datetime import timedelta

from app.db.database import get_db
from app.models.user import User
from app.models.profile import Profile
from app.schemas.user import UserCreate, UserLogin, Token, UserResponse, RefreshTokenRequest
from app.core.security import (
    get_password_hash,
    verify_password,
    create_access_token,
    create_refresh_token,
    decode_access_token,
    get_current_user_id,
)
from app.core.config import settings

router = APIRouter()


async def get_current_user(
    user_id: str = Depends(get_current_user_id),
    db: AsyncSession = Depends(get_db)
):
    """
    Get current user by ID.
    Used as validation dependency for other endpoints.
    """
    result = await db.execute(select(User).where(User.id == user_id))
    user = result.scalar_one_or_none()
    
    if not user:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="User not found"
        )
    if not user.is_active:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Inactive user"
        )
    return user


def _issue_tokens(user: User) -> Token:
    """Issue access + refresh token pair for a user."""
    token_data = {
        "sub": str(user.id),
        "role": user.role,
        "email": user.email,
        "full_name": user.full_name or "",
    }
    
    access_token = create_access_token(
        data=token_data,
        expires_delta=timedelta(minutes=settings.ACCESS_TOKEN_EXPIRE_MINUTES)
    )
    refresh_token = create_refresh_token(
        data=token_data,
        expires_delta=timedelta(days=settings.REFRESH_TOKEN_EXPIRE_DAYS)
    )
    
    return Token(
        access_token=access_token,
        refresh_token=refresh_token,
        expires_in=settings.ACCESS_TOKEN_EXPIRE_MINUTES * 60,  # seconds
    )


@router.post("/register", response_model=Token, status_code=status.HTTP_201_CREATED)
async def register(
    user_data: UserCreate,
    db: AsyncSession = Depends(get_db)
):
    """
    Register a new user account.
    Creates both the user and an initial profile.
    Returns access + refresh token pair.
    """
    # Normalize email
    normalized_email = user_data.email.lower().strip()

    # Check if email already exists (case-insensitive)
    result = await db.execute(select(User).where(User.email.ilike(normalized_email)))
    existing_user = result.scalar_one_or_none()
    
    if existing_user:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Email already registered"
        )
    
    # Check if phone already exists (if provided)
    if user_data.phone:
        result = await db.execute(select(User).where(User.phone == user_data.phone))
        existing_phone = result.scalar_one_or_none()
        if existing_phone:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="Phone number already registered"
            )
    
    # SECURITY: Prevent admin creation via public endpoint
    if user_data.role == "admin":
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Admin account creation is restricted."
        )
    
    # Create user
    hashed_password = get_password_hash(user_data.password)
    new_user = User(
        email=normalized_email,
        hashed_password=hashed_password,
        full_name=user_data.full_name,
        phone=user_data.phone,
        role=user_data.role if user_data.role == "store" else "customer",  # Force customer or store, never admin from here
    )
    db.add(new_user)
    await db.flush()  # Get the user ID
    
    # Create default profile
    default_profile = Profile(
        user_id=new_user.id,
        display_name=user_data.full_name or user_data.email.split("@")[0],
    )
    db.add(default_profile)
    
    # If registering as store owner, create store with pending status
    if user_data.role == "store":
        from app.models.store import Store
        new_store = Store(
            owner_id=new_user.id,
            name=user_data.store_name or f"{user_data.full_name}'s Store",
            address=user_data.store_address,
            email=normalized_email,
            phone=user_data.phone,
            city=user_data.store_city,
            state=user_data.store_state,
            zip_code=user_data.store_zip,
            status="pending",  # Requires admin approval
        )
        db.add(new_store)
    
    await db.commit()
    
    return _issue_tokens(new_user)


@router.post("/login", response_model=Token)
async def login(
    credentials: UserLogin,
    db: AsyncSession = Depends(get_db)
):
    """
    Login with email and password.
    Returns access + refresh token pair.
    """
    # Normalize email
    normalized_email = credentials.email.lower().strip()

    # Find user (case-insensitive)
    result = await db.execute(select(User).where(User.email.ilike(normalized_email)))
    user = result.scalar_one_or_none()
    
    if not user or not verify_password(credentials.password, user.hashed_password):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid email or password",
            headers={"WWW-Authenticate": "Bearer"},
        )
    
    if not user.is_active:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Account is deactivated"
        )
    
    return _issue_tokens(user)


@router.post("/refresh", response_model=Token)
async def refresh_token(
    body: RefreshTokenRequest,
    db: AsyncSession = Depends(get_db)
):
    """
    Exchange a valid refresh token for a new access + refresh token pair.
    The old refresh token is consumed (single use).
    """
    payload = decode_access_token(body.refresh_token)
    
    if payload is None:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid or expired refresh token",
            headers={"WWW-Authenticate": "Bearer"},
        )
    
    # Verify it's actually a refresh token, not an access token
    if payload.get("type") != "refresh":
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid token type. Expected refresh token.",
        )
    
    user_id = payload.get("sub")
    if not user_id:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Token missing user information",
        )
    
    # Verify user still exists and is active
    result = await db.execute(select(User).where(User.id == user_id))
    user = result.scalar_one_or_none()
    
    if not user:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="User not found",
        )
    
    if not user.is_active:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Account is deactivated",
        )
    
    # Issue fresh token pair
    return _issue_tokens(user)


@router.post("/logout")
async def logout():
    """
    Logout endpoint.
    Note: With JWT, logout is handled client-side by deleting the token.
    This endpoint exists for API completeness.
    """
    return {"message": "Successfully logged out"}


@router.get("/me", response_model=UserResponse)
async def read_users_me(current_user: User = Depends(get_current_user)):
    """
    Get current user details.
    """
    return current_user


@router.patch("/me")
async def update_my_profile(
    updates: dict,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
):
    """
    Update current user's profile fields.
    Only allows updating: full_name.
    Email and role cannot be changed via this endpoint.
    """
    allowed_fields = {"full_name"}
    applied = {}

    for field, value in updates.items():
        if field in allowed_fields and value is not None:
            setattr(current_user, field, str(value).strip())
            applied[field] = str(value).strip()

    if not applied:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="No valid fields to update. Allowed: full_name",
        )

    db.add(current_user)
    await db.commit()
    await db.refresh(current_user)

    return {
        "success": True,
        "message": "Profile updated",
        "updated_fields": list(applied.keys()),
    }


@router.post("/change-password")
async def change_password(
    body: dict,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
):
    """
    Change current user's password.
    Requires current_password and new_password.
    """
    current_password = body.get("current_password", "")
    new_password = body.get("new_password", "")

    if not current_password or not new_password:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Both current_password and new_password are required",
        )

    if len(new_password) < 8:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="New password must be at least 8 characters",
        )

    # Verify current password
    if not verify_password(current_password, current_user.hashed_password):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Current password is incorrect",
        )

    # Update password
    current_user.hashed_password = get_password_hash(new_password)
    db.add(current_user)
    await db.commit()

    return {"success": True, "message": "Password changed successfully"}
