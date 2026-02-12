"""
Cart schemas for API request/response models.
"""

from pydantic import BaseModel, Field
from typing import Optional, List
from datetime import datetime
from .product import ProductPublic


class CartItemBase(BaseModel):
    """Base cart item schema."""
    product_id: str
    quantity: int = Field(default=1, ge=1)


class CartItemAdd(CartItemBase):
    """Schema for adding item to cart."""
    pass


class CartItemUpdate(BaseModel):
    """Schema for updating cart item quantity."""
    quantity: int = Field(..., ge=1)


class CartItemResponse(BaseModel):
    """Schema for cart item response."""
    id: str
    product_id: str
    nfc_tag_uid: Optional[str] = None
    quantity: int
    unit_price: float
    subtotal: float
    added_at: datetime
    product: ProductPublic
    
    class Config:
        from_attributes = True


class CartResponse(BaseModel):
    """Schema for full cart response."""
    items: List[CartItemResponse]
    item_count: int
    subtotal: float
    tax_amount: float
    total: float


class AddToCartRequest(BaseModel):
    """Request to add product to cart (can use ID, NFC tag, or barcode)."""
    product_id: Optional[str] = None
    nfc_tag_id: Optional[str] = None
    barcode: Optional[str] = None
    quantity: int = Field(default=1, ge=1)
