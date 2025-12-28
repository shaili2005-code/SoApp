"""
NFC Tag management endpoints.
"""

from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select
from typing import List

from app.db.database import get_db
from app.models.nfc_tag import NFCTag
from app.schemas.nfc_tag import NFCTagCreate, NFCTagUpdate, NFCTagResponse
from app.core.security import get_current_user_id
from app.core.config import settings

router = APIRouter()


@router.post("/", response_model=NFCTagResponse, status_code=status.HTTP_201_CREATED)
async def register_tag(
    tag_data: NFCTagCreate,
    user_id: str = Depends(get_current_user_id),
    db: AsyncSession = Depends(get_db)
):
    """
    Register a new NFC/RFID tag for the current user.
    The tag_uid is the unique identifier read from the physical tag.
    """
    # Check if tag UID already exists
    result = await db.execute(select(NFCTag).where(NFCTag.tag_uid == tag_data.tag_uid))
    existing_tag = result.scalar_one_or_none()
    
    if existing_tag:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="This tag is already registered"
        )
    
    # Create new tag
    new_tag = NFCTag(
        tag_uid=tag_data.tag_uid,
        tag_type=tag_data.tag_type,
        name=tag_data.name,
        owner_id=user_id,
    )
    db.add(new_tag)
    await db.commit()
    await db.refresh(new_tag)
    
    return new_tag


@router.get("/", response_model=List[NFCTagResponse])
async def get_my_tags(
    user_id: str = Depends(get_current_user_id),
    db: AsyncSession = Depends(get_db)
):
    """Get all NFC tags belonging to current user."""
    result = await db.execute(
        select(NFCTag).where(NFCTag.owner_id == user_id).order_by(NFCTag.created_at.desc())
    )
    tags = result.scalars().all()
    return tags


@router.get("/{tag_id}", response_model=NFCTagResponse)
async def get_tag(
    tag_id: str,
    user_id: str = Depends(get_current_user_id),
    db: AsyncSession = Depends(get_db)
):
    """Get a specific tag by ID."""
    result = await db.execute(
        select(NFCTag).where(NFCTag.id == tag_id, NFCTag.owner_id == user_id)
    )
    tag = result.scalar_one_or_none()
    
    if not tag:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Tag not found"
        )
    
    return tag


@router.patch("/{tag_id}", response_model=NFCTagResponse)
async def update_tag(
    tag_id: str,
    tag_update: NFCTagUpdate,
    user_id: str = Depends(get_current_user_id),
    db: AsyncSession = Depends(get_db)
):
    """Update a tag's information."""
    result = await db.execute(
        select(NFCTag).where(NFCTag.id == tag_id, NFCTag.owner_id == user_id)
    )
    tag = result.scalar_one_or_none()
    
    if not tag:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Tag not found"
        )
    
    # Update only provided fields
    update_data = tag_update.model_dump(exclude_unset=True)
    for field, value in update_data.items():
        setattr(tag, field, value)
    
    await db.commit()
    await db.refresh(tag)
    
    return tag


@router.delete("/{tag_id}", status_code=status.HTTP_204_NO_CONTENT)
async def delete_tag(
    tag_id: str,
    user_id: str = Depends(get_current_user_id),
    db: AsyncSession = Depends(get_db)
):
    """Delete/unregister a tag."""
    result = await db.execute(
        select(NFCTag).where(NFCTag.id == tag_id, NFCTag.owner_id == user_id)
    )
    tag = result.scalar_one_or_none()
    
    if not tag:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Tag not found"
        )
    
    await db.delete(tag)
    await db.commit()
    
    return None
