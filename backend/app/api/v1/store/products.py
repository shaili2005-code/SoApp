"""
Store Products API — CRUD + image upload for store owners.

Routes:
    GET    /store/products/             — list products for THIS store
    POST   /store/products/             — create product (with optional image_url)
    PUT    /store/products/{id}         — update product details
    DELETE /store/products/{id}         — delete product
    POST   /store/products/{id}/image   — upload product image (multipart/form-data)
"""

import uuid
import os
import shutil
from pathlib import Path
from typing import Dict, Any, List, Optional

from fastapi import APIRouter, Depends, HTTPException, Query, File, UploadFile
from fastapi.requests import Request
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import desc, select, func, or_
from pydantic import BaseModel

from app.db.database import get_db
from app.api.v1.auth import get_current_user
from app.models.product import Product
from app.models.store import Store
from app.schemas.product import ProductResponse

router = APIRouter()

# ── Constants ──────────────────────────────────────────────────
UPLOAD_DIR = Path("static/uploads/products")
ALLOWED_IMAGE_TYPES = {"image/jpeg", "image/jpg", "image/png", "image/webp"}
MAX_IMAGE_SIZE_MB = 5
MAX_IMAGE_BYTES = MAX_IMAGE_SIZE_MB * 1024 * 1024


# ── Schemas ──────────────────────────────────────────────────
class ProductCreateSchema(BaseModel):
    """Schema for creating/updating a product."""
    name: str
    price: float
    stock_quantity: int
    category: Optional[str] = "General"
    sku: str
    description: Optional[str] = None
    image_url: Optional[str] = None   # Optional direct URL (e.g. from CDN)
    nfc_tag_id: Optional[str] = None
    barcode: Optional[str] = None
    is_active: bool = True


# ── Helper: get store for current user ─────────────────────────
async def _get_owner_store(current_user, db: AsyncSession) -> Store:
    """Fetch the store owned by the authenticated store user."""
    if current_user.role != "store":
        raise HTTPException(status_code=403, detail="Not authorized — store role required")
    result = await db.execute(select(Store).where(Store.email == current_user.email))
    store = result.scalar_one_or_none()
    if not store:
        raise HTTPException(status_code=404, detail="Store account not found")
    return store


# ── GET /products/ ─────────────────────────────────────────────
@router.get("/", response_model=Dict[str, Any])
async def get_store_products(
    search: Optional[str] = None,
    category: Optional[str] = None,
    limit: int = 50,
    offset: int = 0,
    current_user: Any = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
):
    """Get all products for the authenticated store."""
    store = await _get_owner_store(current_user, db)

    query = select(Product).where(Product.store_id == store.id)

    if search:
        query = query.where(
            or_(Product.name.ilike(f"%{search}%"), Product.sku.ilike(f"%{search}%"))
        )
    if category and category != "All":
        query = query.where(Product.category == category)

    # Count
    count_q = select(func.count(Product.id)).where(Product.store_id == store.id)
    if search:
        count_q = count_q.where(
            or_(Product.name.ilike(f"%{search}%"), Product.sku.ilike(f"%{search}%"))
        )
    if category and category != "All":
        count_q = count_q.where(Product.category == category)

    total = (await db.execute(count_q)).scalar() or 0

    query = query.order_by(desc(Product.created_at)).offset(offset).limit(limit)
    result = await db.execute(query)
    products = [ProductResponse.model_validate(p) for p in result.scalars().all()]

    return {"success": True, "products": products, "total": total}


# ── POST /products/ ────────────────────────────────────────────
@router.post("/", response_model=Dict[str, Any])
async def create_store_product(
    product_in: ProductCreateSchema,
    current_user: Any = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
):
    """Create a new product for the store."""
    store = await _get_owner_store(current_user, db)

    # Check SKU uniqueness
    existing = (await db.execute(select(Product).where(Product.sku == product_in.sku))).scalar_one_or_none()
    if existing:
        raise HTTPException(status_code=400, detail="SKU already exists")

    new_product = Product(
        name=product_in.name,
        price=product_in.price,
        stock_quantity=product_in.stock_quantity,
        category=product_in.category,
        sku=product_in.sku,
        description=product_in.description,
        image_url=product_in.image_url,
        store_id=store.id,
        is_active=product_in.is_active,
        nfc_tag_id=product_in.nfc_tag_id,
        barcode=product_in.barcode,
    )
    db.add(new_product)
    await db.commit()
    await db.refresh(new_product)

    return {
        "success": True,
        "product": ProductResponse.model_validate(new_product),
        "message": "Product created successfully",
    }


