"""
Admin Stores API — CRUD for store management.

Performance notes:
  - get_stores: uses a single outerjoin to load owner emails (no N+1)
  - approve/reject: single row update
  - update: PATCH endpoint for store details + image URL
"""

from fastapi import APIRouter, Depends, HTTPException, Query
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select, func, desc, outerjoin
from typing import List, Optional

from app.db.database import get_db
from app.api.v1.auth import get_current_user
from app.core.security import require_admin
from app.models.store import Store
from app.models.user import User

router = APIRouter()


@router.get("/", response_model=dict)
async def get_stores(
    status_filter: Optional[str] = Query(None, description="pending, approved, rejected, blocked"),
    search: Optional[str] = None,
    limit: int = 50,
    offset: int = 0,
    current_user: User = Depends(require_admin),
    db: AsyncSession = Depends(get_db),
):
    """
    Get all stores with optional filters (Admin only).
    OPTIMIZED: Uses outerjoin to load owner emails in a single query — no N+1.
    """
    # --- Single JOIN query: stores + owner email ---
    query = (
        select(Store, User.email.label("owner_email"))
        .outerjoin(User, User.id == Store.owner_id)
    )

    if status_filter:
        query = query.where(Store.status == status_filter.lower())

    if search:
        query = query.where(Store.name.ilike(f"%{search}%"))

    # Count total (same filters, no join needed)
    count_q = select(func.count(Store.id))
    if status_filter:
        count_q = count_q.where(Store.status == status_filter.lower())
    if search:
        count_q = count_q.where(Store.name.ilike(f"%{search}%"))
    total = (await db.execute(count_q)).scalar() or 0

    # Execute paginated query
    result = await db.execute(
        query.order_by(desc(Store.created_at)).offset(offset).limit(limit)
    )
    rows = result.all()

    store_list = [
        {
            "id": s.id,
            "name": s.name,
            "address": s.address,
            "city": s.city,
            "status": s.status,
            "image_url": s.image_url,
            "logo_url": s.logo_url,
            "owner_email": owner_email or "N/A",
            "created_at": s.created_at.isoformat(),
        }
        for s, owner_email in rows
    ]

    return {
        "success": True,
        "stores": store_list,
        "total": total,
    }


@router.patch("/{store_id}/approve", response_model=dict)
async def approve_store(
    store_id: str,
    current_user: User = Depends(require_admin),
    db: AsyncSession = Depends(get_db),
):
    """Approve a store application."""
    result = await db.execute(select(Store).where(Store.id == store_id))
    store = result.scalar_one_or_none()

    if not store:
        raise HTTPException(status_code=404, detail="Store not found")

    store.status = "approved"
    store.is_active = True
    await db.commit()

    return {"success": True, "message": f"Store '{store.name}' approved"}


@router.patch("/{store_id}/reject", response_model=dict)
async def reject_store(
    store_id: str,
    current_user: User = Depends(require_admin),
    db: AsyncSession = Depends(get_db),
):
    """Reject a store application."""
    result = await db.execute(select(Store).where(Store.id == store_id))
    store = result.scalar_one_or_none()

    if not store:
        raise HTTPException(status_code=404, detail="Store not found")

    store.status = "rejected"
    store.is_active = False
    await db.commit()

    return {"success": True, "message": f"Store '{store.name}' rejected"}


@router.patch("/{store_id}", response_model=dict)
async def update_store(
    store_id: str,
    name: Optional[str] = None,
    description: Optional[str] = None,
    address: Optional[str] = None,
    city: Optional[str] = None,
    state: Optional[str] = None,
    phone: Optional[str] = None,
    image_url: Optional[str] = None,
    logo_url: Optional[str] = None,
    is_featured: Optional[bool] = None,
    current_user: User = Depends(require_admin),
    db: AsyncSession = Depends(get_db),
):
    """Update store details (Admin only)."""
    result = await db.execute(select(Store).where(Store.id == store_id))
    store = result.scalar_one_or_none()

    if not store:
        raise HTTPException(status_code=404, detail="Store not found")

    # Update only provided fields
    if name is not None:
        store.name = name
    if description is not None:
        store.description = description
    if address is not None:
        store.address = address
    if city is not None:
        store.city = city
    if state is not None:
        store.state = state
    if phone is not None:
        store.phone = phone
    if image_url is not None:
        store.image_url = image_url
    if logo_url is not None:
        store.logo_url = logo_url
    if is_featured is not None:
        store.is_featured = is_featured

    await db.commit()
    await db.refresh(store)

    return {"success": True, "message": "Store updated", "store_id": store.id}
