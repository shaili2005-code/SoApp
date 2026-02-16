"""
Seed the initial Super Admin user.
Usage: python seed_admin.py
"""
import asyncio
import os
import sys

# Add the parent directory to sys.path so we can import app modules
sys.path.append(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from app.db.database import AsyncSessionLocal
from app.models.user import User
from app.models.profile import Profile
from app.core.security import get_password_hash
from sqlalchemy import select

async def seed_admin():
    print("🌱 Seeding Super Admin...")
    
    admin_email = "admin@soapp.com"
    admin_password = "adminpassword123" # In production, load from env
    
    async with AsyncSessionLocal() as db:
        # Check if admin exists
        result = await db.execute(select(User).where(User.email == admin_email))
        existing_admin = result.scalar_one_or_none()
        
        if existing_admin:
            print(f"✅ Admin {admin_email} already exists.")
            return

        # Create Admin User
        admin_user = User(
            email=admin_email,
            hashed_password=get_password_hash(admin_password),
            full_name="Super Admin",
            role="admin",
            is_active=True
        )
        db.add(admin_user)
        await db.flush()
        
        # Create Admin Profile
        admin_profile = Profile(
            user_id=admin_user.id,
            display_name="Super Admin",
            bio="System Administrator"
        )
        db.add(admin_profile)
        
        await db.commit()
        print(f"🚀 Admin created successfully!")
        print(f"   Email: {admin_email}")
        print(f"   Password: {admin_password}")

if __name__ == "__main__":
    asyncio.run(seed_admin())
