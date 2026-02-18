from typing import List, Optional
from fastapi import APIRouter, Depends, Query, HTTPException
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select, desc, or_
from sqlalchemy.orm import selectinload

from app.db.database import get_db
from app.core.security import require_admin
from app.models.user import User
from app.models.order import Order, OrderStatus
from app.schemas.order import OrderAdminResponse

router = APIRouter()

@router.get("/", response_model=List[OrderAdminResponse])
async def list_global_orders(
    skip: int = 0,
    limit: int = 50,
    status: Optional[OrderStatus] = None,
    store_id: Optional[str] = None,
    search: Optional[str] = None,
    current_user: User = Depends(require_admin),
    db: AsyncSession = Depends(get_db),
):
    """
    List all orders globally with filtering and search.
    Only accessible by Super Admin.
    """
    query = select(Order).options(
        selectinload(Order.user),
        selectinload(Order.items)
    )

    if status:
        query = query.where(Order.status == status)

    if store_id:
        query = query.where(Order.store_id == store_id)

    if search:
        # Search by Order ID or Customer Name/Email
        # Note: Searching across relationships (User) might require a join if not careful
        # effectively, we can join user for the search clause
        query = query.join(Order.user).where(
            or_(
                Order.order_number.ilike(f"%{search}%"),
                User.full_name.ilike(f"%{search}%"),
                User.email.ilike(f"%{search}%")
            )
        )

    # Sort by newest first
    query = query.order_by(desc(Order.created_at))
    query = query.offset(skip).limit(limit)

    result = await db.execute(query)
    orders = result.scalars().all()
    
    return orders
