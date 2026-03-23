import asyncio
from app.core.database import async_session
from sqlalchemy import text

async def reset_db():
    async with async_session() as session:
        # Assuming postgres, cascade truncate
        await session.execute(text("TRUNCATE TABLE users, stores, products, orders, order_items, order_receipts, cart_items, support_tickets, rfid_requests CASCADE"))
        await session.commit()
        print("Database truncated successfully.")

if __name__ == "__main__":
    asyncio.run(reset_db())
