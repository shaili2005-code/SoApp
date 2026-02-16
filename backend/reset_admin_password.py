import asyncio
import os
import sys

sys.path.append(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from app.db.database import AsyncSessionLocal
from app.models.user import User
from app.core.security import get_password_hash
from sqlalchemy import select

async def reset_admin_password():
    print("🔄 Resetting Admin Password...")
    
    admin_email = "admin@soapp.com"
    new_password = "adminpassword123"
    
    async with AsyncSessionLocal() as db:
        result = await db.execute(select(User).where(User.email == admin_email))
        admin_user = result.scalar_one_or_none()
        
        if admin_user:
            admin_user.hashed_password = get_password_hash(new_password)
            db.add(admin_user)
            await db.commit()
            print(f"✅ Password for {admin_email} has been reset to: {new_password}")
        else:
            print(f"❌ Admin user {admin_email} not found!")

if __name__ == "__main__":
    asyncio.run(reset_admin_password())
