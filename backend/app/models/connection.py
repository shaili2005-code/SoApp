"""
Connection model - tracks when users connect via NFC scans.
"""

from sqlalchemy import Column, String, DateTime, ForeignKey, Text
from datetime import datetime
import uuid

from app.db.database import Base


class Connection(Base):
    """Connection between users made via NFC scan."""
    
    __tablename__ = "connections"
    
    id = Column(String, primary_key=True, default=lambda: str(uuid.uuid4()))
    
    # Who scanned whom
    scanner_id = Column(String, ForeignKey("users.id"), nullable=False)  # Person who scanned
    scanned_id = Column(String, ForeignKey("users.id"), nullable=False)  # Person whose tag was scanned
    
    # Scan details
    scanned_tag_id = Column(String, ForeignKey("nfc_tags.id"), nullable=True)
    scan_location = Column(String, nullable=True)  # Optional GPS
    
    # Notes (scanner can add notes about the connection)
    notes = Column(Text, nullable=True)
    
    # Timestamps
    connected_at = Column(DateTime, default=datetime.utcnow)
    
    def __repr__(self):
        return f"<Connection {self.scanner_id} -> {self.scanned_id}>"
