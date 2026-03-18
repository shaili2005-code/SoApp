"""
Store RFID Tag Management API.
Store owners can register, list, remap, and delete RFID tags.
"""

from fastapi import APIRouter, Depends, HTTPException, Query
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select, func
from typing import Optional, Any

from app.db.database import get_db
from app.api.v1.auth import get_current_user
from app.models.rfid_tag import RfidTag
from app.models.product import Product
from app.models.store import Store
from app.schemas.rfid_tag import (
    RfidTagRegister, RfidTagBulkRegister, RfidTagRemap,
    RfidTagResponse, RfidTagListResponse,
)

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


@router.post("/register", response_model=dict)
async def register_rfid_tag(
    data: RfidTagRegister,
    current_user: Any = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
):
    """Register a single RFID tag mapped to a product SKU."""
    store = await _get_store_for_user(current_user, db)

    # Check UID uniqueness
    existing = await db.execute(
        select(RfidTag).where(RfidTag.tag_uid == data.uid)
    )
    if existing.scalar_one_or_none():
        raise HTTPException(status_code=400, detail="RFID UID already registered")

    # Lookup product by SKU in this store
    result = await db.execute(
        select(Product).where(Product.sku == data.sku, Product.store_id == store.id)
    )
    product = result.scalar_one_or_none()
    if not product:
        raise HTTPException(status_code=404, detail=f"Product with SKU '{data.sku}' not found in your store")

    tag = RfidTag(
        tag_uid=data.uid,
        product_id=product.id,
        sku=data.sku,
        store_id=store.id,
        status="active",
    )
    db.add(tag)
    await db.commit()
    await db.refresh(tag)

    return {
        "success": True,
        "message": f"RFID tag {data.uid} mapped to {product.name} ({data.sku})",
        "tag": {
            "id": tag.id,
            "uid": tag.tag_uid,
            "sku": tag.sku,
            "product_id": tag.product_id,
            "product_name": product.name,
            "store_id": tag.store_id,
            "status": tag.status,
        },
    }


@router.post("/bulk-register", response_model=dict)
async def bulk_register_rfid_tags(
    data: RfidTagBulkRegister,
    current_user: Any = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
):
    """Register multiple RFID tags at once."""
    store = await _get_store_for_user(current_user, db)

    registered = []
    errors = []

    for item in data.tags:
        # Check UID uniqueness
        existing = await db.execute(
            select(RfidTag).where(RfidTag.tag_uid == item.uid)
        )
        if existing.scalar_one_or_none():
            errors.append({"uid": item.uid, "error": "UID already registered"})
            continue

        # Lookup product
        result = await db.execute(
            select(Product).where(Product.sku == item.sku, Product.store_id == store.id)
        )
        product = result.scalar_one_or_none()
        if not product:
            errors.append({"uid": item.uid, "error": f"SKU '{item.sku}' not found"})
            continue

        tag = RfidTag(
            tag_uid=item.uid,
            product_id=product.id,
            sku=item.sku,
            store_id=store.id,
            status="active",
        )
        db.add(tag)
        registered.append({"uid": item.uid, "sku": item.sku, "product_name": product.name})

    await db.commit()

    return {
        "success": True,
        "registered_count": len(registered),
        "error_count": len(errors),
        "registered": registered,
        "errors": errors,
    }


@router.get("/tags", response_model=dict)
async def list_rfid_tags(
    status: Optional[str] = Query(None, description="Filter: active, sold, damaged"),
    sku: Optional[str] = Query(None),
    limit: int = Query(100, ge=1, le=500),
    offset: int = Query(0, ge=0),
    current_user: Any = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
):
    """List all RFID tags for this store."""
    store = await _get_store_for_user(current_user, db)

    query = select(RfidTag).where(RfidTag.store_id == store.id)

    if status:
        query = query.where(RfidTag.status == status)
    if sku:
        query = query.where(RfidTag.sku == sku)

    # Count
    count_q = select(func.count(RfidTag.id)).where(RfidTag.store_id == store.id)
    if status:
        count_q = count_q.where(RfidTag.status == status)
    if sku:
        count_q = count_q.where(RfidTag.sku == sku)
    total = (await db.execute(count_q)).scalar() or 0

    result = await db.execute(query.offset(offset).limit(limit))
    tags = result.scalars().all()

    # Enrich with product names
    tag_list = []
    for t in tags:
        prod = await db.execute(select(Product.name).where(Product.id == t.product_id))
        pname = prod.scalar_one_or_none() or "Unknown"
        tag_list.append({
            "id": t.id,
            "uid": t.tag_uid,
            "product_id": t.product_id,
            "product_name": pname,
            "sku": t.sku,
            "store_id": t.store_id,
            "status": t.status,
            "created_at": t.created_at.isoformat() if t.created_at else None,
        })

    return {"tags": tag_list, "total": total}


@router.put("/tags/{tag_id}", response_model=dict)
async def remap_rfid_tag(
    tag_id: str,
    data: RfidTagRemap,
    current_user: Any = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
):
    """Remap an RFID tag to a different product SKU."""
    store = await _get_store_for_user(current_user, db)

    result = await db.execute(
        select(RfidTag).where(RfidTag.id == tag_id, RfidTag.store_id == store.id)
    )
    tag = result.scalar_one_or_none()
    if not tag:
        raise HTTPException(status_code=404, detail="RFID tag not found")
    if tag.status == "sold":
        raise HTTPException(status_code=400, detail="Cannot remap a sold tag")

    # Lookup new product
    result = await db.execute(
        select(Product).where(Product.sku == data.new_sku, Product.store_id == store.id)
    )
    product = result.scalar_one_or_none()
    if not product:
        raise HTTPException(status_code=404, detail=f"Product with SKU '{data.new_sku}' not found")

    tag.product_id = product.id
    tag.sku = data.new_sku
    await db.commit()

    return {
        "success": True,
        "message": f"Tag {tag.tag_uid} remapped to {product.name} ({data.new_sku})",
    }


@router.delete("/tags/{tag_id}", response_model=dict)
async def delete_rfid_tag(
    tag_id: str,
    current_user: Any = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
):
    """Delete an RFID tag mapping."""
    store = await _get_store_for_user(current_user, db)

    result = await db.execute(
        select(RfidTag).where(RfidTag.id == tag_id, RfidTag.store_id == store.id)
    )
    tag = result.scalar_one_or_none()
    if not tag:
        raise HTTPException(status_code=404, detail="RFID tag not found")

    await db.delete(tag)
    await db.commit()

    return {"success": True, "message": f"Tag {tag.tag_uid} deleted"}
