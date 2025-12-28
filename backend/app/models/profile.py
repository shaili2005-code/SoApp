"""
User Profile model - the digital business card/portfolio shown on scan.
"""

from sqlalchemy import Column, String, Text, DateTime, ForeignKey, JSON
from sqlalchemy.orm import relationship
from datetime import datetime
import uuid

from app.db.database import Base


class Profile(Base):
    """User profile - displayed when NFC tag is scanned."""
    
    __tablename__ = "profiles"
    
    id = Column(String, primary_key=True, default=lambda: str(uuid.uuid4()))
    
    # Basic Info
    display_name = Column(String, nullable=False)
    headline = Column(String, nullable=True)  # e.g., "Software Engineer at Google"
    bio = Column(Text, nullable=True)
    avatar_url = Column(String, nullable=True)
    cover_image_url = Column(String, nullable=True)
    
    # Contact Info (made public on scan)
    public_email = Column(String, nullable=True)
    public_phone = Column(String, nullable=True)
    website = Column(String, nullable=True)
    
    # Social Links - stored as JSON
    # Example: {"twitter": "handle", "linkedin": "url", "github": "url"}
    social_links = Column(JSON, default=dict)
    
    # Professional Info
    company = Column(String, nullable=True)
    position = Column(String, nullable=True)
    location = Column(String, nullable=True)
    
    # Custom fields - flexible JSON storage
    # Example: {"skills": ["Python", "Flutter"], "interests": ["NFC", "IoT"]}
    custom_fields = Column(JSON, default=dict)
    
    # Theme/Styling preferences
    theme = Column(String, default="dark")  # dark, light, custom
    accent_color = Column(String, default="#8B5CF6")  # Purple default
    
    # Owner
    user_id = Column(String, ForeignKey("users.id"), unique=True, nullable=False)
    
    # Timestamps
    created_at = Column(DateTime, default=datetime.utcnow)
    updated_at = Column(DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)
    
    # Relationships
    user = relationship("User", back_populates="profile")
    
    def __repr__(self):
        return f"<Profile {self.display_name}>"
