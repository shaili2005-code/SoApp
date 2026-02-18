"""
Admin System Settings API.
Allows admins to manage global configuration.
"""

from fastapi import APIRouter, Depends, HTTPException, Body
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select
from typing import Dict, Any, List
from pydantic import BaseModel

from app.db.database import get_db
from app.core.security import require_admin
from app.models.system_setting import SystemSetting

router = APIRouter()

# Schema
class SettingUpdate(BaseModel):
    key: str
    value: str

class SettingsBatchUpdate(BaseModel):
    settings: Dict[str, Any] # key: value

@router.get("/", response_model=Dict[str, Any])
async def get_system_settings(
    current_admin: Any = Depends(require_admin),
    db: AsyncSession = Depends(get_db),
):
    """Get all system settings."""
    result = await db.execute(select(SystemSetting))
    settings = result.scalars().all()
    
    # Return as key-value dict
    return {s.key: s.value for s in settings}


@router.put("/", response_model=Dict[str, Any])
async def update_system_settings(
    updates: SettingsBatchUpdate,
    current_admin: Any = Depends(require_admin),
    db: AsyncSession = Depends(get_db),
):
    """Update multiple system settings."""
    
    response_data = {}
    
    for key, value in updates.settings.items():
        # Upsert logic
        result = await db.execute(select(SystemSetting).where(SystemSetting.key == key))
        setting = result.scalar_one_or_none()
        
        # Convert value to string if needed (simple implementation)
        str_val = str(value).lower() if isinstance(value, bool) else str(value)
        
        if setting:
            setting.value = str_val
        else:
            setting = SystemSetting(key=key, value=str_val)
            db.add(setting)
            
        response_data[key] = str_val
            
    await db.commit()
    
    return {"success": True, "settings": response_data}


@router.post("/init-defaults")
async def init_default_settings(
    current_admin: Any = Depends(require_admin),
    db: AsyncSession = Depends(get_db),
):
    """Initialize default settings if not present."""
    defaults = {
        "global_tax_rate": "18",
        "maintenance_mode": "false",
        "allow_new_store_signups": "true",
        "debug_mode": "false",
        "support_email": "support@soapp.com"
    }
    
    result = await db.execute(select(SystemSetting))
    existing = {s.key for s in result.scalars().all()}
    
    added = 0
    for k, v in defaults.items():
        if k not in existing:
            db.add(SystemSetting(key=k, value=v))
            added += 1
            
    if added > 0:
        await db.commit()
        
    return {"message": f"Initialized {added} new settings"}
