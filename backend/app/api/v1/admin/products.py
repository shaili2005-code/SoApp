from typing import List, Optional
from fastapi import APIRouter, Depends, Query
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select, func
from sqlalchemy.orm import selectinload

from app.db.database import get_db
from app.api.v1.auth import get_current_user
from app.models.user import User
from app.models.product import Product
from app.models.store import Store
from app.schemas.product import ProductResponse

router = APIRouter()

@router.get("/", response_model=List[ProductResponse])
async def list_global_products(
    search: Optional[str] = None,
    store_id: Optional[str] = None,
    status: Optional[str] = None,
    skip: int = 0,
    limit: int = 50,
    current_user: User = Depends(get_current_user), # Admin check via router dependency
    db: AsyncSession = Depends(get_db)
):
    """
    List all products across all stores (Admin Global View).
    """
    query = select(Product).options(selectinload(Product.store)).order_by(Product.created_at.desc())
    
    if search:
        search_lower = f"%{search.lower()}%"
        query = query.where(
            (func.lower(Product.name).like(search_lower)) | 
            (func.lower(Product.description).like(search_lower))
        )
        
    if store_id:
        query = query.where(Product.store_id == store_id)
        
    if status == 'low_stock':
        query = query.where(Product.stock_quantity < 10)
    elif status == 'out_of_stock':
         query = query.where(Product.stock_quantity == 0)
    elif status == 'active':
         query = query.where(Product.is_active == True)
         
    query = query.offset(skip).limit(limit)
    
    result = await db.execute(query)
    products = result.scalars().all()
    return products
