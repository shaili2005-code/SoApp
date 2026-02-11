"""
Products endpoint - product listing and scanning.
"""

from fastapi import APIRouter, Depends, HTTPException, status, Query
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select, or_
from typing import Optional, List

from app.db.database import get_db
from app.models.product import Product
from app.schemas.product import (
    ProductResponse, ProductPublic, ProductScan, 
    ProductCreate, ProductUpdate
)
from app.core.security import get_current_user_id

router = APIRouter()


@router.get("/", response_model=List[ProductPublic])
async def list_products(
    category: Optional[str] = Query(None, description="Filter by category"),
    search: Optional[str] = Query(None, description="Search by name"),
    store_id: Optional[str] = Query(None, description="Filter by store"),
    limit: int = Query(50, le=100),
    offset: int = Query(0, ge=0),
    db: AsyncSession = Depends(get_db)
):
    """
    List all active products with optional filtering.
    """
    query = select(Product).where(Product.is_active == True)
    
    if category:
        query = query.where(Product.category == category)
    
    if search:
        query = query.where(Product.name.ilike(f"%{search}%"))
    
    if store_id:
        query = query.where(Product.store_id == store_id)
    
    query = query.offset(offset).limit(limit)
    
    result = await db.execute(query)
    products = result.scalars().all()
    
    return products


@router.get("/{product_id}", response_model=ProductResponse)
async def get_product(
    product_id: str,
    db: AsyncSession = Depends(get_db)
):
    """
    Get a specific product by ID.
    """
    result = await db.execute(
        select(Product).where(Product.id == product_id)
    )
    product = result.scalar_one_or_none()
    
    if not product:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Product not found"
        )
    
    return product


@router.post("/scan", response_model=ProductPublic)
async def scan_product(
    scan_data: ProductScan,
    db: AsyncSession = Depends(get_db)
):
    """
    Scan a product by NFC tag ID or barcode.
    Returns product info for adding to cart.
    """
    if not scan_data.tag_id and not scan_data.barcode:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Must provide either tag_id or barcode"
        )
    
    # Build query to find product
    conditions = []
    if scan_data.tag_id:
        conditions.append(Product.nfc_tag_id == scan_data.tag_id)
    if scan_data.barcode:
        conditions.append(Product.barcode == scan_data.barcode)
    
    result = await db.execute(
        select(Product).where(
            or_(*conditions),
            Product.is_active == True
        )
    )
    product = result.scalar_one_or_none()
    
    if not product:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Product not found. This item is not registered in our system."
        )
    
    if product.stock_quantity <= 0:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Product is out of stock"
        )
    
    return product


@router.get("/categories/list")
async def list_categories(
    db: AsyncSession = Depends(get_db)
):
    """
    Get all unique product categories.
    """
    result = await db.execute(
        select(Product.category).where(
            Product.category.isnot(None),
            Product.is_active == True
        ).distinct()
    )
    categories = [row[0] for row in result.all()]
    
    return {"categories": categories}


@router.get("/categories/by-store")
async def list_categories_by_store(
    store_id: str = Query(..., description="Store ID to filter categories"),
    db: AsyncSession = Depends(get_db),
):
    """
    Get unique product categories for a specific store.
    """
    result = await db.execute(
        select(Product.category).where(
            Product.category.isnot(None),
            Product.is_active == True,
            Product.store_id == store_id,
        ).distinct()
    )
    categories = [row[0] for row in result.all()]

    return {"categories": categories}
