"""
RFID Tag model - maps physical RFID UIDs to product SKUs.
Each tag represents one physical product unit in the store.
"""

from sqlalchemy import Column, String, DateTime, ForeignKey
from datetime import datetime
import uuid

from app.db.database import Base


class RfidTag(Base):
    """RFID tag mapped to a specific product unit."""

    __tablename__ = "rfid_tags"

    id = Column(String, primary_key=True, default=lambda: str(uuid.uuid4()))

    # Physical tag UID — unique per tag
    tag_uid = Column(String(50), unique=True, index=True, nullable=False)

    # Product mapping
    product_id = Column(String, ForeignKey("products.id"), nullable=False, index=True)
    sku = Column(String(50), nullable=False, index=True)  # Denormalized for fast lookup

    # Store ownership
    store_id = Column(String, ForeignKey("stores.id"), nullable=False, index=True)

    status = Column(String(20), default="active", index=True, nullable=False)

    # Order linkage (set when tag is sold at checkout)
    order_id = Column(String, ForeignKey("orders.id"), nullable=True)

    # Timestamps
    created_at = Column(DateTime, default=datetime.utcnow)
    updated_at = Column(DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)

    def __repr__(self):
        return f"<RfidTag {self.tag_uid} -> {self.sku} ({self.status})>"
