"""
Orders endpoint - checkout and order history.
"""

from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select, delete, func, update
from datetime import datetime
from typing import List
import random
import string

from app.db.database import get_db
from app.models.cart import CartItem
from app.models.order import Order, OrderItem, OrderStatus
from app.models.product import Product
from app.models.rfid_tag import RfidTag
from app.schemas.order import (
    OrderResponse, OrderSummary, CheckoutRequest, CheckoutResponse
)
from app.core.security import get_current_user_id

router = APIRouter()

# Tax rate (can be configured per store)
TAX_RATE = 0.08  # 8%


def generate_order_number() -> str:
    """Generate a unique order number."""
    timestamp = datetime.now().strftime("%Y%m%d")
    random_part = ''.join(random.choices(string.ascii_uppercase + string.digits, k=6))
    return f"SO-{timestamp}-{random_part}"


@router.post("/checkout", response_model=CheckoutResponse)
async def checkout(
    checkout_data: CheckoutRequest,
    user_id: str = Depends(get_current_user_id),
    db: AsyncSession = Depends(get_db)
):
    """
    Process checkout: Create order from cart and clear cart.
    """
    # Get cart items
    result = await db.execute(
        select(CartItem).where(CartItem.user_id == user_id)
    )
    cart_items = result.scalars().all()
    
    if not cart_items:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Cart is empty"
        )
    
    # Separate RFID and Generic items
    rfid_cart_items = [item for item in cart_items if item.nfc_tag_uid]
    generic_cart_items = [item for item in cart_items if not item.nfc_tag_uid]
    
    # ------------------------------------------------------------
    # PHASE 1: RESERVATION (LOCK & RESERVE)
    # ------------------------------------------------------------
    try:
        # A. Handle RFID Items (Specific Physical Units)
        rfid_uids = [item.nfc_tag_uid for item in rfid_cart_items]
        reserved_tags = []
        
        if rfid_uids:
            # Lock the tags
            result = await db.execute(
                select(RfidTag)
                .where(RfidTag.tag_uid.in_(rfid_uids))
                .with_for_update()
            )
            tags = result.scalars().all()
            tags_map = {t.tag_uid: t for t in tags}
            
            # Validate and Reserve
            for item in rfid_cart_items:
                tag = tags_map.get(item.nfc_tag_uid)
                if not tag:
                     raise HTTPException(
                        status_code=status.HTTP_404_NOT_FOUND,
                        detail=f"Item with Tag {item.nfc_tag_uid} not found"
                    )
                if tag.status != "available":
                     raise HTTPException(
                        status_code=status.HTTP_409_CONFLICT,
                        detail=f"Item {item.nfc_tag_uid} is {tag.status}. Cannot purchase."
                    )
                
                # Reserve it
                tag.status = "reserved"
                reserved_tags.append(tag)
        
        # B. Handle Generic Items (Stock Quantity)
        product_ids = sorted(list(set(item.product_id for item in generic_cart_items)))
        reserved_products = []
        
        if product_ids:
            result = await db.execute(
                select(Product)
                .where(Product.id.in_(product_ids))
                .order_by(Product.id)
                .with_for_update()
            )
            products_map = {p.id: p for p in result.scalars().all()}
            
            for item in generic_cart_items:
                product = products_map.get(item.product_id)
                if not product:
                    raise HTTPException(status_code=404, detail=f"Product {item.product_id} not found")
                
                if product.stock_quantity < item.quantity:
                     raise HTTPException(
                        status_code=status.HTTP_400_BAD_REQUEST,
                        detail=f"Insufficient stock for {product.name}"
                    )
                
                # Deduct stock (Reservation)
                product.stock_quantity -= item.quantity
                reserved_products.append((product, item.quantity)) # Track for rollback
                
        # Commit Reservation
        await db.commit()
        
    except HTTPException:
        await db.rollback()
        raise
    except Exception as e:
        await db.rollback()
        raise HTTPException(status_code=500, detail=str(e))

    # ------------------------------------------------------------
    # PHASE 2: PAYMENT PROCESSING
    # ------------------------------------------------------------
    payment_success = False
    try:
        # Simulate Payment Gateway Call
        # In real world: await payment_gateway.charge(...)
        if checkout_data.payment_method == "fail_test": # For testing rollback
            raise Exception("Payment Failed by User Request")
            
        payment_success = True
        
    except Exception as e:
        # ------------------------------------------------------------
        # PHASE 3B: ROLLBACK (IF PAYMENT FAILS)
        # ------------------------------------------------------------
        print(f"Payment Failed: {e}")
        
        # We need a new transaction since previous one was committed
        # Revert RFID tags
        if rfid_uids:
            result = await db.execute(
                select(RfidTag).where(RfidTag.tag_uid.in_(rfid_uids))
            )
            tags_to_revert = result.scalars().all()
            for tag in tags_to_revert:
                if tag.status == "reserved": # Only revert if we reserved it
                    tag.status = "available"
        
        # Revert Generic Stock
        if generic_cart_items:
             # Need to re-fetch to modify
            product_ids = sorted(list(set(item.product_id for item in generic_cart_items)))
            result = await db.execute(select(Product).where(Product.id.in_(product_ids)))
            products_map = {p.id: p for p in result.scalars().all()}
            
            for item in generic_cart_items:
                if item.product_id in products_map:
                    products_map[item.product_id].stock_quantity += item.quantity

        await db.commit()
        raise HTTPException(
            status_code=status.HTTP_402_PAYMENT_REQUIRED,
            detail="Payment failed. Items have been released."
        )

    # ------------------------------------------------------------
    # PHASE 3A: FINALIZATION (SUCCESS)
    # ------------------------------------------------------------
    # Need new transaction for Order creation
    
    # Calculate totals
    subtotal = sum(item.quantity * item.unit_price for item in cart_items)
    tax_amount = subtotal * TAX_RATE
    total_amount = subtotal + tax_amount
    
    # Create Order
    order = Order(
        order_number=generate_order_number(),
        user_id=user_id,
        store_id=checkout_data.store_id,
        store_name=checkout_data.store_name or "SoApp Store",
        subtotal=round(subtotal, 2),
        tax_amount=round(tax_amount, 2),
        discount_amount=0.0,
        total_amount=round(total_amount, 2),
        payment_method=checkout_data.payment_method,
        payment_status="completed",
        status=OrderStatus.PENDING,
        notes=checkout_data.notes,
    )
    db.add(order)
    await db.flush()
    
    # Create Order Items
    order_items = []
    
    # Helper to get product details (generic or rfid)
    # Re-fetch products to be safe or use what we have? 
    # We committed, so objects might be detached. Use IDs to verify.
    # Simpler: Just create OrderItems from CartItems details.
    
    for cart_item in cart_items:
        # We need product details (name, sku, image)
        # Fetch fresh or assume valid?
        # Let's fetch strictly to ensure data integrity
        result = await db.execute(select(Product).where(Product.id == cart_item.product_id))
        product = result.scalar_one_or_none()
        
        if product:
            order_item = OrderItem(
                order_id=order.id,
                product_id=product.id,
                product_name=product.name,
                product_sku=product.sku,
                product_image_url=product.image_url,
                quantity=cart_item.quantity,
                unit_price=cart_item.unit_price,
                subtotal=cart_item.quantity * cart_item.unit_price
            )
            db.add(order_item)
            order_items.append(order_item)

    # Finalize RFID Tags -> "sold"
    if rfid_uids:
        result = await db.execute(
             select(RfidTag).where(RfidTag.tag_uid.in_(rfid_uids))
        )
        tags_to_sold = result.scalars().all()
        for tag in tags_to_sold:
            tag.status = "sold"


    # Clear cart
    await db.execute(
        delete(CartItem).where(CartItem.user_id == user_id)
    )
    
    await db.commit()
    await db.refresh(order)
    
    # Build response
    return {
        "success": True,
        "message": "Order placed successfully! Walk out and enjoy.",
        "order": {
            "id": order.id,
            "order_number": order.order_number,
            "store_name": order.store_name,
            "subtotal": order.subtotal,
            "tax_amount": order.tax_amount,
            "discount_amount": order.discount_amount,
            "total_amount": order.total_amount,
            "payment_method": order.payment_method,
            "payment_status": order.payment_status,
            "status": order.status,
            "created_at": order.created_at,
            "completed_at": order.completed_at,
            "items": [
                {
                    "id": item.id,
                    "product_id": item.product_id,
                    "product_name": item.product_name,
                    "product_sku": item.product_sku,
                    "product_image_url": item.product_image_url,
                    "quantity": item.quantity,
                    "unit_price": item.unit_price,
                    "subtotal": item.subtotal
                }
                for item in order_items
            ]
        }
    }


