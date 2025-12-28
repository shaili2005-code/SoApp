"""
Supabase client initialization.
Use this for Supabase-specific features like Auth, Storage, Realtime.
"""

from supabase import create_client, Client
from functools import lru_cache

from app.core.config import settings


@lru_cache()
def get_supabase_client() -> Client:
    """
    Get Supabase client instance (cached).
    Uses the anon key - suitable for client-facing operations.
    """
    return create_client(settings.SUPABASE_URL, settings.SUPABASE_KEY)


@lru_cache()
def get_supabase_admin_client() -> Client:
    """
    Get Supabase admin client instance (cached).
    Uses service role key - suitable for admin operations.
    ⚠️ Never expose this on the client side!
    """
    return create_client(settings.SUPABASE_URL, settings.SUPABASE_SERVICE_KEY)


# Dependency for FastAPI routes
def get_supabase() -> Client:
    """Dependency to get Supabase client in routes."""
    return get_supabase_client()
