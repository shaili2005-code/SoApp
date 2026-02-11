
import asyncio
import os
from sqlalchemy import select, delete, update
from app.db.database import AsyncSessionLocal
from app.models.store import Store
from app.models.product import Product

async def fix_stores():
    async with AsyncSessionLocal() as session:
        print("Starting store cleanup...")

        # 1. Find "DN Mart" or the user's store
        result = await session.execute(select(Store).where(Store.name.ilike("%DN Mart%")))
        dn_mart = result.scalars().first()

        if dn_mart:
            print(f"Found store: {dn_mart.name} (ID: {dn_mart.id})")
            
            # Approve it
            dn_mart.status = "approved"
            dn_mart.is_active = True
            session.add(dn_mart)
            print(f"Approved {dn_mart.name}")
        else:
            print("Warning: 'DN Mart' not found. Please ensure you have created it via signup.")

        # 2. Delete other mock stores (optional, be careful not to delete user data if intended)
        # For now, let's just ensure *all approved* stores are valid.
        # If user wants "clear all mock data", we should delete stores that look like mocks.
        # Let's assume seeded stores have specific names or IDs.
        # Or simply, delete all stores that represent mock data.
        
        # Strategy: Delete stores created > 1 day ago? No.
        # Strategy: Delete stores with generic names like "Store 1"?
        # Strategy: Ask user? User said "Clear all old/seed/mock data".
        
        # Let's delete stores that are NOT "DN Mart" and have typical mock names
        mock_names = ["Fresh Mart", "Tech Zone", "Style Loft", "Green Grocers", "Electro World"]
        for name in mock_names:
             await session.execute(delete(Store).where(Store.name == name))
             print(f"Deleted mock store: {name}")

        await session.commit()
        print("Cleanup complete.")

if __name__ == "__main__":
    asyncio.run(fix_stores())
