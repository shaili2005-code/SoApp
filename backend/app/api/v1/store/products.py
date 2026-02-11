from fastapi import APIRouter, Depends, HTTPException, Query
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import desc, select, func, or_
from typing import Dict, Any, List, Optional
from pydantic import BaseModel
import uuid

from app.db.database import get_db
from app.api.v1 import auth
from app.models.product import Product
from app.models.store import Store
from app.api.v1.auth import get_current_user
from app.schemas.product import ProductResponse

router = APIRouter()

# Schema for creating/updating a product
class ProductCreate(BaseModel):
    name: str
    price: float
    stock_quantity: int
    category: Optional[str] = "General"
    sku: str
    description: Optional[str] = None
    
    # Optional fields
    nfc_tag_id: Optional[str] = None
    barcode: Optional[str] = None
    is_active: bool = True

@router.get("/", response_model=Dict[str, Any])
async def get_store_products(
    search: Optional[str] = None,
    category: Optional[str] = None,
    limit: int = 50,
    offset: int = 0,
    current_user: Any = Depends(get_current_user),
    db: AsyncSession = Depends(get_db)
):
    """Get all products for the authenticated store."""
    if current_user.role != "store":
        raise HTTPException(status_code=403, detail="Not authorized")
        
    result = await db.execute(select(Store).where(Store.email == current_user.email))
    store = result.scalar_one_or_none()
    if not store:
        raise HTTPException(status_code=404, detail="Store not found")
        
    query = select(Product).where(Product.store_id == store.id)
    
    if search:
        query = query.where(or_(Product.name.ilike(f"%{search}%"), Product.sku.ilike(f"%{search}%")))
        
    if category and category != 'All':
        query = query.where(Product.category == category)
    
    # Count total
    count_query = select(func.count(Product.id)).where(query.whereclause)
    total_res = await db.execute(count_query)
    total = total_res.scalar() or 0
        
    # Execute paginated query
    query = query.order_by(desc(Product.created_at)).offset(offset).limit(limit)
    result = await db.execute(query)
    products_db = result.scalars().all()
    
    # Serialize to Pydantic models
    products = [ProductResponse.model_validate(p) for p in products_db]
    
    return {
        "success": True, 
        "products": products,
        "total": total
    }

@router.post("/", response_model=Dict[str, Any])
async def create_store_product(
    product_in: ProductCreate,
    current_user: Any = Depends(get_current_user),
    db: AsyncSession = Depends(get_db)
):
    """Create a new product for the store."""
    if current_user.role != "store":
        raise HTTPException(status_code=403, detail="Not authorized")
        
    result = await db.execute(select(Store).where(Store.email == current_user.email))
    store = result.scalar_one_or_none()
    if not store:
        raise HTTPException(status_code=404, detail="Store not found")
        
    # Check if SKU exists
    result = await db.execute(select(Product).where(Product.sku == product_in.sku))
    existing_sku = result.scalar_one_or_none()
    if existing_sku:
        raise HTTPException(status_code=400, detail="SKU already exists")
        
    new_product = Product(
        name=product_in.name,
        price=product_in.price,
        stock_quantity=product_in.stock_quantity,
        category=product_in.category,
        sku=product_in.sku,
        description=product_in.description,
        store_id=store.id,
        is_active=product_in.is_active,
        nfc_tag_id=product_in.nfc_tag_id,
        barcode=product_in.barcode
    )
    
    db.add(new_product)
    await db.commit()
    await db.refresh(new_product)
    
    return {
        "success": True,
        "product": ProductResponse.model_validate(new_product),
        "message": "Product created successfully"
    }

@router.put("/{product_id}", response_model=Dict[str, Any])
async def update_store_product(
    product_id: str,
    product_in: ProductCreate,
    current_user: Any = Depends(get_current_user),
    db: AsyncSession = Depends(get_db)
):
    """Update an existing product."""
    if current_user.role != "store":
        raise HTTPException(status_code=403, detail="Not authorized")
        
    result = await db.execute(select(Store).where(Store.email == current_user.email))
    store = result.scalar_one_or_none()
    if not store:
        raise HTTPException(status_code=404, detail="Store not found")
        
    result = await db.execute(select(Product).where(Product.id == product_id, Product.store_id == store.id))
    product = result.scalar_one_or_none()
    if not product:
        raise HTTPException(status_code=404, detail="Product not found")
        
    # Update fields
    product.name = product_in.name
    product.price = product_in.price
    product.stock_quantity = product_in.stock_quantity
    product.category = product_in.category
    
    # Check SKU collision if changed
    if product.sku != product_in.sku:
        result = await db.execute(select(Product).where(Product.sku == product_in.sku))
        existing = result.scalar_one_or_none()
        if existing:
            raise HTTPException(status_code=400, detail="SKU already in use")
        product.sku = product_in.sku
        
    product.description = product_in.description
    product.nfc_tag_id = product_in.nfc_tag_id
    product.is_active = product_in.is_active
    
    await db.commit()
    await db.refresh(product)
    
    return {
        "success": True,
        "product": ProductResponse.model_validate(product),
        "message": "Product updated successfully"
    }

