"""
Application configuration using Pydantic Settings.
Configured for Supabase PostgreSQL.
Production-hardened with validators.
"""

from pydantic_settings import BaseSettings
from pydantic import field_validator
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
    ACCESS_TOKEN_EXPIRE_MINUTES: int = 60  # 1 hour (short-lived)
    REFRESH_TOKEN_EXPIRE_DAYS: int = 7     # 7 days (long-lived)
    
    # ===================
    # Single System Admin (Auto-provisioned on first startup)
    # ===================
    # These define the ONE admin account for the entire platform.
    # On startup, if no admin exists in DB, one is created with these credentials.
    # Admin CANNOT be created via registration or any public API.
    ADMIN_EMAIL: str = "admin@soapp.com"
    ADMIN_PASSWORD: str = "adminpassword123"
    ADMIN_NAME: str = "Platform Admin"
    
    # ===================
    # CORS (Production-safe defaults)
    # ===================
    CORS_ORIGINS: List[str] = [
        "http://localhost:3000",
        "http://localhost:8080",
        "http://127.0.0.1:3000",
        "http://127.0.0.1:8080",
    ]
    DASHBOARD_ORIGIN: str = "http://localhost:3000"
    
    # ===================
    # NFC/RFID Settings
    # ===================
    NFC_TAG_PREFIX: str = "SOAPP_"
    MAX_PROFILES_PER_TAG: int = 1
    
    # ===================
    # Validators (Fail Fast)
    # ===================
    
    @field_validator("SECRET_KEY")
    @classmethod
    def validate_secret_key(cls, v: str) -> str:
        if len(v) < 32:
            import warnings
            warnings.warn(
                f"SECRET_KEY is only {len(v)} chars (minimum 32 recommended). "
                "Generate a secure key with: python -c \"import secrets; print(secrets.token_hex(32))\"",
                UserWarning,
                stacklevel=2,
            )
        return v
    
    @field_validator("DATABASE_URL")
    @classmethod
    def validate_database_url(cls, v: str) -> str:
        if not v.startswith(("postgresql", "sqlite")):
            raise ValueError(
                "DATABASE_URL must start with 'postgresql' or 'sqlite'. "
                f"Got: {v[:20]}..."
            )
        return v
    
    @field_validator("CORS_ORIGINS")
    @classmethod
    def validate_cors_origins(cls, v: List[str]) -> List[str]:
        if "*" in v:
            import warnings
            warnings.warn(
                "CORS_ORIGINS contains wildcard '*'. "
                "This is insecure for production. Remove '*' and specify allowed origins.",
                UserWarning,
                stacklevel=2,
            )
        return v
    
    class Config:
        env_file = ".env"
        case_sensitive = True


@lru_cache()
def get_settings() -> Settings:
    """Cached settings instance."""
    return Settings()


settings = get_settings()
