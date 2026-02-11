from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import func, desc, select
from typing import Dict, Any, List
from datetime import datetime, timedelta

from app.db.database import get_db
from app.api.v1 import auth
from app.models.order import Order, OrderItem
from app.models.product import Product
from app.models.store import Store
from app.models.rfid_tag import RfidTag

router = APIRouter()


# ============================================================
# STORE PROFILE — GET / UPDATE
# ============================================================

async def _get_store_for_user(current_user, db: AsyncSession) -> Store:
    """Helper: resolve the store linked to the authenticated user."""
    if current_user.role != "store":
        raise HTTPException(status_code=403, detail="Not authorized")
    result = await db.execute(select(Store).where(Store.email == current_user.email))
    store = result.scalar_one_or_none()
    if not store:
        raise HTTPException(status_code=404, detail="Store not found for this user")
    return store


@router.get("/profile")
async def get_store_profile(
    current_user=Depends(auth.get_current_user),
    db: AsyncSession = Depends(get_db),
):
    """Return the full store profile for the logged-in store owner."""
    store = await _get_store_for_user(current_user, db)

    # Count products, orders, active rfid tags
    prod_count = (await db.execute(
        select(func.count(Product.id)).where(Product.store_id == store.id)
    )).scalar() or 0

    order_count = (await db.execute(
        select(func.count(Order.id)).where(Order.store_id == store.id)
    )).scalar() or 0

    rfid_count = (await db.execute(
        select(func.count(RfidTag.id)).where(
            RfidTag.store_id == store.id,
            RfidTag.status == "active",
        )
    )).scalar() or 0

    return {
        "id": store.id,
        "name": store.name,
        "code": store.code,
        "description": store.description,
        "email": store.email,
        "phone": store.phone,
        "address": store.address,
        "city": store.city,
        "state": store.state,
        "country": store.country,
        "zip_code": store.zip_code,
        "is_active": store.is_active,
        "status": store.status,
        "image_url": store.image_url,
        "logo_url": store.logo_url,
        "hours": store.hours or {},
        "created_at": str(store.created_at) if store.created_at else None,
        "total_products": prod_count,
        "total_orders": order_count,
        "active_rfid_tags": rfid_count,
    }


@router.put("/profile")
async def update_store_profile(
    updates: Dict[str, Any],
    current_user=Depends(auth.get_current_user),
    db: AsyncSession = Depends(get_db),
):
    """Update editable store fields."""
    store = await _get_store_for_user(current_user, db)

    allowed = {"name", "description", "phone", "address", "city", "state",
               "zip_code", "hours", "is_active"}
    for key, value in updates.items():
        if key in allowed:
            setattr(store, key, value)

    store.updated_at = datetime.utcnow()
    await db.commit()
    await db.refresh(store)

    return {"success": True, "message": "Profile updated"}


@router.get("/dashboard/stats", response_model=Dict[str, Any])
async def get_store_dashboard_stats(
    current_user: Any = Depends(auth.get_current_user),
    db: AsyncSession = Depends(get_db)
):
    """
    Get statistics for the store dashboard.
    """
    # Verify user is a store owner
    if current_user.role != "store":
        raise HTTPException(status_code=403, detail="Not authorized")
    
    # Get the store associated with the user
    result = await db.execute(select(Store).where(Store.email == current_user.email))
    store = result.scalar_one_or_none()
    
    if not store:
        raise HTTPException(status_code=404, detail="Store not found for this user")

    store_id = store.id

    # 1. Today's Revenue & Transactions
    today = datetime.utcnow().date()
    today_start = datetime.combine(today, datetime.min.time())
    
    # Fetch today's orders
    result = await db.execute(
        select(Order).where(
            Order.store_id == store_id,
            Order.created_at >= today_start
        )
    )
    todays_orders = result.scalars().all()
    
    today_revenue = sum(order.total_amount for order in todays_orders)
    today_transactions = len(todays_orders)
    
    # 2. Total Products & Low Stock
    result = await db.execute(
        select(func.count(Product.id)).where(Product.store_id == store_id)
    )
    total_products = result.scalar() or 0
    
    result = await db.execute(
        select(func.count(Product.id)).where(
            Product.store_id == store_id,
            Product.stock_quantity < 10
        )
    )
    low_stock_count = result.scalar() or 0
    
    # 3. Active NFC Tags (Placeholder)
    active_rfid_tags = 0 
    
    # 4. Recent Transactions
    result = await db.execute(
        select(Order).where(Order.store_id == store_id)
        .order_by(desc(Order.created_at))
        .limit(5)
    )
    recent_orders = result.scalars().all()
    
    recent_transactions_data = []
    for order in recent_orders:
        # Lazy load items if needed, but for summary we might skip or fetch separately 
        # For simplicity, we assume items are loaded or we just use item count from another query if needed. 
        # But 'items' is a relationship. In async, lazy load fails. 
        # We should use selectinload or explicit join if we need items.
        # However, for MVP, let's just use 1 item count dummy or try to access if eager loaded.
        # To avoid AsyncIO error on lazy load, let's just put 0 or fetch items explicitly if critical.
        # Re-fetch items count:
        items_count_res = await db.execute(
            select(func.count(OrderItem.id)).where(OrderItem.order_id == order.id)
        )
        items_count = items_count_res.scalar() or 0
        
        recent_transactions_data.append({
            "id": order.order_number,
            "amount": order.total_amount,
            "items": items_count,
            "payment": order.payment_method or "Cash",
            "time": _format_time_ago(order.created_at)
        })

    # 5. Low Stock Products
    result = await db.execute(
        select(Product).where(
            Product.store_id == store_id,
            Product.stock_quantity < 10
        ).limit(5)
    )
    low_stock_products = result.scalars().all()
    
    low_stock_data = [
        {"name": p.name, "stock": p.stock_quantity, "threshold": 10} 
        for p in low_stock_products
    ]

    return {
        "revenue": today_revenue,
        "transactions": today_transactions,
        "products": total_products,
        "active_rfid_tags": active_rfid_tags,
        "low_stock_count": low_stock_count,
        "recent_transactions": recent_transactions_data,
        "low_stock_products": low_stock_data,
        "store_name": store.name
    }

def _format_time_ago(dt):
    if not dt: return "Unknown"
    now = datetime.utcnow()
    diff = now - dt
    if diff.days > 0:
        return f"{diff.days}d ago"
    hours = diff.seconds // 3600
    if hours > 0:
        return f"{hours}h ago"
    minutes = (diff.seconds % 3600) // 60
    return f"{minutes}m ago"
