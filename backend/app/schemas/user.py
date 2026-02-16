"""
Pydantic schemas for User-related requests and responses.
"""

from pydantic import BaseModel, EmailStr, Field
from typing import Optional
from datetime import datetime


# ===================
# AUTH SCHEMAS
# ===================

class UserCreate(BaseModel):
    """Schema for user registration."""
    email: EmailStr
    password: str = Field(..., min_length=6, max_length=100)
    full_name: Optional[str] = None
    phone: Optional[str] = None
    role: str = "customer"
    # Store registration fields (only used when role="store")
    store_name: Optional[str] = None
    store_address: Optional[str] = None
    store_category: Optional[str] = "retail"
    store_city: Optional[str] = None
    store_state: Optional[str] = None
    store_zip: Optional[str] = None


class UserLogin(BaseModel):
    """Schema for user login."""
    email: EmailStr
    password: str


class Token(BaseModel):
    """JWT token response with access + refresh tokens."""
    access_token: str
    refresh_token: str
    token_type: str = "bearer"
    expires_in: int = 3600  # seconds (1 hour)


class RefreshTokenRequest(BaseModel):
    """Request body for token refresh."""
    refresh_token: str


class TokenPayload(BaseModel):
    """JWT token payload."""
    sub: str  # user_id
    exp: datetime


# ===================
# USER SCHEMAS
# ===================

class UserBase(BaseModel):
    """Base user schema."""
    email: EmailStr
    full_name: Optional[str] = None
    phone: Optional[str] = None
    avatar_url: Optional[str] = None


class UserResponse(UserBase):
    """User response (public info)."""
    id: str
    is_active: bool
    is_verified: bool
    role: str
    created_at: datetime
    
    class Config:
        from_attributes = True


class UserUpdate(BaseModel):
    """Schema for updating user info."""
    full_name: Optional[str] = None
    phone: Optional[str] = None
    avatar_url: Optional[str] = None
