"""
Order and OrderItem models for completed transactions.
"""

from sqlalchemy import Column, String, Integer, DateTime, ForeignKey, Float, Text, Enum
from sqlalchemy.orm import relationship
from datetime import datetime
import uuid
import enum

from app.db.database import Base


class OrderStatus(str, enum.Enum):
    """Order status enumeration."""
    PENDING = "pending"
    ACCEPTED = "accepted"
    PROCESSING = "processing"
    COMPLETED = "completed"
    CANCELLED = "cancelled"
    REFUNDED = "refunded"


class PaymentMethod(str, enum.Enum):
    """Payment method enumeration."""
    CARD = "card"
    APPLE_PAY = "apple_pay"
    GOOGLE_PAY = "google_pay"
    WALLET = "wallet"


class Order(Base):
    """Order model for completed purchases."""
    
    __tablename__ = "orders"
    
    id = Column(String, primary_key=True, default=lambda: str(uuid.uuid4()))
    order_number = Column(String(20), unique=True, index=True, nullable=False)
    
    # Customer
    user_id = Column(String, ForeignKey("users.id"), nullable=False, index=True)
    
    # Store info
    store_id = Column(String, nullable=True)
    store_name = Column(String(200), nullable=True)
    
    # Totals
    subtotal = Column(Float, nullable=False)
    tax_amount = Column(Float, default=0.0)
    discount_amount = Column(Float, default=0.0)
    total_amount = Column(Float, nullable=False)
    
    # Payment
    payment_method = Column(String(50), nullable=True)
    payment_status = Column(String(20), default="pending")
    
    # Status
    status = Column(String(20), default=OrderStatus.PENDING)
    
    # Notes
    notes = Column(Text, nullable=True)
    
    # Timestamps
    created_at = Column(DateTime, default=datetime.utcnow)
    accepted_at = Column(DateTime, nullable=True)
    completed_at = Column(DateTime, nullable=True)
    
    # Relationships
    # Relationships
    items = relationship("OrderItem", back_populates="order", cascade="all, delete-orphan")
    user = relationship("User", back_populates="orders")
    
    def __repr__(self):
        return f"<Order {self.order_number} - ${self.total_amount}>"


class OrderItem(Base):
    """Individual item in an order."""
    
    __tablename__ = "order_items"
    
    id = Column(String, primary_key=True, default=lambda: str(uuid.uuid4()))
    
    # Foreign keys
    order_id = Column(String, ForeignKey("orders.id"), nullable=False, index=True)
    product_id = Column(String, ForeignKey("products.id"), nullable=False)
    
    # Product snapshot (in case product details change later)
    product_name = Column(String(200), nullable=False)
    product_sku = Column(String(50), nullable=False)
    product_image_url = Column(String(500), nullable=True)
    
    # Quantity and pricing
    quantity = Column(Integer, nullable=False)
    unit_price = Column(Float, nullable=False)
    subtotal = Column(Float, nullable=False)

    # RFID tag linkage (which physical tag was purchased)
    rfid_tag_uid = Column(String(50), nullable=True)
    
    # Relationships
    order = relationship("Order", back_populates="items")
    
    def __repr__(self):
        return f"<OrderItem {self.product_name} x{self.quantity}>"
