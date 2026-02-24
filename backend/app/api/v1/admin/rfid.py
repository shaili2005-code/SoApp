"""
Admin RFID Management API.
Allows admins to view and manage all RFID tags across the system.
"""

from fastapi import APIRouter, Depends, HTTPException, Query
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select, func, desc
from typing import Optional, Any
from datetime import datetime

from app.db.database import get_db
from app.core.security import require_admin
from app.models.rfid_tag import RfidTag
from app.models.product import Product
from app.models.store import Store
from app.models.user import User

router = APIRouter()


@router.get("/tags", response_model=dict)
async def list_all_rfid_tags(
    status: Optional[str] = Query(None, description="Filter: active, sold, damaged, inactive"),
    search: Optional[str] = Query(None, description="Search by UID, SKU, or Product Name"),
    limit: int = Query(50, ge=1, le=100),
    offset: int = Query(0, ge=0),
    current_admin: Any = Depends(require_admin),
    db: AsyncSession = Depends(get_db),
):
    """List all RFID tags in the system."""
    
    # Base query joining Product and Store for context
    query = (
        select(RfidTag, Product.name, Store.name, Store.id)
        .outerjoin(Product, RfidTag.product_id == Product.id)
        .outerjoin(Store, RfidTag.store_id == Store.id)
    )

    # Filters
    if status:
        query = query.where(RfidTag.status == status)
    
    if search:
        search_term = f"%{search}%"
        query = query.where(
            (RfidTag.tag_uid.ilike(search_term)) |
            (RfidTag.sku.ilike(search_term)) |
            (Product.name.ilike(search_term))
        )

    # Count total
    count_q = select(func.count(RfidTag.id))
    # We need to replicate joins/filters for accurate count if filtering
    if status or search:
        count_q = (
            select(func.count(RfidTag.id))
            .outerjoin(Product, RfidTag.product_id == Product.id)
        )
        if status:
            count_q = count_q.where(RfidTag.status == status)
        if search:
            search_term = f"%{search}%"
            count_q = count_q.where(
                (RfidTag.tag_uid.ilike(search_term)) |
                (RfidTag.sku.ilike(search_term)) |
                (Product.name.ilike(search_term))
            )
            
    total = (await db.execute(count_q)).scalar() or 0

    # Execute main query
    result = await db.execute(
        query.order_by(desc(RfidTag.created_at))
        .offset(offset)
        .limit(limit)
    )
    rows = result.all()

    tags_list = []
    for row in rows:
        tag, product_name, store_name, store_id = row
        
        # Determine "Linked Entity" display
        linked_to = "—"
        type_label = "Unassigned"
        
        if tag.product_id:
            linked_to = product_name or "Unknown Product"
            type_label = "Product"
        elif tag.user_id:
            # Fetch user name if needed, or just show ID for now
            # For performance, maybe we should join User too, but let's see.
            # Assuming tags are mostly products for now.
            linked_to = "User" # Placeholder
            type_label = "User"

        tags_list.append({
            "id": tag.tag_uid,  # Display UID as the main ID
            "db_id": tag.id,
            "type": type_label,
            "linkedTo": linked_to,
            "sku": tag.sku,
            "store_name": store_name or "Unknown Store",
            "store_id": store_id,
            "status": tag.status,
            "lastScanned": tag.updated_at.isoformat() if tag.updated_at else None,
            "created_at": tag.created_at.isoformat() if tag.created_at else None,
        })

    return {
        "tags": tags_list,
        "total": total,
        "limit": limit,
        "offset": offset
    }


@router.delete("/tags/{tag_id}", response_model=dict)
async def admin_delete_tag(
    tag_id: str,
    current_admin: Any = Depends(require_admin),
    db: AsyncSession = Depends(get_db),
):
    """Force delete an RFID tag."""
    # Look up by internal DB ID or UID? Let's assume internal DB ID for safety, 
    # but frontend might send UID. Let's support looking up by UID if ID lookup fails,
    # or just stick to DB ID if frontend has it.
    # The list endpoint returns `db_id`.
    
    result = await db.execute(select(RfidTag).where(RfidTag.id == tag_id))
    tag = result.scalar_one_or_none()
    
    if not tag:
        # Try looking up by UID
        result = await db.execute(select(RfidTag).where(RfidTag.tag_uid == tag_id))
        tag = result.scalar_one_or_none()
        
    if not tag:
        raise HTTPException(status_code=404, detail="Tag not found")

    await db.delete(tag)
    await db.commit()

    return {"success": True, "message": f"Tag {tag.tag_uid} deleted by admin"}
