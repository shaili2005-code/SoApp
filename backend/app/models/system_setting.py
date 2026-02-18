"""
System Setting model for global configuration.
"""

from sqlalchemy import Column, String, DateTime, Text, Boolean
from sqlalchemy.sql import func
from app.db.database import Base
from datetime import datetime

class SystemSetting(Base):
    __tablename__ = "system_settings"

    key = Column(String(50), primary_key=True, index=True)
    value = Column(Text, nullable=False) # JSON string or raw value
    description = Column(String(200), nullable=True)
    is_public = Column(Boolean, default=False) # If true, exposed to public endpoints
    updated_at = Column(DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)

    def __repr__(self):
        return f"<SystemSetting {self.key}={self.value}>"
