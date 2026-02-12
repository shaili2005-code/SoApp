"""
NFC/RFID Tag model for storing tag associations.
"""

from sqlalchemy import Column, String, Boolean, DateTime, ForeignKey, Enum
from sqlalchemy.orm import relationship
from datetime import datetime
import uuid
import enum

from app.db.database import Base


class TagType(str, enum.Enum):
    """Types of NFC/RFID tags."""
    NFC = "nfc"
    RFID = "rfid"
    QR = "qr"  # QR codes can also be supported


class TagStatus(str, enum.Enum):
    """Tag status."""
    AVAILABLE = "available" # Was ACTIVE
    RESERVED = "reserved"   # In cart/checkout
    SOLD = "sold"           # Purchased
    INACTIVE = "inactive"
    LOST = "lost"


class NFCTag(Base):
    """NFC/RFID Tag model."""
    
    __tablename__ = "nfc_tags"
    
    id = Column(String, primary_key=True, default=lambda: str(uuid.uuid4()))
    
    # Tag identification
    tag_uid = Column(String, unique=True, index=True, nullable=False)
    tag_type = Column(Enum(TagType), default=TagType.NFC)
    
    # Optional: readable name for the tag
    name = Column(String, nullable=True)  # e.g., "My Business Card", "Work Badge"
    
    # Status
    status = Column(Enum(TagStatus), default=TagStatus.AVAILABLE)
    
    # Scan tracking
    scan_count = Column(String, default="0")  # Number of times scanned
    last_scanned_at = Column(DateTime, nullable=True)
    last_scanned_location = Column(String, nullable=True)  # Optional: GPS coordinates
    
    # Ownership
    owner_id = Column(String, ForeignKey("users.id"), nullable=False)
    
    # Timestamps
    created_at = Column(DateTime, default=datetime.utcnow)
    updated_at = Column(DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)
    
    # Relationships
    owner = relationship("User", back_populates="nfc_tags")
    
    def __repr__(self):
        return f"<NFCTag {self.tag_uid}>"
    
    def increment_scan_count(self):
        """Increment the scan count."""
        self.scan_count = str(int(self.scan_count) + 1)
        self.last_scanned_at = datetime.utcnow()
