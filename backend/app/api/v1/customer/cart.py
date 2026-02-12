"""
Cart endpoint - shopping cart management.
"""

from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select, delete, or_
from typing import List

from app.db.database import get_db
from app.models.cart import CartItem
from app.models.product import Product
from app.schemas.cart import (
    CartResponse, CartItemResponse, CartItemAdd, 
    CartItemUpdate, AddToCartRequest
)
from app.core.security import get_current_user_id

router = APIRouter()

# Tax rate (can be configured per store)
TAX_RATE = 0.08  # 8%


def calculate_cart_totals(items: List[CartItem]) -> dict:
    """Calculate cart totals."""
    subtotal = sum(item.quantity * item.unit_price for item in items)
    tax_amount = subtotal * TAX_RATE
    total = subtotal + tax_amount
    
    return {
        "subtotal": round(subtotal, 2),
        "tax_amount": round(tax_amount, 2),
        "total": round(total, 2)
    }


@router.get("/", response_model=CartResponse)
async def get_cart(
    user_id: str = Depends(get_current_user_id),
    db: AsyncSession = Depends(get_db)
):
    """
    Get the current user's shopping cart.
    """
    result = await db.execute(
        select(CartItem)
        .where(CartItem.user_id == user_id)
        .order_by(CartItem.added_at.desc())
    )
    items = result.scalars().all()
    
    totals = calculate_cart_totals(items)
    
    # Build response with product info
    cart_items = []
    for item in items:
        cart_items.append({
            "id": item.id,
            "product_id": item.product_id,
            "quantity": item.quantity,
            "unit_price": item.unit_price,
            "subtotal": item.quantity * item.unit_price,
            "added_at": item.added_at,
            "product": item.product
        })
    
    return {
        "items": cart_items,
        "item_count": sum(item.quantity for item in items),
        **totals
    }


@router.post("/add", response_model=CartItemResponse)
async def add_to_cart(
    cart_data: AddToCartRequest,
    user_id: str = Depends(get_current_user_id),
    db: AsyncSession = Depends(get_db)
):
    """
    Add a product to cart by ID, NFC tag, or barcode.
    If product already in cart, increments quantity.
    """
    # Find the product
    product = None
    
    if cart_data.product_id:
        result = await db.execute(
            select(Product).where(Product.id == cart_data.product_id)
        )
        product = result.scalar_one_or_none()
    
    elif cart_data.nfc_tag_id or cart_data.barcode:
        conditions = []
        if cart_data.nfc_tag_id:
            conditions.append(Product.nfc_tag_id == cart_data.nfc_tag_id)
        if cart_data.barcode:
            conditions.append(Product.barcode == cart_data.barcode)
        
        result = await db.execute(
            select(Product).where(or_(*conditions))
        )
        product = result.scalar_one_or_none()
    
    if not product:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Product not found"
        )
    
    if not product.is_active:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Product is not available"
        )
    
    # ENFORCE SINGLE STORE POLICY
    # Check if user has items from another store
    stmt = (
        select(Product.store_id)
        .join(CartItem, CartItem.product_id == Product.id)
        .where(CartItem.user_id == user_id)
        .limit(1)
    )
    result = await db.execute(stmt)
    current_store_id = result.scalar_one_or_none()
    
    if current_store_id and current_store_id != product.store_id:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Cannot add items from different stores. Please clear your cart first."
        )
    
    # Check if product already in cart
    # LOGIC BRANCH: RFID vs Generic
    if cart_data.nfc_tag_id:
        # RFID Item: MUST be unique in cart (physical item)
        # Check if this specific UID is already in cart
        uid_check = await db.execute(
            select(CartItem).where(
                CartItem.user_id == user_id,
                CartItem.nfc_tag_uid == cart_data.nfc_tag_id
            )
        )
        if uid_check.scalar_one_or_none():
             raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="This item is already in your cart."
            )
            
        # Create new item (quantity always 1 for unique RFID)
        price = product.discount_price if product.discount_price else product.price
        cart_item = CartItem(
            user_id=user_id,
            product_id=product.id,
            nfc_tag_uid=cart_data.nfc_tag_id, # Store specific UID
            quantity=1,
            unit_price=price
        )
        db.add(cart_item)
        
    else:
        # Generic Item: Aggregate
        result = await db.execute(
            select(CartItem).where(
                CartItem.user_id == user_id,
                CartItem.product_id == product.id,
                CartItem.nfc_tag_uid == None # Only aggregate items without specific UID
            )
        )
        existing_item = result.scalar_one_or_none()
        
        if existing_item:
            # Update quantity
            existing_item.quantity += cart_data.quantity
            cart_item = existing_item
        else:
            # Create new cart item
            price = product.discount_price if product.discount_price else product.price
            
            cart_item = CartItem(
                user_id=user_id,
                product_id=product.id,
                quantity=cart_data.quantity,
                unit_price=price
            )
            db.add(cart_item)
    
    await db.commit()
    await db.refresh(cart_item)
    
    return {
        "id": cart_item.id,
        "product_id": cart_item.product_id,
        "quantity": cart_item.quantity,
        "unit_price": cart_item.unit_price,
        "subtotal": cart_item.quantity * cart_item.unit_price,
        "added_at": cart_item.added_at,
        "product": product
    }


@router.put("/update/{item_id}", response_model=CartItemResponse)
async def update_cart_item(
    item_id: str,
    update_data: CartItemUpdate,
    user_id: str = Depends(get_current_user_id),
    db: AsyncSession = Depends(get_db)
):
    """
    Update quantity of a cart item.
    """
    result = await db.execute(
        select(CartItem).where(
            CartItem.id == item_id,
            CartItem.user_id == user_id
        )
    )
    cart_item = result.scalar_one_or_none()
    
    if not cart_item:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Cart item not found"
        )
    
    cart_item.quantity = update_data.quantity
    await db.commit()
    await db.refresh(cart_item)
    
    return {
        "id": cart_item.id,
        "product_id": cart_item.product_id,
        "quantity": cart_item.quantity,
        "unit_price": cart_item.unit_price,
        "subtotal": cart_item.quantity * cart_item.unit_price,
        "added_at": cart_item.added_at,
        "product": cart_item.product
    }


@router.delete("/remove/{item_id}")
async def remove_from_cart(
    item_id: str,
    user_id: str = Depends(get_current_user_id),
    db: AsyncSession = Depends(get_db)
):
    """
    Remove an item from cart.
    """
    result = await db.execute(
        select(CartItem).where(
            CartItem.id == item_id,
            CartItem.user_id == user_id
        )
    )
    cart_item = result.scalar_one_or_none()
    
    if not cart_item:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Cart item not found"
        )
    
    await db.delete(cart_item)
    await db.commit()
    
    return {"message": "Item removed from cart"}


@router.delete("/clear")
async def clear_cart(
    user_id: str = Depends(get_current_user_id),
    db: AsyncSession = Depends(get_db)
):
    """
    Clear all items from cart.
    """
    await db.execute(
        delete(CartItem).where(CartItem.user_id == user_id)
    )
    await db.commit()
    
    return {"message": "Cart cleared"}
