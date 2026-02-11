"""
Customer dashboard stats — order history stats + cart summary.
"""

from fastapi import APIRouter, Depends
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import func, select, and_
from typing import Dict, Any

from app.db.database import get_db
from app.core.security import get_current_user_id
from app.models.order import Order
from app.models.store import Store

router = APIRouter()


@router.get("/dashboard")
async def get_customer_dashboard(
    user_id: str = Depends(get_current_user_id),
    db: AsyncSession = Depends(get_db),
) -> Dict[str, Any]:
    """
    Customer home-screen stats:
    - total orders, total spent, favourite store
    """
    # Order stats
    order_stats = await db.execute(
        select(
            func.count(Order.id).label("total_orders"),
            func.coalesce(func.sum(Order.total_amount), 0).label("total_spent"),
        ).where(Order.user_id == user_id)
    )
    row = order_stats.one()
    total_orders = row.total_orders
    total_spent = float(row.total_spent)

    # Favourite store (most orders placed at)
    fav_store_q = await db.execute(
        select(Order.store_name, func.count(Order.id).label("cnt"))
        .where(and_(Order.user_id == user_id, Order.store_name.isnot(None)))
        .group_by(Order.store_name)
        .order_by(func.count(Order.id).desc())
        .limit(1)
    )
    fav_row = fav_store_q.first()
    favourite_store = fav_row[0] if fav_row else None

    # Available store count (approved only)
    store_count = await db.execute(
        select(func.count(Store.id)).where(
            and_(Store.is_active == True, Store.status == "approved")
        )
    )
    available_stores = store_count.scalar() or 0

    return {
        "total_orders": total_orders,
        "total_spent": round(total_spent, 2),
        "favourite_store": favourite_store,
        "available_stores": available_stores,
    }
