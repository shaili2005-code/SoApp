"""
Store API endpoints - list and find retail stores.
"""

from fastapi import APIRouter, Depends, HTTPException, status, Query
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select, and_, or_, func
from typing import Optional, List
import math

from app.db.database import get_db
from app.models.store import Store
from app.schemas.store import (
    StoreResponse,
    StoreListItem,
    StoreCreate,
    NearbyStoresRequest,
)

router = APIRouter()


def calculate_distance(lat1: float, lon1: float, lat2: float, lon2: float) -> float:
    """Calculate distance between two points in km using Haversine formula."""
    R = 6371  # Earth's radius in km
    
    lat1_rad = math.radians(lat1)
    lat2_rad = math.radians(lat2)
    delta_lat = math.radians(lat2 - lat1)
    delta_lon = math.radians(lon2 - lon1)
    
    a = math.sin(delta_lat/2)**2 + \
        math.cos(lat1_rad) * math.cos(lat2_rad) * math.sin(delta_lon/2)**2
    c = 2 * math.atan2(math.sqrt(a), math.sqrt(1-a))
    
    return R * c


# ============================================================
# GET ALL STORES
# ============================================================
@router.get("/", response_model=List[StoreListItem])
async def get_stores(
    city: Optional[str] = Query(None, description="Filter by city"),
    featured: Optional[bool] = Query(None, description="Filter featured stores"),
    search: Optional[str] = Query(None, description="Search store name"),
    limit: int = Query(50, ge=1, le=100),
    offset: int = Query(0, ge=0),
    db: AsyncSession = Depends(get_db),
):
    """Get list of stores with optional filters."""
    query = select(Store).where(
        and_(Store.is_active == True, Store.status == "approved")
    )
    
    if city:
        query = query.where(Store.city.ilike(f"%{city}%"))
    
    if featured is not None:
        query = query.where(Store.is_featured == featured)
    
    if search:
        query = query.where(
            or_(
                Store.name.ilike(f"%{search}%"),
                Store.address.ilike(f"%{search}%"),
            )
        )
    
    query = query.offset(offset).limit(limit)
    result = await db.execute(query)
    stores = result.scalars().all()
    
    return stores


# ============================================================
# GET NEARBY STORES
# ============================================================
@router.post("/nearby", response_model=List[StoreListItem])
async def get_nearby_stores(
    request: NearbyStoresRequest,
    limit: int = Query(20, ge=1, le=50),
    db: AsyncSession = Depends(get_db),
):
    """Get stores near a location."""
    # Get all active stores with coordinates
    result = await db.execute(
        select(Store).where(
            and_(
                Store.is_active == True,
                Store.status == "approved",
                Store.latitude.isnot(None),
                Store.longitude.isnot(None),
            )
        )
    )
    all_stores = result.scalars().all()
    
    # Calculate distances and filter
    nearby_stores = []
    for store in all_stores:
        distance = calculate_distance(
            request.latitude,
            request.longitude,
            store.latitude,
            store.longitude,
        )
        
        if distance <= request.radius_km:
            store_item = StoreListItem(
                id=store.id,
                name=store.name,
                code=store.code,
                address=store.address,
                city=store.city,
                image_url=store.image_url,
                is_featured=store.is_featured,
                distance_km=round(distance, 2),
            )
            nearby_stores.append(store_item)
    
    # Sort by distance
    nearby_stores.sort(key=lambda x: x.distance_km or 999)
    
    return nearby_stores[:limit]


# ============================================================
# GET STORE DETAILS
# ============================================================
@router.get("/{store_id}", response_model=StoreResponse)
async def get_store(
    store_id: str,
    db: AsyncSession = Depends(get_db),
):
    """Get store details by ID."""
    result = await db.execute(
        select(Store).where(Store.id == store_id)
    )
    store = result.scalar_one_or_none()
    
    if not store:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Store not found",
        )
    
    return store


# ============================================================
# CREATE STORE (Admin only - for seeding data)
# ============================================================
@router.post("/", response_model=StoreResponse, status_code=status.HTTP_201_CREATED)
async def create_store(
    store_data: StoreCreate,
    db: AsyncSession = Depends(get_db),
):
    """Create a new store (admin use)."""
    store = Store(**store_data.model_dump())
    db.add(store)
    await db.commit()
    await db.refresh(store)
    return store


# ============================================================
# GET FEATURED STORES
# ============================================================
@router.get("/featured/list", response_model=List[StoreListItem])
async def get_featured_stores(
    limit: int = Query(10, ge=1, le=20),
    db: AsyncSession = Depends(get_db),
):
    """Get featured/popular stores."""
    result = await db.execute(
        select(Store)
        .where(and_(Store.is_active == True, Store.status == "approved", Store.is_featured == True))
        .limit(limit)
    )
    stores = result.scalars().all()
    return stores
