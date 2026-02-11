"""
Store Order Management API.
Store owners can view, accept, reject, and complete orders.
"""

from fastapi import APIRouter, Depends, HTTPException, Query
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select, func, desc
from typing import Optional, Any
from datetime import datetime

from app.db.database import get_db
from app.api.v1.auth import get_current_user
from app.models.order import Order, OrderItem, OrderStatus
from app.models.store import Store

router = APIRouter()


async def _get_store_for_user(current_user, db: AsyncSession) -> Store:
    """Helper: get store owned by current user."""
    if current_user.role != "store":
        raise HTTPException(status_code=403, detail="Not authorized")
    result = await db.execute(
        select(Store).where(Store.email == current_user.email)
    )
    store = result.scalar_one_or_none()
    if not store:
        raise HTTPException(status_code=404, detail="Store not found")
    return store


@router.get("/", response_model=dict)
async def get_store_orders(
    status_filter: Optional[str] = Query(None, description="pending, accepted, completed, cancelled"),
    limit: int = Query(50, ge=1, le=100),
    offset: int = Query(0, ge=0),
    current_user: Any = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
):
    """Get all orders for this store."""
    store = await _get_store_for_user(current_user, db)

    query = select(Order).where(Order.store_id == store.id)

    if status_filter:
        query = query.where(Order.status == status_filter)

    # Count
    count_q = select(func.count(Order.id)).where(Order.store_id == store.id)
    if status_filter:
        count_q = count_q.where(Order.status == status_filter)
    total = (await db.execute(count_q)).scalar() or 0

    result = await db.execute(
        query.order_by(desc(Order.created_at)).offset(offset).limit(limit)
    )
    orders = result.scalars().all()

    order_list = []
    for order in orders:
        # Get item count
        items_res = await db.execute(
            select(func.count(OrderItem.id)).where(OrderItem.order_id == order.id)
        )
        item_count = items_res.scalar() or 0

        order_list.append({
            "id": order.id,
            "order_number": order.order_number,
            "customer_id": order.user_id,
            "total_amount": order.total_amount,
            "subtotal": order.subtotal,
            "tax_amount": order.tax_amount,
            "payment_method": order.payment_method,
            "payment_status": order.payment_status,
            "status": order.status,
            "item_count": item_count,
            "notes": order.notes,
            "created_at": order.created_at.isoformat() if order.created_at else None,
            "accepted_at": order.accepted_at.isoformat() if order.accepted_at else None,
            "completed_at": order.completed_at.isoformat() if order.completed_at else None,
        })

    return {"orders": order_list, "total": total}


@router.get("/{order_id}", response_model=dict)
async def get_store_order_details(
    order_id: str,
    current_user: Any = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
):
    """Get detailed order information with items."""
    store = await _get_store_for_user(current_user, db)

    result = await db.execute(
        select(Order).where(Order.id == order_id, Order.store_id == store.id)
    )
    order = result.scalar_one_or_none()
    if not order:
        raise HTTPException(status_code=404, detail="Order not found")

    # Get items
    items_res = await db.execute(
        select(OrderItem).where(OrderItem.order_id == order.id)
    )
    items = items_res.scalars().all()

    return {
        "id": order.id,
        "order_number": order.order_number,
        "customer_id": order.user_id,
        "store_name": order.store_name,
        "subtotal": order.subtotal,
        "tax_amount": order.tax_amount,
        "discount_amount": order.discount_amount,
        "total_amount": order.total_amount,
        "payment_method": order.payment_method,
        "payment_status": order.payment_status,
        "status": order.status,
        "notes": order.notes,
        "created_at": order.created_at.isoformat() if order.created_at else None,
        "accepted_at": order.accepted_at.isoformat() if order.accepted_at else None,
        "completed_at": order.completed_at.isoformat() if order.completed_at else None,
        "items": [
            {
                "id": item.id,
                "product_id": item.product_id,
                "product_name": item.product_name,
                "product_sku": item.product_sku,
                "product_image_url": item.product_image_url,
                "quantity": item.quantity,
                "unit_price": item.unit_price,
                "subtotal": item.subtotal,
            }
            for item in items
        ],
    }


@router.put("/{order_id}/accept", response_model=dict)
async def accept_order(
    order_id: str,
    current_user: Any = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
):
    """Accept a pending order."""
    store = await _get_store_for_user(current_user, db)

    result = await db.execute(
        select(Order).where(Order.id == order_id, Order.store_id == store.id)
    )
    order = result.scalar_one_or_none()
    if not order:
        raise HTTPException(status_code=404, detail="Order not found")

    if order.status != OrderStatus.PENDING:
        raise HTTPException(
            status_code=400,
            detail=f"Cannot accept order with status '{order.status}'"
        )

    order.status = OrderStatus.ACCEPTED
    order.accepted_at = datetime.utcnow()
    await db.commit()

    return {
        "success": True,
        "message": f"Order {order.order_number} accepted",
        "status": order.status,
    }


@router.put("/{order_id}/complete", response_model=dict)
async def complete_order(
    order_id: str,
    current_user: Any = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
):
    """Mark an accepted order as completed."""
    store = await _get_store_for_user(current_user, db)

    result = await db.execute(
        select(Order).where(Order.id == order_id, Order.store_id == store.id)
    )
    order = result.scalar_one_or_none()
    if not order:
        raise HTTPException(status_code=404, detail="Order not found")

    if order.status not in (OrderStatus.PENDING, OrderStatus.ACCEPTED):
        raise HTTPException(
            status_code=400,
            detail=f"Cannot complete order with status '{order.status}'"
        )

    order.status = OrderStatus.COMPLETED
    order.completed_at = datetime.utcnow()
    if not order.accepted_at:
        order.accepted_at = datetime.utcnow()
    await db.commit()

    return {
        "success": True,
        "message": f"Order {order.order_number} completed",
        "status": order.status,
    }


@router.put("/{order_id}/reject", response_model=dict)
async def reject_order(
    order_id: str,
    current_user: Any = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
):
    """Reject a pending order."""
    store = await _get_store_for_user(current_user, db)

    result = await db.execute(
        select(Order).where(Order.id == order_id, Order.store_id == store.id)
    )
    order = result.scalar_one_or_none()
    if not order:
        raise HTTPException(status_code=404, detail="Order not found")

    if order.status not in (OrderStatus.PENDING, OrderStatus.ACCEPTED):
        raise HTTPException(
            status_code=400,
            detail=f"Cannot reject order with status '{order.status}'"
        )

    order.status = OrderStatus.CANCELLED
    await db.commit()

    return {
        "success": True,
        "message": f"Order {order.order_number} rejected",
        "status": order.status,
    }
