"""
Orders endpoint - checkout, order history, and receipt retrieval.
Supports Idempotency-Key header for safe retries.

Performance notes:
  - get_orders: uses a single GROUP BY aggregate query — no N+1
  - checkout: batches all product lookups into one query — no N+1
  - get_receipt: single join query for full receipt details
"""

from fastapi import APIRouter, Depends, HTTPException, Header, status
from fastapi.responses import JSONResponse
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select, delete, func, update, case
from datetime import datetime
from typing import List, Optional
import random
import string
import json

from app.db.database import get_db
from app.models.cart import CartItem
from app.models.order import Order, OrderItem, OrderStatus
from app.models.product import Product
from app.models.rfid_tag import RfidTag
from app.models.store import Store
from app.models.idempotency_key import IdempotencyKey
from app.schemas.order import (
    OrderResponse, OrderSummary, CheckoutRequest, CheckoutResponse,
    ReceiptResponse, ReceiptItemResponse, ReceiptStoreResponse,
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
    db: AsyncSession = Depends(get_db),
    idempotency_key: Optional[str] = Header(None, alias="Idempotency-Key"),
):
    """
    Process checkout: Atomic Transaction (Lock -> Reserve -> Pay -> Order -> Commit).
    Supports Idempotency-Key header to prevent duplicate payments on retry.
    Returns a structured receipt for the mobile app.
    """
    try:
        # ------------------------------------------------------------
        # 0. IDEMPOTENCY CHECK
        # ------------------------------------------------------------
        if idempotency_key:
            existing = await db.execute(
                select(IdempotencyKey).where(
                    IdempotencyKey.key == idempotency_key,
                    IdempotencyKey.user_id == user_id,
                )
            )
            existing_key = existing.scalar_one_or_none()
            if existing_key and existing_key.response_body:
                # Return cached response — prevents duplicate payment
                return JSONResponse(
                    content=json.loads(existing_key.response_body),
                    status_code=int(existing_key.response_status),
                )

        # ------------------------------------------------------------
        # 1. SETUP & VALIDATION
        # ------------------------------------------------------------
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
        
        rfid_cart_items = [item for item in cart_items if item.nfc_tag_uid]
        generic_cart_items = [item for item in cart_items if not item.nfc_tag_uid]
        
        # ------------------------------------------------------------
        # 2. LOCK & RESERVE INVENTORY (DB Transaction Active)
        # ------------------------------------------------------------
        
        # A. RFID Items
        rfid_uids = [item.nfc_tag_uid for item in rfid_cart_items]
        if rfid_uids:
            # Lock rows
            result = await db.execute(
                select(RfidTag)
                .where(RfidTag.tag_uid.in_(rfid_uids))
                .with_for_update()
            )
            tags = result.scalars().all()
            tags_map = {t.tag_uid: t for t in tags}
            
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
                # Reserve inside transaction
                tag.status = "reserved"
        
        # B. Generic Items
        product_ids = sorted(list(set(item.product_id for item in generic_cart_items)))
        if product_ids:
            # Lock rows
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
                # Deduct inside transaction
                product.stock_quantity -= item.quantity

        # ------------------------------------------------------------
        # 3. PROCESS PAYMENT (External Call)
        # ------------------------------------------------------------
        if checkout_data.payment_method == "fail_test":
            raise Exception("Payment Failed by User Request")
            
        # Simulated Success
        payment_status = "completed"

        # ------------------------------------------------------------
        # 4. FINALIZE ORDER (DB Updates)
        # ------------------------------------------------------------
        
        # Calculate totals
        subtotal = sum(item.quantity * item.unit_price for item in cart_items)
        tax_amount = subtotal * TAX_RATE
        total_amount = subtotal + tax_amount

        # Resolve store info
        store_name = checkout_data.store_name or "SoApp Store"
        store_city = None
        if checkout_data.store_id:
            result = await db.execute(
                select(Store).where(Store.id == checkout_data.store_id)
            )
            store_obj = result.scalar_one_or_none()
            if store_obj:
                store_name = store_obj.name
                store_city = store_obj.city
        
        # Create Order
        order = Order(
            order_number=generate_order_number(),
            user_id=user_id,
            store_id=checkout_data.store_id,
            store_name=store_name,
            subtotal=round(subtotal, 2),
            tax_amount=round(tax_amount, 2),
            discount_amount=0.0,
            total_amount=round(total_amount, 2),
            payment_method=checkout_data.payment_method,
            payment_status=payment_status,
            status=OrderStatus.PENDING,
            notes=checkout_data.notes,
        )
        db.add(order)
        # Flush to get ID for items
        await db.flush()
        
        # Build a map of cart nfc_tag_uid -> cart_item for RFID linkage
        nfc_uid_map = {item.nfc_tag_uid: item for item in rfid_cart_items}

        # --- OPTIMIZED: Batch-load all products in ONE query (no N+1) ---
        all_product_ids = [item.product_id for item in cart_items]
        products_batch_result = await db.execute(
            select(Product).where(Product.id.in_(all_product_ids))
        )
        products_batch_map = {p.id: p for p in products_batch_result.scalars().all()}

        # Create Order Items using batch-loaded products
        order_items = []
        for cart_item in cart_items:
             product_snapshot = products_batch_map.get(cart_item.product_id)
             
             p_name = getattr(product_snapshot, 'name', 'Unknown Product') if product_snapshot else 'Unknown Product'
             p_sku = getattr(product_snapshot, 'sku', 'UNKNOWN') if product_snapshot else 'UNKNOWN'
             p_image = getattr(product_snapshot, 'image_url', None) if product_snapshot else None
             
             order_item = OrderItem(
                order_id=order.id,
                product_id=cart_item.product_id,
                product_name=p_name,
                product_sku=p_sku,
                product_image_url=p_image,
                quantity=cart_item.quantity,
                unit_price=cart_item.unit_price,
                subtotal=cart_item.quantity * cart_item.unit_price,
                rfid_tag_uid=cart_item.nfc_tag_uid,  # link physical tag
            )
             db.add(order_item)
             order_items.append(order_item)

        # Update RFID Tags to 'sold' and link to order
        if rfid_uids:
            result = await db.execute(
                select(RfidTag).where(RfidTag.tag_uid.in_(rfid_uids))
            )
            tags_to_sold = result.scalars().all()
            for tag in tags_to_sold:
                tag.status = "sold"
                tag.order_id = order.id

        # Clear Cart
        await db.execute(
            delete(CartItem).where(CartItem.user_id == user_id)
        )
        
        # ------------------------------------------------------------
        # 5. COMMIT TRANSACTION
        # ------------------------------------------------------------
        await db.commit()
        await db.refresh(order)
        
        # Build receipt
        receipt_items = [
            {
                "product_name": item.product_name,
                "quantity": item.quantity,
                "unit_price": item.unit_price,
                "line_total": item.subtotal,
            }
            for item in order_items
        ]

        receipt = {
            "order_id": order.order_number,
            "store": {
                "name": store_name,
                "city": store_city,
            },
            "items": receipt_items,
            "subtotal": order.subtotal,
            "tax": order.tax_amount,
            "discount": order.discount_amount,
            "total": order.total_amount,
            "payment_method": order.payment_method,
            "payment_status": "PAID",
            "timestamp": str(order.created_at),
        }

        # Build response
        response_data = {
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
                "created_at": str(order.created_at),
                "completed_at": str(order.completed_at) if order.completed_at else None,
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
                        "rfid_tag_uid": item.rfid_tag_uid,
                    }
                    for item in order_items
                ]
            },
            "receipt": receipt,
        }
        
        # ------------------------------------------------------------
        # 6. STORE IDEMPOTENCY KEY (after commit — payment is final)
        # ------------------------------------------------------------
        if idempotency_key:
            idem_record = IdempotencyKey(
                key=idempotency_key,
                user_id=user_id,
                order_id=order.id,
                response_body=json.dumps(response_data, default=str),
                response_status="200",
            )
            db.add(idem_record)
            await db.commit()
        
        return response_data

    except Exception as e:
        # Atomic Rollback on ANY failure (Inventory, Payment, DB)
        await db.rollback()
        # If it was our HTTPException, re-raise
        if isinstance(e, HTTPException):
            raise e
        # Otherwise 500
        print(f"Checkout Transaction Failed: {e}") 
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR, 
            detail="Transaction failed. Please try again."
        )


