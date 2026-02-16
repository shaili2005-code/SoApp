"""
Idempotency Key model - prevents duplicate checkout transactions.
"""

from sqlalchemy import Column, String, DateTime, Text
from datetime import datetime
import uuid

from app.db.database import Base


class IdempotencyKey(Base):
    """Stores idempotency keys to prevent duplicate transactions."""

    __tablename__ = "idempotency_keys"

    id = Column(String, primary_key=True, default=lambda: str(uuid.uuid4()))

    # The client-provided idempotency key
    key = Column(String(100), unique=True, index=True, nullable=False)

    # The user who made the request
    user_id = Column(String, nullable=False, index=True)

    # The order created for this key
    order_id = Column(String, nullable=True)

    # Cached response (JSON string)
    response_body = Column(Text, nullable=True)
    response_status = Column(String(10), default="200")

    # Timestamps
    created_at = Column(DateTime, default=datetime.utcnow)
