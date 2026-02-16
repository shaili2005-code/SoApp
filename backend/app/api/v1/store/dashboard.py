from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import func, desc, select, cast, Date
from typing import Dict, Any
from datetime import datetime, timedelta

from app.db.database import get_db
from app.api.v1 import auth
from app.models.order import Order, OrderItem
from app.models.product import Product
from app.models.store import Store
from app.models.rfid_tag import RfidTag

router = APIRouter()


# ============================================================
# HELPERS
# ============================================================

def _pct_change(current: float, previous: float) -> float:
    """Return percentage change; 0 if no baseline."""
    if previous == 0:
        return 100.0 if current > 0 else 0.0
    return round(((current - previous) / previous) * 100, 1)


def _format_time_ago(dt):
    if not dt:
        return "Unknown"
    now = datetime.utcnow()
    diff = now - dt
    if diff.days > 0:
        return f"{diff.days}d ago"
    hours = diff.seconds // 3600
    if hours > 0:
        return f"{hours}h ago"
    minutes = (diff.seconds % 3600) // 60
    return f"{minutes}m ago"


async def _get_store_for_user(current_user, db: AsyncSession) -> Store:
    """Helper: resolve the store linked to the authenticated user."""
    if current_user.role != "store":
        raise HTTPException(status_code=403, detail="Not authorized")
    # Try owner_id first, fall back to email match for legacy data
    from sqlalchemy import or_
    result = await db.execute(
        select(Store).where(
            or_(Store.owner_id == current_user.id, Store.email == current_user.email)
        )
    )
    store = result.scalar_one_or_none()
    if not store:
        raise HTTPException(status_code=404, detail="Store not found for this user")
    return store


# ============================================================
# STORE PROFILE — GET / UPDATE
# ============================================================

@router.get("/profile")
async def get_store_profile(
    current_user=Depends(auth.get_current_user),
    db: AsyncSession = Depends(get_db),
):
    """Return the full store profile for the logged-in store owner."""
    store = await _get_store_for_user(current_user, db)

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


# ============================================================
# STORE DASHBOARD STATS
# ============================================================