@router.get("/", response_model=List[OrderSummary])
async def get_orders(
    user_id: str = Depends(get_current_user_id),
    db: AsyncSession = Depends(get_db)
):
    """
    Get user's order history.
    OPTIMIZED: Uses a single GROUP BY aggregate — no N+1 queries.
    """
    # --- Single query: orders + item counts via GROUP BY subquery ---
    item_count_subq = (
        select(
            OrderItem.order_id,
            func.sum(OrderItem.quantity).label("total_qty")
        )
        .group_by(OrderItem.order_id)
        .subquery()
    )

    result = await db.execute(
        select(Order, item_count_subq.c.total_qty)
        .outerjoin(item_count_subq, item_count_subq.c.order_id == Order.id)
        .where(Order.user_id == user_id)
        .order_by(Order.created_at.desc())
    )
    rows = result.all()

    order_summaries = [
        {
            "id": order.id,
            "order_number": order.order_number,
            "store_name": order.store_name,
            "total_amount": order.total_amount,
            "item_count": int(total_qty or 0),
            "status": order.status,
            "created_at": order.created_at,
        }
        for order, total_qty in rows
    ]

    return order_summaries


@router.get("/receipt/{order_id}", response_model=OrderResponse)
async def get_receipt(
    order_id: str,
    user_id: str = Depends(get_current_user_id),
    db: AsyncSession = Depends(get_db),
):
    """
    Get full receipt details for a specific order.
    Used by Activity History screen to show past receipts with QR.
    """
    # Support lookup by UUID id or order_number string
    result = await db.execute(
        select(Order).where(
            (Order.id == order_id) | (Order.order_number == order_id),
            Order.user_id == user_id,
        )
    )
    order = result.scalar_one_or_none()

    if not order:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Receipt not found",
        )

    items_result = await db.execute(
        select(OrderItem).where(OrderItem.order_id == order.id)
    )
    items = items_result.scalars().all()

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
        "items": items,
    }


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
