
import asyncio
import os
import sys

# Add parent directory to path to allow imports
sys.path.append(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from sqlalchemy import text
from app.db.database import engine

async def migrate():
    print("🚀 Starting Phase 6 (Cart) Database Migration...")
    
    async with engine.begin() as conn:
        # 1. Update CartItems Table
        print("--> Updating 'cart_items' table...")
        try:
            await conn.execute(text("ALTER TABLE cart_items ADD COLUMN IF NOT EXISTS nfc_tag_uid VARCHAR"))
            print("    ✅ Added nfc_tag_uid")
        except Exception as e:
            print(f"    ⚠️  Error updating cart_items: {e}")

    print("✅ Migration Complete!")

if __name__ == "__main__":
    asyncio.run(migrate())
