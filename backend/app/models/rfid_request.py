"""
RFID Request model - stores RFID tag requests from store managers.
"""

from sqlalchemy import Column, String, Text, Integer, Boolean, DateTime, ForeignKey
from sqlalchemy.orm import relationship
from datetime import datetime
import uuid

from app.db.database import Base


class RfidRequest(Base):
    """RFID tag request from a store manager."""
    
    __tablename__ = "rfid_requests"
    
    id = Column(String, primary_key=True, default=lambda: str(uuid.uuid4()))
    
    # Store info
    store_id = Column(String, ForeignKey("stores.id"), nullable=False, index=True)
    store_name = Column(String(200), nullable=False)  # Denormalized for quick access
    manager_name = Column(String(200), nullable=False)
    
    # Request details
    tag_count = Column(Integer, nullable=False, default=1)
    purpose = Column(Text, nullable=True)
    priority = Column(String(20), default="Medium")  # Low, Medium, High
    
    # Status
    status = Column(String(20), default="pending", index=True)  # pending, approved, rejected
    admin_notes = Column(Text, nullable=True)
    
    # Dates
    request_date = Column(String(20), nullable=True)  # Display format
    expected_delivery = Column(String(20), nullable=True)
    
    # Timestamps
    created_at = Column(DateTime, default=datetime.utcnow)
    updated_at = Column(DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)
    
    def __repr__(self):
        return f"<RfidRequest {self.store_name} - {self.tag_count} tags>"
    
    def to_dict(self):
        """Convert to dictionary for API response."""
        return {
            "id": self.id,
            "store_id": self.store_id,
            "store_name": self.store_name,
            "manager_name": self.manager_name,
            "tag_count": self.tag_count,
            "purpose": self.purpose,
            "priority": self.priority,
            "status": self.status,
            "admin_notes": self.admin_notes or "",
            "request_date": self.request_date or "",
            "expected_delivery": self.expected_delivery or "",
            "created_at": self.created_at.isoformat() if self.created_at else "",
        }
