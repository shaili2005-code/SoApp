import asyncio
from sqlalchemy.ext.asyncio import create_async_engine
from sqlalchemy import text
from app.core.config import settings

async def alter_db():
    print("Connecting to", settings.DATABASE_URL)
    engine = create_async_engine(settings.DATABASE_URL)
    async with engine.begin() as conn:
        dummy_names = [
            'Bread', 'Eggs (12)', 'Rice (5kg)', 'Tea (250g)', 'Milk (1L)',
            'Cheese', 'Soap', 'Biscuits', 'Milk', 'Sofa',
            'Test Product', 'Curl Product', 'Test RFID Product'
        ]
        
        # We need to manually delete all foreign key dependencies to avoid IntegrityErrors.
        
        # 1. Cart Items
        await conn.execute(
            text("DELETE FROM cart_items WHERE product_id IN (SELECT id FROM products WHERE name = ANY(:names));"),
            {"names": dummy_names}
        )
        print("Cleared dependent cart items.")
        
        # 2. RFID Tags
        await conn.execute(
            text("DELETE FROM rfid_tags WHERE product_id IN (SELECT id FROM products WHERE name = ANY(:names));"),
            {"names": dummy_names}
        )
        print("Cleared dependent RFID tags.")
        
        # 3. Order Items (to be completely safe)
        await conn.execute(
            text("DELETE FROM order_items WHERE product_id IN (SELECT id FROM products WHERE name = ANY(:names));"),
            {"names": dummy_names}
        )
        print("Cleared dependent Order Items.")

        # Finally, delete products
        query = text("DELETE FROM products WHERE name = ANY(:names);")
        await conn.execute(query, {"names": dummy_names})
        
        print("Deleted all FMCG and test dummy products. Done.")

if __name__ == "__main__":
    asyncio.run(alter_db())
