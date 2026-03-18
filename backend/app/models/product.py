"""
Product model for retail m-commerce.
Products have NFC/RFID tags for in-store scanning.
"""

from sqlalchemy import Column, String, Float, Integer, DateTime, Text, Boolean, ForeignKey
from sqlalchemy.orm import relationship
from datetime import datetime
import uuid

from app.db.database import Base


class Product(Base):
    """Product model for retail items."""
    
    __tablename__ = "products"
    
    id = Column(String, primary_key=True, default=lambda: str(uuid.uuid4()))
    
    # Product identification
    name = Column(String(200), nullable=False)
    description = Column(Text, nullable=True)
    sku = Column(String(50), unique=True, index=True, nullable=False)  # Stock Keeping Unit
    
    # NFC/RFID tag for scanning
    nfc_tag_id = Column(String(100), unique=True, index=True, nullable=True)
    barcode = Column(String(50), unique=True, index=True, nullable=True)
    
    # Pricing
    price = Column(Float, nullable=False)
    discount_price = Column(Float, nullable=True)
    
    # Inventory
    stock_quantity = Column(Integer, default=0)
    category = Column(String(100), nullable=True, index=True)
    
    # Media
    image_url = Column(String(500), nullable=True)
    
    # Store info (for multi-store support)
    store_id = Column(String, ForeignKey("stores.id"), nullable=True, index=True)
    store = relationship("Store")
    
    # Status
    is_active = Column(Boolean, default=True)
    
    # Timestamps
    created_at = Column(DateTime, default=datetime.utcnow)
    updated_at = Column(DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)
    
    def __repr__(self):
        return f"<Product {self.name} - ${self.price}>"
