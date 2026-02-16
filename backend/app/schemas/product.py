"""
Product schemas for API request/response models.
"""

from pydantic import BaseModel, Field
from typing import Optional
from datetime import datetime
from app.schemas.store import StoreListItem


class ProductBase(BaseModel):
    """Base product schema."""
    name: str = Field(..., min_length=1, max_length=200)
    description: Optional[str] = None
    sku: str = Field(..., min_length=1, max_length=50)
    price: float = Field(..., gt=0)
    discount_price: Optional[float] = None
    category: Optional[str] = None
    image_url: Optional[str] = None
    stock_quantity: int = Field(default=0, ge=0)


class ProductCreate(ProductBase):
    """Schema for creating a product."""
    nfc_tag_id: Optional[str] = None
    barcode: Optional[str] = None
    store_id: Optional[str] = None


class ProductUpdate(BaseModel):
    """Schema for updating a product."""
    name: Optional[str] = None
    description: Optional[str] = None
    price: Optional[float] = None
    discount_price: Optional[float] = None
    category: Optional[str] = None
    image_url: Optional[str] = None
    stock_quantity: Optional[int] = None
    is_active: Optional[bool] = None


class ProductResponse(ProductBase):
    """Schema for product response."""
    id: str
    nfc_tag_id: Optional[str] = None
    barcode: Optional[str] = None
    store_id: Optional[str] = None
    store: Optional[StoreListItem] = None
    is_active: bool
    created_at: datetime
    updated_at: datetime
    
    class Config:
        from_attributes = True


class ProductScan(BaseModel):
    """Schema for scanning a product by NFC or barcode."""
    tag_id: Optional[str] = None  # NFC tag ID
    barcode: Optional[str] = None  # Barcode
    
    class Config:
        # At least one field must be provided - validated in endpoint
        pass


class ProductPublic(BaseModel):
    """Public product info (for cart/checkout display)."""
    id: str
    name: str
    price: float
    discount_price: Optional[float] = None
    image_url: Optional[str] = None
    category: Optional[str] = None
    store_id: Optional[str] = None
    
    class Config:
        from_attributes = True
