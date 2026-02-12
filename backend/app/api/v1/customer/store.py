"""
Store related endpoints for customers.
"""

from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select, update
from datetime import datetime, timedelta
from pydantic import BaseModel

from app.db.database import get_db
from app.models.user import User
from app.models.store import Store
from app.core.security import get_current_user

router = APIRouter()

class CheckInRequest(BaseModel):
    store_id: str

class CheckInResponse(BaseModel):
    message: str
    store_name: str
    expires_at: datetime


@router.post("/check-in", response_model=CheckInResponse)
async def check_in_to_store(
    data: CheckInRequest,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db)
):
    """
    Customer checks in to a store.
    Sets the user's current_store_id context.
    """
    # 1. Validate Store exists and is active
    result = await db.execute(select(Store).where(Store.id == data.store_id))
    store = result.scalar_one_or_none()
    
    if not store:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Store not found"
        )
        
    if store.status != "approved": # Assuming 'approved' is the active status
         raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Store is not available for check-in"
        )
    
    # 2. Set Context
    # Expires in 2 hours (configurable)
    expires_at = datetime.utcnow() + timedelta(hours=2)
    
    # We need to update the user instance attached to the session?
    # get_current_user returns a detached or new session user depending on implementation.
    # But usually we need to attach it to the current db session or re-query.
    # Since get_current_user uses a different session (AsyncSessionLocal in security.py), 
    # we should re-fetch or use update statement on current db session.
    
    # Using update statement for efficiency and session safety
    await db.execute(
        update(User)
        .where(User.id == current_user.id)
        .values(
            current_store_id=store.id,
            context_expires_at=expires_at
        )
    )
    
    await db.commit()
    
    return {
        "message": f"Checked in to {store.name}",
        "store_name": store.name,
        "expires_at": expires_at
    }
