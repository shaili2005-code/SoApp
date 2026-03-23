"""
Receipt verification endpoint — used by store exit gate (IoT/scanner).

This is a PUBLIC endpoint (no auth required) so that physical exit-gate
scanners can call it without a user token. It only exposes minimal info:
whether the receipt is valid, and does NOT return PII.

Routes:
    GET  /api/v1/verify-receipt/{order_number}   → verify QR at exit
"""

from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select
from datetime import datetime

from app.db.database import get_db
from app.models.order import Order, OrderStatus

router = APIRouter()


@router.get("/verify-receipt/{order_number}")
async def verify_receipt(
    order_number: str,
    db: AsyncSession = Depends(get_db),
):
    """
    Verify a receipt by order number (encoded in QR code).

    Called by exit-gate scanner — no authentication required.
    Returns minimal information: valid flag, store name, total, status.

    Security: Only returns 'valid: true' for PAID orders.
    Does NOT expose user PII.
    """
    result = await db.execute(
        select(Order).where(Order.order_number == order_number)
    )
    order = result.scalar_one_or_none()

    if not order:
        return {
            "valid": False,
            "order_number": order_number,
            "reason": "Order not found",
        }

    # Only PAID orders are valid for exit
    is_paid = order.payment_status == "completed"

    return {
        "valid": is_paid,
        "order_number": order.order_number,
        "store_name": order.store_name,
        "total_amount": order.total_amount,
        "payment_status": order.payment_status,
        "order_status": order.status,
        "verified_at": datetime.utcnow().isoformat(),
        "reason": "Payment confirmed" if is_paid else f"Payment status: {order.payment_status}",
    }
