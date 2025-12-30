import asyncio
from app.db.database import engine, AsyncSessionLocal
from app.models.user import User
from app.models.profile import Profile
from app.core.security import get_password_hash
from sqlalchemy import select

async def create_admin():
    async with AsyncSessionLocal() as db:
        # Check if admin already exists
        result = await db.execute(select(User).where(User.email == "admin@soapp.com"))
        existing_admin = result.scalar_one_or_none()
        
        if existing_admin:
            print("Admin user already exists!")
            return

        # Create admin user
        admin = User(
            email="admin@soapp.com",
            hashed_password=get_password_hash("admin123"),
            full_name="Platform Admin",
            role="admin",
            is_active=True,
            is_verified=True
        )
        db.add(admin)
        await db.flush()
        
        # Create profile
        profile = Profile(
            user_id=admin.id,
            display_name="Administrator"
        )
        db.add(profile)
        await db.commit()
        print("✅ Admin user created successfully!")
        print("Email: admin@soapp.com")
        print("Password: admin123")

if __name__ == "__main__":
    asyncio.run(create_admin())
