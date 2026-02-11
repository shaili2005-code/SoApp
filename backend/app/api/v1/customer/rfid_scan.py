"""
Customer RFID Scan API.
When a customer scans an RFID tag, look up the product and add to cart.
"""

from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select

from app.db.database import get_db
from app.models.rfid_tag import RfidTag
from app.models.product import Product
from app.models.store import Store
from app.models.cart import CartItem
from app.core.security import get_current_user_id
from app.schemas.rfid_tag import RfidScanRequest

router = APIRouter()


@router.post("/scan", response_model=dict)
async def scan_rfid_tag(
    data: RfidScanRequest,
    user_id: str = Depends(get_current_user_id),
    db: AsyncSession = Depends(get_db),
):
    """
    Scan an RFID tag UID → look up product → add to cart.

    Flow:
    1. Find RFID tag by UID.
    2. Verify tag is active.
    3. Fetch product details.
    4. Add product to customer cart (or increment qty).
    5. Return product info for UI display.
    """
    # 1. Find tag
    result = await db.execute(
        select(RfidTag).where(RfidTag.uid == data.uid)
    )
    tag = result.scalar_one_or_none()

    if not tag:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="RFID tag not registered. This tag is not linked to any product.",
        )

    # 2. Check status
    if tag.status != "active":
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=f"This product has already been {tag.status}.",
        )

    # 3. Fetch product
    result = await db.execute(
        select(Product).where(Product.id == tag.product_id)
    )
    product = result.scalar_one_or_none()
    if not product:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Product not found for this RFID tag.",
        )

    # 4. Get store name
    result = await db.execute(
        select(Store.name).where(Store.id == tag.store_id)
    )
    store_name = result.scalar_one_or_none() or "Unknown Store"

    # 5. Add to cart (or increment quantity)
    result = await db.execute(
        select(CartItem).where(
            CartItem.user_id == user_id,
            CartItem.product_id == product.id,
        )
    )
    existing_item = result.scalar_one_or_none()

    if existing_item:
        existing_item.quantity += 1
    else:
        cart_item = CartItem(
            user_id=user_id,
            product_id=product.id,
            quantity=1,
            unit_price=product.discount_price or product.price,
        )
        db.add(cart_item)

    await db.commit()

    return {
        "success": True,
        "product_id": product.id,
        "product_name": product.name,
        "sku": tag.sku,
        "price": product.price,
        "discount_price": product.discount_price,
        "image_url": product.image_url,
        "store_id": tag.store_id,
        "store_name": store_name,
        "message": f"{product.name} added to cart",
    }
