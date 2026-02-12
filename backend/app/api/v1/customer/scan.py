"""
Scan endpoint - the main NFC scanning functionality.
This is what gets called when someone scans an NFC tag.
"""

from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select
from sqlalchemy.orm import joinedload
from datetime import datetime
from typing import Optional

from app.db.database import get_db
from app.core.security import get_current_user, get_current_user_id
from app.models.connection import Connection
from app.schemas.profile import ProfilePublic
from app.models.nfc_tag import NFCTag
from app.schemas.nfc_tag import NFCTagScan
from app.models.profile import Profile
from app.models.user import User
from app.models.product import Product
from app.models.rfid_tag import RfidTag

router = APIRouter()

@router.post("/", response_model=None)
async def scan_tag(
    scan_data: NFCTagScan,
    db: AsyncSession = Depends(get_db),
    current_user: User = Depends(get_current_user) # Get full user for context
):
    """
    Scan an NFC tag.
    Returns:
    - {'type': 'product', 'data': Product} if tag is a product.
    - {'type': 'profile', 'data': Profile} if tag is a user profile.
    """
    # 1. Check if it's a PRODUCT
    result = await db.execute(
        select(Product).where(Product.nfc_tag_id == scan_data.tag_uid)
    )
    product = result.scalar_one_or_none()
    
    if product:
        # ---------------------------------------------------------
        # SERVER-CONTROLLED CONTEXT VALIDATION
        # ---------------------------------------------------------
        if not current_user.current_store_id:
             raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="You must check in to a store before scanning products."
            )
            
        # Check Expiry
        if current_user.context_expires_at and current_user.context_expires_at < datetime.utcnow():
             raise HTTPException(
                status_code=status.HTTP_401_UNAUTHORIZED,
                detail="Check-in session expired. Please check in again."
            )
            
        # Validate Store Match
        if product.store_id != current_user.current_store_id:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail=f"This product belongs to a different store."
            )
            
        if not product.is_active:
             raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="Product is not available"
            )
            
        # ---------------------------------------------------------
        # ANTI-REUSE / THEFT PREVENTION
        # ---------------------------------------------------------
        # Check RFID Tag status if linked
        # We check the RfidTag table (Inventory) for this UID.
        
        tag_result = await db.execute(
            select(RfidTag).where(RfidTag.tag_uid == scan_data.tag_uid)
        )
        rfid_tag = tag_result.scalar_one_or_none()
        
        if rfid_tag:
             if rfid_tag.status == "sold":
                 raise HTTPException(
                    status_code=status.HTTP_400_BAD_REQUEST,
                    detail="This item has already been sold."
                )
             if rfid_tag.status == "reserved":
                 raise HTTPException(
                    status_code=status.HTTP_409_CONFLICT,
                    detail="This item is currently reserved by another customer."
                )

        return {
            "type": "product",
            "data": product
        }

    # 2. Check if it's a PROFILE (NFCTag)
    result = await db.execute(
        select(NFCTag).where(NFCTag.tag_uid == scan_data.tag_uid)
    )
    tag = result.scalar_one_or_none()
    
    if not tag:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Tag not registered. This NFC tag is not linked to any profile or product."
        )
    
    if tag.status != "active":
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="This tag has been deactivated"
        )
    
    # Update scan stats
    tag.increment_scan_count()
    tag.last_scanned_location = scan_data.location
    tag.last_scanned_at = datetime.utcnow() # Ensure timestamp updates
    
    # Get the owner's profile
    result = await db.execute(
        select(Profile).where(Profile.user_id == tag.owner_id)
    )
    profile = result.scalar_one_or_none()
    
    if not profile:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Profile not found for this tag"
        )
    
    await db.commit()
    
    return {
        "type": "profile", 
        "data": ProfilePublic.model_validate(profile)
    }


@router.post("/connect", status_code=status.HTTP_201_CREATED)
async def connect_via_scan(
    scan_data: NFCTagScan,
    scanner_id: str = Depends(get_current_user_id),
    db: AsyncSession = Depends(get_db)
):
    """
    Scan a tag AND save the connection (for logged-in users).
    Creates a record of who scanned whom.
    """
    # Find the tag
    result = await db.execute(
        select(NFCTag).where(NFCTag.tag_uid == scan_data.tag_uid)
    )
    tag = result.scalar_one_or_none()
    
    if not tag:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Tag not registered"
        )
    
    # Can't connect to yourself
    if tag.owner_id == scanner_id:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Cannot connect to your own tag"
        )
    
    # Check if already connected
    result = await db.execute(
        select(Connection).where(
            Connection.scanner_id == scanner_id,
            Connection.scanned_id == tag.owner_id
        )
    )
    existing_connection = result.scalar_one_or_none()
    
    if existing_connection:
        # Update existing connection timestamp
        existing_connection.connected_at = datetime.utcnow()
        existing_connection.scan_location = scan_data.location
    else:
        # Create new connection
        new_connection = Connection(
            scanner_id=scanner_id,
            scanned_id=tag.owner_id,
            scanned_tag_id=tag.id,
            scan_location=scan_data.location,
        )
        db.add(new_connection)
    
    # Update tag scan stats
    tag.increment_scan_count()
    tag.last_scanned_location = scan_data.location
    
    # Get profile to return
    result = await db.execute(
        select(Profile).where(Profile.user_id == tag.owner_id)
    )
    profile = result.scalar_one_or_none()
    
    await db.commit()
    
    return {
        "message": "Connection saved!",
        "profile": ProfilePublic.model_validate(profile) if profile else None
    }


@router.get("/connections")
async def get_my_connections(
    user_id: str = Depends(get_current_user_id),
    db: AsyncSession = Depends(get_db)
):
    """
    Get all connections (people you've scanned).
    Returns list of profiles you've connected with.
    """
    # Get connections where current user was the scanner
    result = await db.execute(
        select(Connection)
        .where(Connection.scanner_id == user_id)
        .order_by(Connection.connected_at.desc())
    )
    connections = result.scalars().all()
    
    # Get profiles for each connection
    profiles = []
    for conn in connections:
        result = await db.execute(
            select(Profile).where(Profile.user_id == conn.scanned_id)
        )
        profile = result.scalar_one_or_none()
        if profile:
            profiles.append({
                "connection_id": conn.id,
                "connected_at": conn.connected_at,
                "notes": conn.notes,
                "profile": ProfilePublic.model_validate(profile)
            })
    
    return {"connections": profiles, "count": len(profiles)}
