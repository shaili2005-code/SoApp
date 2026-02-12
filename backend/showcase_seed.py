
import asyncio
import uuid
import sys
import os

# Add parent directory to path
sys.path.append(os.path.dirname(os.path.abspath(__file__)))

from app.db.database import AsyncSessionLocal, engine
from app.models.user import User
from app.models.store import Store
from app.models.product import Product
from app.models.rfid_tag import RfidTag
from app.core.security import get_password_hash
from sqlalchemy import text

async def seed_showcase_data():
    print("🚀 Starting Showcase Data Seeder...")
    
    async with AsyncSessionLocal() as db:
        # 1. CLEANUP
        print("🧹 Cleaning up old showcase data...")
        try:
            # Delete by specific showcase IDs or patterns to avoid wiping everything if not desired
            # But for showcase, clean slate is best for these specific emails.
            email_pattern = "%@soapp-demo.com"
            
            # Find users to get IDs
            result = await db.execute(text(f"SELECT id FROM users WHERE email LIKE '{email_pattern}'"))
            user_ids = [row[0] for row in result.fetchall()]
            
            if user_ids:
                uid_list = "', '".join(user_ids)
                # Delete Orders
                await db.execute(text(f"DELETE FROM orders WHERE user_id IN ('{uid_list}')"))
                # Delete Cart stuff
                await db.execute(text(f"DELETE FROM cart_items WHERE cart_id IN (SELECT id FROM carts WHERE user_id IN ('{uid_list}'))"))
                await db.execute(text(f"DELETE FROM carts WHERE user_id IN ('{uid_list}')"))
            
            # Delete items linked to showcase stores
            await db.execute(text("DELETE FROM rfid_tags WHERE store_id IN (SELECT id FROM stores WHERE code LIKE 'SHOW-%')"))
            await db.execute(text("DELETE FROM products WHERE store_id IN (SELECT id FROM stores WHERE code LIKE 'SHOW-%')"))
            await db.execute(text("DELETE FROM stores WHERE code LIKE 'SHOW-%'"))
            await db.execute(text(f"DELETE FROM users WHERE email LIKE '{email_pattern}'"))
            
            await db.commit()
            print("   ✓ Cleanup complete")
        except Exception as e:
            print(f"   ⚠️ Cleanup warning: {e}")
            await db.rollback()

        # 2. CREATE USERS
        print("\n👥 Creating Showcase Users...")
        # Password for all: "demo123"
        password_hash = get_password_hash("demo123")
        
        # Admin
        admin = User(
            id=str(uuid.uuid4()),
            email="admin@soapp-demo.com",
            hashed_password=password_hash,
            full_name="Showcase Admin",
            role="admin",
            is_active=True
        )
        db.add(admin)
        
        # Store Owner
        owner_id = str(uuid.uuid4())
        owner = User(
            id=owner_id,
            email="owner@soapp-demo.com",
            hashed_password=password_hash,
            full_name="Showcase Store Owner",
            role="store",
            is_active=True
        )
        db.add(owner)
        
        # Customer
        customer = User(
            id=str(uuid.uuid4()),
            email="user@soapp-demo.com",
            hashed_password=password_hash,
            full_name="Showcase Shopper",
            role="customer",
            is_active=True
        )
        db.add(customer)
        
        await db.commit()
        print("   ✓ Created Admin, Owner, Customer")
        
        # 3. CREATE STORE
        print("\n🏪 Creating Flagship Store...")
        store_id = str(uuid.uuid4())
        store = Store(
            id=store_id,
            owner_id=owner_id,
            name="SoApp Flagship Store",
            code="SHOW-01",
            city="Tech City",
            is_active=True,
            status="approved",
            image_url="https://images.unsplash.com/photo-1441986300917-64674bd600d8?w=800&q=80" # Nice store image
        )
        db.add(store)
        await db.commit() # Commit to get ID usable
        print(f"   ✓ Created Store: {store.name} (ID: {store_id})")
        
        # 4. CREATE PRODUCTS & TAGS
        print("\n📦 Creating Products & RFID Tags...")
        
        products_data = [
            {
                "name": "Wireless Noise-Canceling Headphones",
                "price": 299.00,
                "sku": "SKU-HEAD-01",
                "tag": "tag_HEADPHONES_001",
                "image": "https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=800&q=80"
            },
            {
                "name": "Smart Fitness Watch",
                "price": 199.50,
                "sku": "SKU-WATCH-01",
                "tag": "tag_WATCH_001",
                "image": "https://images.unsplash.com/photo-1523275335684-37898b6baf30?w=800&q=80"
            },
            {
                "name": "Organic Cotton T-Shirt",
                "price": 29.99,
                "sku": "SKU-SHIRT-01",
                "tag": "tag_SHIRT_001",
                "image": "https://images.unsplash.com/photo-1521572163474-6864f9cf17ab?w=800&q=80"
            }
        ]
        
        for p_data in products_data:
            p_id = str(uuid.uuid4())
            product = Product(
                id=p_id,
                store_id=store_id,
                name=p_data["name"],
                description=f"Premium {p_data['name']} for showcase.",
                sku=p_data["sku"],
                price=p_data["price"],
                stock_quantity=50,
                nfc_tag_id=p_data["tag"],
                image_url=p_data["image"],
                is_active=True
            )
            db.add(product)
            
            # RFID Tag (Inventory)
            tag = RfidTag(
                id=str(uuid.uuid4()),
                product_id=p_id,
                store_id=store_id,
                tag_uid=p_data["tag"],
                sku=p_data["sku"],
                status="available"
            )
            db.add(tag)
            print(f"   ✓ Added: {p_data['name']} (Tag: {p_data['tag']})")
            
        await db.commit()

        print("\n" + "="*60)
        print("🎉 SHOWCASE SETUP COMPLETE")
        print("="*60)
        print("Credential Summary (Password: demo123):")
        print("  👑 Admin:    admin@soapp-demo.com")
        print("  👔 Owner:    owner@soapp-demo.com")
        print("  👤 Customer: user@soapp-demo.com")
        print("-" * 60)
        print(f"Store ID (for Check-In): {store_id}")
        print("-" * 60)
        print("Available Tags (For Scanning):")
        for p in products_data:
            print(f"  🏷️  {p['tag']}  ->  {p['name']} (${p['price']})")
        print("="*60)

if __name__ == "__main__":
    asyncio.run(seed_showcase_data())
