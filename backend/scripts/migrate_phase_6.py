
import asyncio
import os
import sys
from sqlalchemy import text

# Add parent directory to path
sys.path.append(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from app.db.database import engine

async def run_migration():
    print("🚀 Starting Phase 6 DB Migration...")
    
    # 1. User Table Updates
    print("--> Updating 'users' table...")
    try:
        async with engine.begin() as conn:
            await conn.execute(text("ALTER TABLE users ADD COLUMN current_store_id VARCHAR"))
            print("    ✅ Added current_store_id")
    except Exception as e:
        print(f"    ⚠️  current_store_id might already exist or error: {e}")
        
    try:
        async with engine.begin() as conn:
            await conn.execute(text("ALTER TABLE users ADD COLUMN context_expires_at TIMESTAMP"))
            print("    ✅ Added context_expires_at")
    except Exception as e:
        print(f"    ⚠️  context_expires_at might already exist or error: {e}")

    try:
        async with engine.begin() as conn:
            await conn.execute(text("ALTER TABLE users ADD COLUMN store_id VARCHAR"))
            await conn.execute(text("CREATE INDEX ix_users_store_id ON users (store_id)"))
            print("    ✅ Added store_id")
    except Exception as e:
        print(f"    ⚠️  store_id might already exist or error: {e}")

    # 2. Store Table Updates
    print("--> Updating 'stores' table...")
    try:
        async with engine.begin() as conn:
            await conn.execute(text("ALTER TABLE stores ADD COLUMN owner_id VARCHAR"))
            await conn.execute(text("CREATE INDEX ix_stores_owner_id ON stores (owner_id)"))
            print("    ✅ Added owner_id")
    except Exception as e:
         print(f"    ⚠️  owner_id might already exist or error: {e}")

    # 3. RfidTag Table Updates
    print("--> Updating 'rfid_tags' table...")
    try:
        # Try to rename first
        async with engine.begin() as conn:
            await conn.execute(text("ALTER TABLE rfid_tags RENAME COLUMN uid TO tag_uid"))
            print("    ✅ Renamed uid to tag_uid")
    except Exception as e:
         print(f"    ⚠️  Rename failed (maybe already renamed?): {e}")

    print("✅ Migration Completed.")

if __name__ == "__main__":
    asyncio.run(run_migration())
