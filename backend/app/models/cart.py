"""
Cart and CartItem models for shopping cart functionality.
"""

from sqlalchemy import Column, String, Integer, DateTime, ForeignKey, Float
from sqlalchemy.orm import relationship
from datetime import datetime
import uuid

from app.db.database import Base


class CartItem(Base):
    """Individual item in a shopping cart."""
    
    __tablename__ = "cart_items"
    
    id = Column(String, primary_key=True, default=lambda: str(uuid.uuid4()))
    
    # Foreign keys
    user_id = Column(String, ForeignKey("users.id"), nullable=False, index=True)
    product_id = Column(String, ForeignKey("products.id"), nullable=False)
    nfc_tag_uid = Column(String, nullable=True) # Specific physical item
    
    # Quantity
    quantity = Column(Integer, default=1, nullable=False)
    
    # Price at time of adding (in case product price changes)
    unit_price = Column(Float, nullable=False)
    
    # Timestamps
    added_at = Column(DateTime, default=datetime.utcnow)
    updated_at = Column(DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)
    
    # Relationships
    product = relationship("Product", lazy="joined")
    
    @property
    def subtotal(self):
        """Calculate subtotal for this cart item."""
        return self.quantity * self.unit_price
    
    def __repr__(self):
        return f"<CartItem {self.product_id} x{self.quantity}>"