# ── PUT /products/{product_id} ─────────────────────────────────
@router.put("/{product_id}", response_model=Dict[str, Any])
async def update_store_product(
    product_id: str,
    product_in: ProductCreateSchema,
    current_user: Any = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
):
    """Update an existing product."""
    store = await _get_owner_store(current_user, db)

    result = await db.execute(
        select(Product).where(Product.id == product_id, Product.store_id == store.id)
    )
    product = result.scalar_one_or_none()
    if not product:
        raise HTTPException(status_code=404, detail="Product not found")

    # Check SKU collision if changed
    if product.sku != product_in.sku:
        existing = (await db.execute(select(Product).where(Product.sku == product_in.sku))).scalar_one_or_none()
        if existing:
            raise HTTPException(status_code=400, detail="SKU already in use")

    # Update fields
    product.name = product_in.name
    product.price = product_in.price
    product.stock_quantity = product_in.stock_quantity
    product.category = product_in.category
    product.sku = product_in.sku
    product.description = product_in.description
    product.nfc_tag_id = product_in.nfc_tag_id
    product.is_active = product_in.is_active
    # Only override image_url if explicitly provided (allow None to clear, use empty string to skip)
    if product_in.image_url is not None:
        product.image_url = product_in.image_url

    await db.commit()
    await db.refresh(product)

    return {
        "success": True,
        "product": ProductResponse.model_validate(product),
        "message": "Product updated successfully",
    }


# ── DELETE /products/{product_id} ─────────────────────────────
@router.delete("/{product_id}", response_model=Dict[str, Any])
async def delete_store_product(
    product_id: str,
    current_user: Any = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
):
    """Delete a product (soft delete — marks inactive)."""
    store = await _get_owner_store(current_user, db)

    result = await db.execute(
        select(Product).where(Product.id == product_id, Product.store_id == store.id)
    )
    product = result.scalar_one_or_none()
    if not product:
        raise HTTPException(status_code=404, detail="Product not found")

    product.is_active = False
    await db.commit()

    return {"success": True, "message": f"Product '{product.name}' deactivated"}


# ── POST /products/{product_id}/image ─────────────────────────
@router.post("/{product_id}/image", response_model=Dict[str, Any])
async def upload_product_image(
    product_id: str,
    file: UploadFile = File(..., description="Product image (JPEG/PNG/WebP, max 5 MB)"),
    current_user: Any = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
    request: Request = None,
):
    """
    Upload or replace a product image.
    Accepts multipart/form-data with a 'file' field.
    Stores image locally under static/uploads/products/.
    Returns the full image URL.
    """
    store = await _get_owner_store(current_user, db)

    result = await db.execute(
        select(Product).where(Product.id == product_id, Product.store_id == store.id)
    )
    product = result.scalar_one_or_none()
    if not product:
        raise HTTPException(status_code=404, detail="Product not found")

    # ── Validate file type ──
    if file.content_type not in ALLOWED_IMAGE_TYPES:
        raise HTTPException(
            status_code=400,
            detail=f"Invalid file type '{file.content_type}'. Allowed: JPEG, PNG, WebP",
        )

    # ── Read and validate size ──
    contents = await file.read()
    if len(contents) > MAX_IMAGE_BYTES:
        raise HTTPException(
            status_code=400,
            detail=f"Image too large ({len(contents) // 1024 // 1024} MB). Max: {MAX_IMAGE_SIZE_MB} MB",
        )

    # ── Save file ──
    UPLOAD_DIR.mkdir(parents=True, exist_ok=True)
    ext = file.filename.rsplit(".", 1)[-1] if "." in (file.filename or "") else "jpg"
    filename = f"{product_id}_{uuid.uuid4().hex[:8]}.{ext}"
    save_path = UPLOAD_DIR / filename

    # Remove old image file if it was a local upload
    if product.image_url and "/static/uploads/products/" in product.image_url:
        old_filename = product.image_url.split("/")[-1]
        old_path = UPLOAD_DIR / old_filename
        if old_path.exists():
            old_path.unlink()

    with open(save_path, "wb") as f:
        f.write(contents)

    # ── Build URL ──
    # Use request base URL if available, otherwise use relative path
    if request:
        base_url = str(request.base_url).rstrip("/")
        image_url = f"{base_url}/static/uploads/products/{filename}"
    else:
        image_url = f"/static/uploads/products/{filename}"

    # ── Update product ──
    product.image_url = image_url
    await db.commit()

    return {
        "success": True,
        "image_url": image_url,
        "message": "Image uploaded successfully",
    }