@router.get("/", response_model=List[OrderSummary])
async def get_orders(
    user_id: str = Depends(get_current_user_id),
    db: AsyncSession = Depends(get_db)
):
    """
    Get user's order history.
    """
    result = await db.execute(
        select(Order)
        .where(Order.user_id == user_id)
        .order_by(Order.created_at.desc())
    )
    orders = result.scalars().all()
    
    order_summaries = []
    for order in orders:
        # Count items in order
        result = await db.execute(
            select(func.sum(OrderItem.quantity))
            .where(OrderItem.order_id == order.id)
        )
        item_count = result.scalar() or 0
        
        order_summaries.append({
            "id": order.id,
            "order_number": order.order_number,
            "store_name": order.store_name,
            "total_amount": order.total_amount,
            "item_count": item_count,
            "status": order.status,
            "created_at": order.created_at
        })
    
    return order_summaries


@router.get("/{order_id}", response_model=OrderResponse)
async def get_order_details(
    order_id: str,
    user_id: str = Depends(get_current_user_id),
    db: AsyncSession = Depends(get_db)
):
    """
    Get detailed order information.
    """
    result = await db.execute(
        select(Order).where(
            Order.id == order_id,
            Order.user_id == user_id
        )
    )
    order = result.scalar_one_or_none()
    
    if not order:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Order not found"
        )
    
    # Get order items
    result = await db.execute(
        select(OrderItem).where(OrderItem.order_id == order_id)
    )
    items = result.scalars().all()
    
    return {
        "id": order.id,
        "order_number": order.order_number,
        "store_name": order.store_name,
        "subtotal": order.subtotal,
        "tax_amount": order.tax_amount,
        "discount_amount": order.discount_amount,
        "total_amount": order.total_amount,
        "payment_method": order.payment_method,
        "payment_status": order.payment_status,
        "status": order.status,
        "created_at": order.created_at,
        "completed_at": order.completed_at,
        "items": items
    }
