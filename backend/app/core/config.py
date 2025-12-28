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
    # SUPABASE CONFIG
    # ===================
    SUPABASE_URL: str = "https://your-project.supabase.co"
    SUPABASE_KEY: str = "your-supabase-anon-key"
    SUPABASE_SERVICE_KEY: str = "your-supabase-service-role-key"  # For admin operations
    
    # PostgreSQL via Supabase (Connection Pooler recommended)
    # Format: postgresql+asyncpg://postgres.[project-ref]:[password]@aws-0-[region].pooler.supabase.com:6543/postgres
    DATABASE_URL: str = "postgresql+asyncpg://postgres:password@localhost:5432/soapp"
    
    # ===================
    # JWT Authentication
    # ===================
    # You can use Supabase Auth OR custom JWT - this is for custom JWT
    SECRET_KEY: str = "your-super-secret-key-change-in-production"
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
        # Flutter web origin
        "http://localhost:5000",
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
