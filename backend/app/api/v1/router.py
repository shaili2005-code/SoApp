"""
API v1 Router - combines all route modules.
"""

from fastapi import APIRouter, Depends
from . import auth
from app.core.security import require_customer, require_store_owner, require_admin

# --- Customer module imports ---
from .customer import (
    users as customer_users,
    profiles,
    scan,
    products as customer_products,
    cart,
    orders as customer_orders,
    stores as customer_stores,
    rfid_scan,
    customer_stats,
    store as customer_store_actions,
    support as customer_support,
)

# --- Admin module imports ---
from .admin import (
    users as admin_users,
    dashboard as admin_dashboard,
    support as admin_support,
    products as admin_products,
    orders as admin_orders,
    stores as admin_stores,
    rfid,
    settings as admin_settings,
)

# --- Store module imports ---
from .store import (
    dashboard as store_dashboard,
    products as store_products,
    rfid as store_rfid,
    orders as store_orders,
)

# --- IoT / public module imports ---
from .routes import iot_rfid

# --- Public receipt verification (no auth — called by exit gate scanners) ---
from .store import receipt as store_receipt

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

customer_router.include_router(customer_users.router, prefix="/users", tags=["Customer: Users"])
customer_router.include_router(profiles.router, prefix="/profiles", tags=["Customer: Profiles"])
customer_router.include_router(scan.router, prefix="/scan", tags=["Customer: Scan"])
customer_router.include_router(customer_products.router, prefix="/products", tags=["Customer: Products"])
customer_router.include_router(cart.router, prefix="/cart", tags=["Customer: Cart"])
customer_router.include_router(customer_orders.router, prefix="/orders", tags=["Customer: Orders"])
customer_router.include_router(customer_stores.router, prefix="/stores", tags=["Customer: Stores"])
customer_router.include_router(rfid_scan.router, prefix="/rfid", tags=["Customer: RFID Scan"])
customer_router.include_router(customer_stats.router, tags=["Customer: Dashboard"])
customer_router.include_router(customer_store_actions.router, prefix="/store", tags=["Customer: Store Actions"])
customer_router.include_router(customer_support.router, prefix="/support", tags=["Customer: Support"])

api_router.include_router(
    customer_router,
    prefix="/customer",
    dependencies=[Depends(require_customer)]
)

# ============================================================
# ADMIN DOMAIN: /api/v1/admin/
# ============================================================
admin_router = APIRouter()

admin_router.include_router(rfid.router, prefix="/rfid", tags=["Admin: RFID Tags"])
admin_router.include_router(admin_stores.router, prefix="/stores", tags=["Admin: Stores"])
admin_router.include_router(admin_users.router, prefix="/users", tags=["Admin: Users"])
admin_router.include_router(admin_dashboard.router, prefix="/dashboard", tags=["Admin: Dashboard"])
admin_router.include_router(admin_products.router, prefix="/products", tags=["Admin: Products"])
admin_router.include_router(admin_support.router, prefix="/support", tags=["Admin: Support"])
admin_router.include_router(admin_settings.router, prefix="/settings", tags=["Admin: Settings"])
admin_router.include_router(admin_orders.router, prefix="/orders", tags=["Admin: Orders"])

api_router.include_router(
    admin_router,
    prefix="/admin",
    dependencies=[Depends(require_admin)]
)

# ============================================================
# STORE DOMAIN: /api/v1/store/
# ============================================================
store_router = APIRouter()

store_router.include_router(store_dashboard.router, tags=["Store: Dashboard"])
store_router.include_router(store_products.router, prefix="/products", tags=["Store: Products"])
store_router.include_router(store_rfid.router, prefix="/rfid", tags=["Store: RFID Tags"])
store_router.include_router(store_orders.router, prefix="/orders", tags=["Store: Orders"])

api_router.include_router(
    store_router,
    prefix="/store",
    dependencies=[Depends(require_store_owner)]
)

# ============================================================
# PUBLIC ENDPOINTS (No auth)
# ============================================================
api_router.include_router(
    iot_rfid.router,
    prefix="/rfid",
    tags=["IoT: RFID Verification"],
)

# Receipt verification — called by exit gate scanners (no auth)
api_router.include_router(
    store_receipt.router,
    prefix="/receipts",
    tags=["Public: Receipt Verification"],
)
