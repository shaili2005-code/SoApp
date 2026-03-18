"""
IoT RFID Exit-Gate Verification.
Called by IoT devices (no auth) to verify purchased items at store exit.
"""

from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select
from pydantic import BaseModel, Field
from typing import Optional

from app.db.database import get_db
from app.models.rfid_tag import RfidTag
from app.models.order import Order

router = APIRouter()


class VerifyExitRequest(BaseModel):
    """Payload from IoT exit-gate scanner."""
    tag_uid: str = Field(..., description="RFID tag UID scanned at exit gate")


class VerifyExitResponse(BaseModel):
    """Response to IoT exit-gate scanner."""
    exit_allowed: bool
    reason: Optional[str] = None


@router.post("/verify-exit", response_model=VerifyExitResponse)
async def verify_exit(
    data: VerifyExitRequest,
    db: AsyncSession = Depends(get_db),
):
    """
    Verify whether a scanned RFID tag is allowed through the exit gate.

    Rules:
      - tag must exist
      - tag.status must be 'sold'
      - the linked order must have payment_status = 'completed'
    """
    # Look up tag
    result = await db.execute(
        select(RfidTag).where(RfidTag.tag_uid == data.tag_uid)
    )
    tag = result.scalar_one_or_none()

    if not tag:
        return VerifyExitResponse(exit_allowed=False, reason="Tag not recognized")

    if tag.status != "sold":
        return VerifyExitResponse(
            exit_allowed=False,
            reason=f"Item not paid (status: {tag.status})"
        )

    # Verify linked order is paid
    if not tag.order_id:
        return VerifyExitResponse(exit_allowed=False, reason="Item not paid")

    result = await db.execute(
        select(Order).where(Order.id == tag.order_id)
    )
    order = result.scalar_one_or_none()

    if not order:
        return VerifyExitResponse(exit_allowed=False, reason="Order not found")

    if order.payment_status != "completed":
        return VerifyExitResponse(
            exit_allowed=False,
            reason=f"Payment not completed (status: {order.payment_status})"
        )

    return VerifyExitResponse(exit_allowed=True)
