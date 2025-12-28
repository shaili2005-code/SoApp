"""
API v1 Router - combines all route modules.
"""

# ============================================================
# router.py - API Version 1 Router
# ============================================================
# This file combines all API endpoint modules into one router.
#
# WHY "v1"? (API Versioning - Industry Standard)
# ================================================
# The "/api/v1/" prefix is API versioning. It allows you to:
# 1. Add "/api/v2/" later with new features
# 2. Keep v1 working for existing mobile apps
# 3. Deprecate old versions gradually
#
# Example: Instagram, Twitter, Stripe all use versioned APIs
# ============================================================

from fastapi import APIRouter
from .endpoints import auth, users, nfc_tags, profiles, scan, products, cart, orders, stores

# Create the main v1 router
# All endpoints will be prefixed with "/api/v1"
api_router = APIRouter()

# ============================================================
# INCLUDE ALL ENDPOINT ROUTERS
# ============================================================
# Each router handles a specific feature area

# Authentication: /api/v1/auth/register, /api/v1/auth/login
api_router.include_router(auth.router, prefix="/auth", tags=["Authentication"])

# Users: /api/v1/users/me
api_router.include_router(users.router, prefix="/users", tags=["Users"])

# Profiles: /api/v1/profiles/
api_router.include_router(profiles.router, prefix="/profiles", tags=["Profiles"])

# NFC Tags: /api/v1/tags/
api_router.include_router(nfc_tags.router, prefix="/tags", tags=["NFC Tags"])

# Scan: /api/v1/scan/ (core NFC scanning functionality)
api_router.include_router(scan.router, prefix="/scan", tags=["Scan"])

# ============================================================
# RETAIL M-COMMERCE ENDPOINTS
# ============================================================

# Products: /api/v1/products/ (product listing and scanning)
api_router.include_router(products.router, prefix="/products", tags=["Products"])

# Cart: /api/v1/cart/ (shopping cart management)
api_router.include_router(cart.router, prefix="/cart", tags=["Cart"])

# Orders: /api/v1/orders/ (checkout and order history)
api_router.include_router(orders.router, prefix="/orders", tags=["Orders"])

# Stores: /api/v1/stores/ (store locations and nearby stores)
api_router.include_router(stores.router, prefix="/stores", tags=["Stores"])


