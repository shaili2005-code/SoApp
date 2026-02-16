import asyncio
import os
import sys

# Add parent directory to path so we can import app modules
sys.path.append(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from sqlalchemy.ext.asyncio import create_async_engine
from sqlalchemy import text
from app.core.config import settings

async def add_column():
    print(f"Connecting to database...")
    engine = create_async_engine(settings.DATABASE_URL)
    
    async with engine.begin() as conn:
        try:
            print("Attempting to add 'state' column to 'stores' table...")
            await conn.execute(text("ALTER TABLE stores ADD COLUMN state VARCHAR(100);"))
            print("Successfully added 'state' column.")
        except Exception as e:
            if "duplicate column" in str(e) or "already exists" in str(e):
                print("Column 'state' already exists. Skipping.")
            else:
                print(f"Error adding column: {e}")
                # Don't re-raise, just log it. It might be a different issue but we don't want to crash.

if __name__ == "__main__":
    asyncio.run(add_column())
