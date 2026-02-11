"""
Seed script: Creates 2 products with RFID tags for testing.

Products:
  - Shirt (SKU: SHIRT-001, qty 6, 6 RFID tags)
  - Jeans (SKU: JEANS-001, qty 3, 3 RFID tags)

Usage:
  cd backend
  python seed_rfid_data.py
"""

import asyncio
import sys
import os

# Add parent dir to path so we can import app modules
sys.path.insert(0, os.path.dirname(__file__))

from sqlalchemy import select, delete
from app.db.database import AsyncSessionLocal, engine, Base
from app.models.product import Product
from app.models.rfid_tag import RfidTag
from app.models.store import Store


# ── Configuration ──────────────────────────────────────────────

PRODUCTS = [
    {
        "name": "Classic White Shirt",
        "sku": "SHIRT-001",
        "description": "Premium cotton white shirt, perfect for everyday wear.",
        "price": 29.99,
        "discount_price": 24.99,
        "stock_quantity": 6,
        "category": "Shirts",
        "is_active": True,
        "rfid_uids": [
            "RFID-SHIRT-001",
            "RFID-SHIRT-002",
            "RFID-SHIRT-003",
            "RFID-SHIRT-004",
            "RFID-SHIRT-005",
            "RFID-SHIRT-006",
        ],
    },
    {
        "name": "Slim Fit Blue Jeans",
        "sku": "JEANS-001",
        "description": "Comfortable slim-fit blue denim jeans.",
        "price": 49.99,
        "discount_price": 39.99,
        "stock_quantity": 3,
        "category": "Jeans",
        "is_active": True,
        "rfid_uids": [
            "RFID-JEANS-001",
            "RFID-JEANS-002",
            "RFID-JEANS-003",
        ],
    },
]


async def seed():
    print("🌱 Starting RFID seed...")

    async with AsyncSessionLocal() as db:
        # 1. Find an approved store (use first one found)
        result = await db.execute(
            select(Store).where(Store.status == "approved").limit(1)
        )
        store = result.scalar_one_or_none()

        if not store:
            # Try any store
            result = await db.execute(select(Store).limit(1))
            store = result.scalar_one_or_none()

        if not store:
            print("❌ No stores found. Please create a store first.")
            return

        print(f"📦 Using store: {store.name} (ID: {store.id})")

        # 2. Clean up existing seed data
        for p in PRODUCTS:
            # Delete RFID tags for these UIDs
            for uid in p["rfid_uids"]:
                await db.execute(delete(RfidTag).where(RfidTag.uid == uid))
            # Delete product by SKU
            await db.execute(delete(Product).where(Product.sku == p["sku"]))

        await db.commit()
        print("🧹 Cleaned existing seed data")

        # 3. Create products and RFID tags
        for p_data in PRODUCTS:
            product = Product(
                name=p_data["name"],
                sku=p_data["sku"],
                description=p_data["description"],
                price=p_data["price"],
                discount_price=p_data["discount_price"],
                stock_quantity=p_data["stock_quantity"],
                category=p_data["category"],
                is_active=p_data["is_active"],
                store_id=store.id,
            )
            db.add(product)
            await db.flush()  # Get product.id

            print(f"  ✅ Product: {product.name} (SKU: {product.sku}, Qty: {product.stock_quantity})")

            # Create RFID tags
            for uid in p_data["rfid_uids"]:
                tag = RfidTag(
                    uid=uid,
                    product_id=product.id,
                    sku=product.sku,
                    store_id=store.id,
                    status="active",
                )
                db.add(tag)
                print(f"    🏷️  RFID: {uid} → {product.sku}")

        await db.commit()

    print("\n✅ Seed complete!")
    print(f"   Products: {len(PRODUCTS)}")
    print(f"   RFID Tags: {sum(len(p['rfid_uids']) for p in PRODUCTS)}")


if __name__ == "__main__":
    asyncio.run(seed())
