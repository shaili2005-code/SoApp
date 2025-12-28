"""
Pydantic schemas for Profile operations.
"""

from pydantic import BaseModel, Field, HttpUrl
from typing import Optional, Dict, Any
from datetime import datetime


# ===================
# PROFILE SCHEMAS
# ===================

class SocialLinks(BaseModel):
    """Social media links."""
    twitter: Optional[str] = None
    linkedin: Optional[str] = None
    github: Optional[str] = None
    instagram: Optional[str] = None
    facebook: Optional[str] = None
    youtube: Optional[str] = None
    tiktok: Optional[str] = None
    website: Optional[str] = None


class ProfileCreate(BaseModel):
    """Schema for creating a user profile."""
    display_name: str = Field(..., min_length=1, max_length=100)
    headline: Optional[str] = Field(None, max_length=200)
    bio: Optional[str] = Field(None, max_length=1000)
    
    # Contact
    public_email: Optional[str] = None
    public_phone: Optional[str] = None
    website: Optional[str] = None
    
    # Social
    social_links: Optional[Dict[str, str]] = {}
    
    # Professional
    company: Optional[str] = None
    position: Optional[str] = None
    location: Optional[str] = None
    
    # Customization
    theme: str = "dark"
    accent_color: str = "#8B5CF6"


class ProfileUpdate(BaseModel):
    """Schema for updating profile."""
    display_name: Optional[str] = None
    headline: Optional[str] = None
    bio: Optional[str] = None
    avatar_url: Optional[str] = None
    cover_image_url: Optional[str] = None
    public_email: Optional[str] = None
    public_phone: Optional[str] = None
    website: Optional[str] = None
    social_links: Optional[Dict[str, str]] = None
    company: Optional[str] = None
    position: Optional[str] = None
    location: Optional[str] = None
    custom_fields: Optional[Dict[str, Any]] = None
    theme: Optional[str] = None
    accent_color: Optional[str] = None


class ProfileResponse(BaseModel):
    """Profile response (shown on NFC scan)."""
    id: str
    display_name: str
    headline: Optional[str]
    bio: Optional[str]
    avatar_url: Optional[str]
    cover_image_url: Optional[str]
    public_email: Optional[str]
    public_phone: Optional[str]
    website: Optional[str]
    social_links: Dict[str, str]
    company: Optional[str]
    position: Optional[str]
    location: Optional[str]
    custom_fields: Dict[str, Any]
    theme: str
    accent_color: str
    created_at: datetime
    updated_at: datetime
    
    class Config:
        from_attributes = True


class ProfilePublic(BaseModel):
    """Public profile view (for scanned cards - no sensitive data)."""
    display_name: str
    headline: Optional[str]
    bio: Optional[str]
    avatar_url: Optional[str]
    public_email: Optional[str]
    website: Optional[str]
    social_links: Dict[str, str]
    company: Optional[str]
    position: Optional[str]
    location: Optional[str]
    theme: str
    accent_color: str
    
    class Config:
        from_attributes = True
