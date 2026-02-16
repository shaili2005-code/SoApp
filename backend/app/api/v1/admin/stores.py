from fastapi import APIRouter, Depends, HTTPException, Query
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select, func, desc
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
    db: AsyncSession = Depends(get_db)
):
    """Get all stores with optional filters (Admin only)."""
    
    query = select(Store)
    
    if status_filter:
        query = query.where(Store.status == status_filter.lower())
        
    if search:
        query = query.where(Store.name.ilike(f"%{search}%"))
    
    # Execute query
    result = await db.execute(query.order_by(desc(Store.created_at)).offset(offset).limit(limit))
    stores = result.scalars().all()
    
    # Count total
    count_q = select(func.count(Store.id))
    if status_filter:
        count_q = count_q.where(Store.status == status_filter.lower())
    if search:
        count_q = count_q.where(Store.name.ilike(f"%{search}%"))
        
    total = (await db.execute(count_q)).scalar() or 0
    
    # Store list response
    store_list = []
    for s in stores:
        # Get owner info
        owner_email = "N/A"
        if s.owner_id:
             owner_res = await db.execute(select(User.email).where(User.id == s.owner_id))
             owner_email = owner_res.scalar() or "N/A"
             
        store_list.append({
            "id": s.id,
            "name": s.name,
            "address": s.address,
            "city": s.city,
            "status": s.status,
            "owner_email": owner_email,
            "created_at": s.created_at.isoformat(),
        })

    return {
        "success": True,
        "stores": store_list,
        "total": total
    }

@router.patch("/{store_id}/approve", response_model=dict)
async def approve_store(
    store_id: str,
    current_user: User = Depends(require_admin),
    db: AsyncSession = Depends(get_db)
):
    """Approve a store application."""
    result = await db.execute(select(Store).where(Store.id == store_id))
    store = result.scalar_one_or_none()
    
    if not store:
        raise HTTPException(status_code=404, detail="Store not found")
        
    store.status = "approved"
    await db.commit()
    
    return {"success": True, "message": f"Store {store.name} approved"}

@router.patch("/{store_id}/reject", response_model=dict)
async def reject_store(
    store_id: str,
    current_user: User = Depends(require_admin),
    db: AsyncSession = Depends(get_db)
):
    """Reject a store application."""
    result = await db.execute(select(Store).where(Store.id == store_id))
    store = result.scalar_one_or_none()
    
    if not store:
        raise HTTPException(status_code=404, detail="Store not found")
        
    store.status = "rejected"
    await db.commit()
    
    return {"success": True, "message": f"Store {store.name} rejected"}
