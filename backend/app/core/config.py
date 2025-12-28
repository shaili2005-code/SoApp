"""
Application configuration using Pydantic Settings.
Configured for Supabase PostgreSQL.
"""

from pydantic_settings import BaseSettings
from typing import List
from functools import lru_cache


class Settings(BaseSettings):
    """Application settings loaded from environment variables."""
    
    # App Info
    APP_NAME: str = "SoApp"
    DEBUG: bool = True
    
    # ===================
    # SUPABASE CONFIG (Required - set in .env)
    # ===================
    SUPABASE_URL: str
    SUPABASE_KEY: str
    SUPABASE_SERVICE_KEY: str
    
    # PostgreSQL via Supabase
    DATABASE_URL: str
    
    # ===================
    # JWT Authentication (Required - set in .env)
    # ===================
    SECRET_KEY: str
    ALGORITHM: str = "HS256"
    ACCESS_TOKEN_EXPIRE_MINUTES: int = 60 * 24 * 7  # 7 days
    
    # ===================
    # CORS
    # ===================
    CORS_ORIGINS: List[str] = [
        "http://localhost:3000",
        "http://localhost:8080",
        "http://127.0.0.1:3000",
        "http://127.0.0.1:8080",
        # Flutter web uses dynamic ports in dev mode
        "http://localhost:5000",
        "http://localhost:*",
        "http://127.0.0.1:*",
        "*",  # Allow all origins in development
    ]
    
    # ===================
    # NFC/RFID Settings
    # ===================
    NFC_TAG_PREFIX: str = "SOAPP_"
    MAX_PROFILES_PER_TAG: int = 1
    
    class Config:
        env_file = ".env"
        case_sensitive = True


@lru_cache()
def get_settings() -> Settings:
    """Cached settings instance."""
    return Settings()


settings = get_settings()
