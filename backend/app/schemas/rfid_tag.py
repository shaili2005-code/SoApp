"""
RFID Tag schemas for request/response validation.
"""

from pydantic import BaseModel, Field
from typing import Optional, List
from datetime import datetime


# ── Registration ──────────────────────────────────────────────

class RfidTagRegister(BaseModel):
    """Register a single RFID tag to a product."""
    uid: str = Field(..., description="Physical RFID tag UID")
    sku: str = Field(..., description="Product SKU to map to")


class RfidTagBulkRegister(BaseModel):
    """Register multiple RFID tags at once."""
    tags: List[RfidTagRegister]


# ── Response ──────────────────────────────────────────────────

class RfidTagResponse(BaseModel):
    """RFID tag detail response."""
    id: str
    uid: str
    product_id: str
    sku: str
    store_id: str
    status: str
    product_name: Optional[str] = None
    created_at: Optional[datetime] = None

    class Config:
        from_attributes = True


class RfidTagListResponse(BaseModel):
    """Paginated list of RFID tags."""
    tags: List[RfidTagResponse]
    total: int


# ── Remap ─────────────────────────────────────────────────────

class RfidTagRemap(BaseModel):
    """Remap an RFID tag to a different SKU."""
    new_sku: str = Field(..., description="New product SKU to map to")


# ── Scan ──────────────────────────────────────────────────────

class RfidScanRequest(BaseModel):
    """Customer scans an RFID tag."""
    uid: str = Field(..., description="Scanned RFID tag UID")


class RfidScanResponse(BaseModel):
    """Response after scanning an RFID tag."""
    success: bool
    product_id: str
    product_name: str
    sku: str
    price: float
    discount_price: Optional[float] = None
    image_url: Optional[str] = None
    store_id: str
    store_name: Optional[str] = None
    message: str = "Product found"
