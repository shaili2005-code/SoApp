"""
Order schemas for API request/response models.
"""

from pydantic import BaseModel, Field
from typing import Optional, List
from datetime import datetime


class OrderItemResponse(BaseModel):
    """Schema for order item response."""
    id: str
    product_id: str
    product_name: str
    product_sku: str
    product_image_url: Optional[str] = None
    quantity: int
    unit_price: float
    subtotal: float
    
    class Config:
        from_attributes = True


class OrderResponse(BaseModel):
    """Schema for order response."""
    id: str
    order_number: str
    store_name: Optional[str] = None
    subtotal: float
    tax_amount: float
    discount_amount: float
    total_amount: float
    payment_method: Optional[str] = None
    payment_status: str
    status: str
    created_at: datetime
    completed_at: Optional[datetime] = None
    items: List[OrderItemResponse]
    
    class Config:
        from_attributes = True


class OrderSummary(BaseModel):
    """Brief order summary for list view."""
    id: str
    order_number: str
    store_name: Optional[str] = None
    total_amount: float
    item_count: int
    status: str
    created_at: datetime
    
    class Config:
        from_attributes = True


class OrderUser(BaseModel):
    """Simplified user info for order list."""
    id: str
    full_name: Optional[str] = None
    email: str
    
    class Config:
        from_attributes = True


class OrderAdminResponse(OrderResponse):
    """Extended order response for admin view."""
    user: Optional[OrderUser] = None


class CheckoutRequest(BaseModel):
    """Request to checkout cart."""
    payment_method: str = Field(..., pattern="^(card|apple_pay|google_pay|wallet)$")
    store_id: Optional[str] = None
    store_name: Optional[str] = None
    notes: Optional[str] = None


class CheckoutResponse(BaseModel):
    """Response after successful checkout."""
    success: bool
    message: str
    order: OrderResponse