@router.get("/dashboard/stats", response_model=Dict[str, Any])
async def get_store_dashboard_stats(
    current_user: Any = Depends(auth.get_current_user),
    db: AsyncSession = Depends(get_db),
):
    """Full store dashboard stats with time-series trends and computed growth."""
    store = await _get_store_for_user(current_user, db)
    store_id = store.id

    now = datetime.utcnow()
    today = now.date()
    yesterday = today - timedelta(days=1)
    thirty_days_ago = today - timedelta(days=30)
    today_start = datetime.combine(today, datetime.min.time())
    yesterday_start = datetime.combine(yesterday, datetime.min.time())

    # ── Today's Revenue & Transactions ──
    result = await db.execute(
        select(Order).where(
            Order.store_id == store_id,
            Order.created_at >= today_start,
        )
    )
    todays_orders = result.scalars().all()
    today_revenue = sum(o.total_amount for o in todays_orders)
    today_transactions = len(todays_orders)

    # ── Yesterday's Revenue & Transactions (for growth) ──
    result = await db.execute(
        select(Order).where(
            Order.store_id == store_id,
            Order.created_at >= yesterday_start,
            Order.created_at < today_start,
        )
    )
    yesterdays_orders = result.scalars().all()
    yesterday_revenue = sum(o.total_amount for o in yesterdays_orders)
    yesterday_transactions = len(yesterdays_orders)

    # ── Products & Low Stock ──
    total_products = (await db.execute(
        select(func.count(Product.id)).where(Product.store_id == store_id)
    )).scalar() or 0

    low_stock_count = (await db.execute(
        select(func.count(Product.id)).where(
            Product.store_id == store_id,
            Product.stock_quantity < 10,
        )
    )).scalar() or 0

    # ── Avg Order Value & Avg Items per Order ──
    aov_result = await db.execute(
        select(func.avg(Order.total_amount)).where(Order.store_id == store_id)
    )
    avg_order_value = round(float(aov_result.scalar() or 0), 2)

    # ── Avg Items per Order ──
    item_counts_q = (
        select(func.count(OrderItem.id).label("cnt"))
        .join(Order, OrderItem.order_id == Order.id)
        .where(Order.store_id == store_id)
        .group_by(Order.id)
    )
    item_rows = (await db.execute(item_counts_q)).all()
    avg_items_per_order = round(sum(r.cnt for r in item_rows) / max(len(item_rows), 1), 1)

    # ── Active RFID Tags ──
    active_rfid_tags = (await db.execute(
        select(func.count(RfidTag.id)).where(
            RfidTag.store_id == store_id,
            RfidTag.status == "active",
        )
    )).scalar() or 0

    # ── 30-Day Revenue Trend ──
    rev_trend_q = (
        select(
            cast(Order.created_at, Date).label("day"),
            func.sum(Order.total_amount).label("total"),
        )
        .where(
            Order.store_id == store_id,
            Order.created_at >= datetime.combine(thirty_days_ago, datetime.min.time()),
        )
        .group_by(cast(Order.created_at, Date))
        .order_by(cast(Order.created_at, Date))
    )
    rev_rows = (await db.execute(rev_trend_q)).all()
    rev_by_day = {str(r.day): float(r.total) for r in rev_rows}
    revenue_trend = [
        {"date": str(thirty_days_ago + timedelta(days=i)),
         "value": rev_by_day.get(str(thirty_days_ago + timedelta(days=i)), 0)}
        for i in range(31)
    ]

    # ── 30-Day Order Trend ──
    ord_trend_q = (
        select(
            cast(Order.created_at, Date).label("day"),
            func.count(Order.id).label("count"),
        )
        .where(
            Order.store_id == store_id,
            Order.created_at >= datetime.combine(thirty_days_ago, datetime.min.time()),
        )
        .group_by(cast(Order.created_at, Date))
        .order_by(cast(Order.created_at, Date))
    )
    ord_rows = (await db.execute(ord_trend_q)).all()
    ord_by_day = {str(r.day): int(r.count) for r in ord_rows}
    order_trend = [
        {"date": str(thirty_days_ago + timedelta(days=i)),
         "value": ord_by_day.get(str(thirty_days_ago + timedelta(days=i)), 0)}
        for i in range(31)
    ]

    # ── Recent Transactions ──
    result = await db.execute(
        select(Order).where(Order.store_id == store_id)
        .order_by(desc(Order.created_at))
        .limit(5)
    )
    recent_orders = result.scalars().all()

    recent_transactions_data = []
    for order in recent_orders:
        items_count = (await db.execute(
            select(func.count(OrderItem.id)).where(OrderItem.order_id == order.id)
        )).scalar() or 0

        recent_transactions_data.append({
            "id": order.order_number,
            "amount": order.total_amount,
            "items": items_count,
            "payment": order.payment_method or "Cash",
            "time": _format_time_ago(order.created_at),
        })

    # ── Low Stock Products ──
    result = await db.execute(
        select(Product).where(
            Product.store_id == store_id,
            Product.stock_quantity < 10,
        ).limit(5)
    )
    low_stock_products = result.scalars().all()
    low_stock_data = [
        {"name": p.name, "stock": p.stock_quantity, "threshold": 10}
        for p in low_stock_products
    ]

    return {
        "store_name": store.name,
        "revenue": today_revenue,
        "revenue_growth": _pct_change(today_revenue, yesterday_revenue),
        "transactions": today_transactions,
        "transactions_growth": _pct_change(today_transactions, yesterday_transactions),
        "products": total_products,
        "low_stock_count": low_stock_count,
        "avg_order_value": avg_order_value,
        "avg_items_per_order": avg_items_per_order,
        "active_rfid_tags": active_rfid_tags,
        "revenue_trend": revenue_trend,
        "order_trend": order_trend,
        "recent_transactions": recent_transactions_data,
        "low_stock_products": low_stock_data,
    }
