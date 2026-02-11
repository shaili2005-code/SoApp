"""
Pydantic schemas for Store operations.
"""

from pydantic import BaseModel, Field
from typing import Optional, Dict, Any
from datetime import datetime


class StoreBase(BaseModel):
    """Base store schema."""
    name: str = Field(..., min_length=1, max_length=200)
    code: Optional[str] = None
    description: Optional[str] = None
    address: Optional[str] = None
    city: Optional[str] = None
    state: Optional[str] = None
    country: str = "USA"
    zip_code: Optional[str] = None
    latitude: Optional[float] = None
    longitude: Optional[float] = None
    phone: Optional[str] = None
    email: Optional[str] = None
    hours: Optional[Dict[str, Any]] = {}
    image_url: Optional[str] = None
    logo_url: Optional[str] = None


class StoreCreate(StoreBase):
    """Schema for creating a store."""
    pass


class StoreResponse(StoreBase):
    """Store response schema."""
    id: str
    is_active: bool
    is_featured: bool
    created_at: datetime
    
    class Config:
        from_attributes = True


class StoreListItem(BaseModel):
    """Simplified store for list views."""
    id: str
    name: str
    code: Optional[str]
    description: Optional[str] = None
    address: Optional[str]
    city: Optional[str]
    phone: Optional[str] = None
    hours: Optional[Dict[str, Any]] = {}
    image_url: Optional[str]
    logo_url: Optional[str] = None
    is_featured: bool
    
    # Computed distance (for nearby stores)
    distance_km: Optional[float] = None
    
    class Config:
        from_attributes = True


class NearbyStoresRequest(BaseModel):
    """Request for nearby stores."""
    latitude: float
    longitude: float
    radius_km: float = 10.0  # Default 10km radius
