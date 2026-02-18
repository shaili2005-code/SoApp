"""
User model for authentication and profile ownership.
"""

from sqlalchemy import Column, String, Boolean, DateTime
from sqlalchemy.orm import relationship
from datetime import datetime
import uuid

from app.db.database import Base


class User(Base):
    """User account model."""
    
    __tablename__ = "users"
    
    id = Column(String, primary_key=True, default=lambda: str(uuid.uuid4()))
    email = Column(String, unique=True, index=True, nullable=False)
    phone = Column(String, unique=True, index=True, nullable=True)
    hashed_password = Column(String, nullable=False)
    role = Column(String, default="customer", nullable=False) # admin, store, customer
    
    # Profile info
    full_name = Column(String, nullable=True)
    avatar_url = Column(String, nullable=True)
    
    # Store Link (for store_owner/employee)
    store_id = Column(String, nullable=True, index=True) # Intentionally loose coupling for now, or FK if needed
    
    # Store Context (Customer Check-In)
    current_store_id = Column(String, nullable=True, index=True)
    context_expires_at = Column(DateTime, nullable=True)
    
    # Status
    is_active = Column(Boolean, default=True)
    is_verified = Column(Boolean, default=False)
    
    # Context (Phase 6)
    # The fields below are already defined above under "Store Context (Customer Check-In)".
    # If new context fields are needed, they should be added here.
    # current_store_id = Column(String, nullable=True) # Linked Store ID
    # context_expires_at = Column(DateTime, nullable=True) # Expiry for check-in
    
    # Store Owner Relationship (if needed implicitly, or just use role)
    # stores = relationship("Store", back_populates="owner") 
    
    # Timestamps
    created_at = Column(DateTime, default=datetime.utcnow)
    updated_at = Column(DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)
    
    # Relationships
    nfc_tags = relationship("NFCTag", back_populates="owner", cascade="all, delete-orphan")
    profile = relationship("Profile", back_populates="user", uselist=False, cascade="all, delete-orphan")
    tickets = relationship("SupportTicket", back_populates="user", cascade="all, delete-orphan")
    orders = relationship("Order", back_populates="user")
    
    def __repr__(self):
        return f"<User {self.email}>"
