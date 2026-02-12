"""
Store model - physical retail store locations.
"""

from sqlalchemy import Column, String, Text, Float, Boolean, DateTime, JSON
from datetime import datetime
import uuid

from app.db.database import Base


class Store(Base):
    """Physical retail store location."""
    
    __tablename__ = "stores"
    
    id = Column(String, primary_key=True, default=lambda: str(uuid.uuid4()))
    
    # Owner
    owner_id = Column(String, index=True, nullable=True) # Start nullable for migration
    
    # Basic Info
    name = Column(String(200), nullable=False)
    code = Column(String(20), unique=True, index=True)  # e.g., "NYC-001"
    description = Column(Text, nullable=True)
    
    # Location
    address = Column(String(500), nullable=True)
    city = Column(String(100), nullable=True, index=True)
    state = Column(String(100), nullable=True)
    country = Column(String(100), default="USA")
    zip_code = Column(String(20), nullable=True)
    latitude = Column(Float, nullable=True)
    longitude = Column(Float, nullable=True)
    
    # Contact
    phone = Column(String(20), nullable=True)
    email = Column(String(200), nullable=True)
    
    # Operating Hours (JSON format)
    # Example: {"monday": {"open": "09:00", "close": "21:00"}, "sunday": "closed"}
    hours = Column(JSON, default=dict)
    
    # Status
    is_active = Column(Boolean, default=True)
    status = Column(String(20), default="pending")  # pending, approved, rejected, blocked
    is_featured = Column(Boolean, default=False)
    
    # Media
    image_url = Column(String(500), nullable=True)
    logo_url = Column(String(500), nullable=True)
    
    # Timestamps
    created_at = Column(DateTime, default=datetime.utcnow)
    updated_at = Column(DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)
    
    def __repr__(self):
        return f"<Store {self.name}>"
