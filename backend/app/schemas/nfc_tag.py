"""
Pydantic schemas for NFC Tag operations.
"""

from pydantic import BaseModel, Field
from typing import Optional
from datetime import datetime
from enum import Enum


class TagType(str, Enum):
    NFC = "nfc"
    RFID = "rfid"
    QR = "qr"


class TagStatus(str, Enum):
    ACTIVE = "active"
    INACTIVE = "inactive"
    LOST = "lost"


# ===================
# NFC TAG SCHEMAS
# ===================

class NFCTagCreate(BaseModel):
    """Schema for registering a new NFC tag."""
    tag_uid: str = Field(..., min_length=4, description="Unique identifier from the NFC tag")
    name: Optional[str] = Field(None, max_length=100, description="Friendly name for the tag")
    tag_type: TagType = TagType.NFC


class NFCTagUpdate(BaseModel):
    """Schema for updating NFC tag info."""
    name: Optional[str] = None
    status: Optional[TagStatus] = None


class NFCTagResponse(BaseModel):
    """NFC tag response."""
    id: str
    tag_uid: str
    tag_type: TagType
    name: Optional[str]
    status: TagStatus
    scan_count: str
    last_scanned_at: Optional[datetime]
    owner_id: str
    created_at: datetime
    
    class Config:
        from_attributes = True


class NFCTagScan(BaseModel):
    """Schema for scanning an NFC tag (getting profile by tag UID)."""
    tag_uid: str
    location: Optional[str] = None  # Optional GPS coordinates
