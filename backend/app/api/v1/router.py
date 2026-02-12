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

from fastapi import APIRouter, Depends
from . import auth
from .customer import users, profiles, scan, products, cart, orders, stores, rfid_scan, customer_stats, store as customer_store_actions
from .admin import nfc_tags
from .routes import admin as admin_routes
from app.core.security import require_customer, require_store_owner, require_admin

# Create the main v1 router
api_router = APIRouter()

# ============================================================
# UNIFIED/SHARED ENDPOINTS
# ============================================================

# Authentication: /api/v1/auth/
api_router.include_router(auth.router, prefix="/auth", tags=["Authentication"])

# ============================================================
# CUSTOMER DOMAIN: /api/v1/customer/
# ============================================================
customer_router = APIRouter()

customer_router.include_router(users.router, prefix="/users", tags=["Customer: Users"])
customer_router.include_router(profiles.router, prefix="/profiles", tags=["Customer: Profiles"])
customer_router.include_router(scan.router, prefix="/scan", tags=["Customer: Scan"])
customer_router.include_router(products.router, prefix="/products", tags=["Customer: Products"])
customer_router.include_router(cart.router, prefix="/cart", tags=["Customer: Cart"])
customer_router.include_router(orders.router, prefix="/orders", tags=["Customer: Orders"])
customer_router.include_router(stores.router, prefix="/stores", tags=["Customer: Stores"])
customer_router.include_router(rfid_scan.router, prefix="/rfid", tags=["Customer: RFID Scan"])
customer_router.include_router(customer_stats.router, tags=["Customer: Dashboard"])
customer_router.include_router(customer_store_actions.router, prefix="/store", tags=["Customer: Store Actions"])

api_router.include_router(
    customer_router, 
    prefix="/customer", 
    dependencies=[Depends(require_customer)]
)

# ============================================================
# ADMIN DOMAIN: /api/v1/admin/
# ============================================================
admin_router = APIRouter()

admin_router.include_router(nfc_tags.router, prefix="/tags", tags=["Admin: NFC Tags"])
admin_router.include_router(admin_routes.router, tags=["Admin: Dashboard"])

api_router.include_router(
    admin_router, 
    prefix="/admin", 
    dependencies=[Depends(require_admin)]
)

# ============================================================
# STORE DOMAIN: /api/v1/store/
# ============================================================
store_router = APIRouter()

from .store import dashboard, products as store_products, rfid, orders as store_orders

store_router.include_router(dashboard.router, tags=["Store: Dashboard"])
store_router.include_router(store_products.router, prefix="/products", tags=["Store: Products"])
store_router.include_router(rfid.router, prefix="/rfid", tags=["Store: RFID Tags"])
store_router.include_router(store_orders.router, prefix="/orders", tags=["Store: Orders"])

api_router.include_router(
    store_router, 
    prefix="/store", 
    dependencies=[Depends(require_store_owner)]
)
