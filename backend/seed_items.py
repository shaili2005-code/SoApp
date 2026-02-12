import asyncio
from sqlalchemy import select
from app.db.database import AsyncSessionLocal
from app.models.product import Product
from app.models.store import Store
import uuid

async def seed_items():
    async with AsyncSessionLocal() as db:
        print("Starting data seeding...")

        # 1. Find or Create a Store
        # We need a store to associate products with.
        result = await db.execute(select(Store).limit(1))
        store = result.scalars().first()
        
        if not store:
            print("No store found. Creating a default store...")
            store = Store(
                name="SoApp Default Store",
                code="DEF-001",
                description="Default store for inventory.",
                status="approved", # Ensure it's approved so it shows up
                is_active=True
            )
            db.add(store)
            await db.flush()
            print(f"Created store: {store.name} ({store.id})")
        else:
            print(f"Using existing store: {store.name} ({store.id})")

        # 2. Add/Update Shirts (6 items)
        shirt_name = "Classic Review Shirt"
        result = await db.execute(select(Product).where(Product.name == shirt_name))
        shirt = result.scalars().first()
        
        if shirt:
            print(f"Update: '{shirt_name}' found. Adding +6 stock.")
            shirt.stock_quantity += 6
        else:
            print(f"Create: '{shirt_name}' not found. Creating with 6 stock.")
            shirt = Product(
                name=shirt_name,
                description="A classic cotton shirt.",
                price=29.99,
                sku=f"SHIRT-{str(uuid.uuid4())[:8].upper()}",
                stock_quantity=6,
                category="Apparel",
                store_id=store.id,
                nfc_tag_id=f"NFC-SHIRT-{str(uuid.uuid4())[:8]}", # Dummy NFC ID
                is_active=True
            )
            db.add(shirt)
        
        # 3. Add/Update Pants (3 items)
        pants_name = "Premium Denim Pants"
        result = await db.execute(select(Product).where(Product.name == pants_name))
        pants = result.scalars().first()
        
        if pants:
            print(f"Update: '{pants_name}' found. Adding +3 stock.")
            pants.stock_quantity += 3
        else:
            print(f"Create: '{pants_name}' not found. Creating with 3 stock.")
            pants = Product(
                name=pants_name,
                description="Comfortable denim pants.",
                price=49.99,
                sku=f"PANTS-{str(uuid.uuid4())[:8].upper()}",
                stock_quantity=3,
                category="Apparel",
                store_id=store.id,
                nfc_tag_id=f"NFC-PANTS-{str(uuid.uuid4())[:8]}", # Dummy NFC ID
                is_active=True
            )
            db.add(pants)

        await db.commit()
        print("Data seeding completed successfully!")
        print(f"Current Stock - {shirt_name}: {shirt.stock_quantity}")
        print(f"Current Stock - {pants_name}: {pants.stock_quantity}")

if __name__ == "__main__":
    asyncio.run(seed_items())
