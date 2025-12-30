"""
Admin Dashboard Data Seeder
===========================
Creates test data for admin dashboard demonstration.
RUN: python seed_admin_data.py
DELETE: Delete this file and run: DELETE FROM stores WHERE name LIKE 'Test Store%';

This file is SEPARATE from the main codebase and can be safely deleted.
"""

import asyncio
import uuid
from datetime import datetime, timedelta, timezone
import random

# Import database and models
import sys
sys.path.insert(0, '.')

from sqlalchemy.ext.asyncio import AsyncSession
from app.db.database import AsyncSessionLocal, engine
from app.models.user import User
from app.models.store import Store
from app.models.order import Order
from app.models.product import Product
from app.models.rfid_request import RfidRequest
from app.core.security import get_password_hash


from sqlalchemy import text

async def seed_data():
    """Seed test data for admin dashboard."""
    
    async with AsyncSessionLocal() as db:
        print("🌱 Starting Admin Dashboard Data Seeder...")
        
        # Add status column if not exists (Safe migration for SQLite/Postgres)
        try:
            print("  🔧 Checking schema...")
            # This is a hacky way to ensure column exists without full Alembic migration
            # For SQLite, ADD COLUMN IF NOT EXISTS is not standard in older versions, so catching error
            await db.execute(text("ALTER TABLE stores ADD COLUMN status VARCHAR(20)"))
            print("  ✓ Added 'status' column to stores table")
        except Exception as e:
            # Ignore if column likely exists
            print(f"  ℹ️ Schema check: {e}")
        
        await db.commit()
        
        
        # ===========================================
        # CLEANUP EXISTING DATA
        # ===========================================
        print("🧹 Cleaning up old test data...")
        try:
            # Delete items in reverse dependency order
            await db.execute(text("DELETE FROM rfid_requests WHERE store_id IN (SELECT id FROM stores)"))
            await db.execute(text("DELETE FROM order_items WHERE product_id IN (SELECT id FROM products WHERE name LIKE '%(%)')"))
            await db.execute(text("DELETE FROM orders WHERE user_id IN (SELECT id FROM users WHERE email LIKE '%@test.com')"))
            await db.execute(text("DELETE FROM products WHERE description LIKE 'Fresh %'"))
            await db.execute(text("DELETE FROM stores WHERE name IN ('DMart Express', 'Reliance Fresh', 'BigBazaar', 'More Supermarket', 'New Store Application', 'Corner Grocery', 'Blocked Store')"))
            await db.execute(text("DELETE FROM users WHERE email LIKE '%@test.com'"))
            await db.commit()
            print("  ✓ Cleanup complete")
        except Exception as e:
            print(f"  ⚠️ Cleanup warning: {e}")
            await db.rollback()

        # ===========================================
        # 1. CREATE TEST CUSTOMERS
        # ===========================================
        print("\n📧 Creating test customers...")
        customers = []
        customer_data = [
            {"full_name": "Rahul Sharma", "email": "rahul.sharma@test.com", "phone": "9876543210"},
            {"full_name": "Priya Patel", "email": "priya.patel@test.com", "phone": "9876543211"},
            {"full_name": "Amit Kumar", "email": "amit.kumar@test.com", "phone": "9876543212"},
            {"full_name": "Sneha Reddy", "email": "sneha.reddy@test.com", "phone": "9876543213"},
            {"full_name": "Vikram Singh", "email": "vikram.singh@test.com", "phone": "9876543214"},
            {"full_name": "Ananya Gupta", "email": "ananya.gupta@test.com", "phone": "9876543215"},
            {"full_name": "Arjun Nair", "email": "arjun.nair@test.com", "phone": "9876543216"},
            {"full_name": "Kavita Joshi", "email": "kavita.joshi@test.com", "phone": "9876543217"},
        ]
        
        for i, data in enumerate(customer_data):
            customer = User(
                id=str(uuid.uuid4()),
                email=data["email"],
                hashed_password=get_password_hash("test1234"),
                full_name=data["full_name"],
                phone=data["phone"],
                role="customer",
                is_active=True,
                is_verified=True,
                created_at=datetime.utcnow() - timedelta(days=random.randint(1, 60)),
            )
            db.add(customer)
            customers.append(customer)
            print(f"  ✓ Created customer: {data['full_name']}")
        
        await db.commit()
        
        # ===========================================
        # 2. CREATE TEST STORE OWNERS
        # ===========================================
        print("\n👔 Creating store owners...")
        store_owners = []
        owner_data = [
            {"full_name": "Somu (DMart)", "email": "somu.dmart@test.com"},
            {"full_name": "Rajesh (Reliance)", "email": "rajesh.reliance@test.com"},
            {"full_name": "Meera (BigBazaar)", "email": "meera.bigbazaar@test.com"},
            {"full_name": "Karthik (More)", "email": "karthik.more@test.com"},
            {"full_name": "Pending Store Owner", "email": "pending.owner@test.com"},
            {"full_name": "Another Pending Owner", "email": "pending2.owner@test.com"},
        ]
        
        for data in owner_data:
            owner = User(
                id=str(uuid.uuid4()),
                email=data["email"],
                hashed_password=get_password_hash("store1234"),
                full_name=data["full_name"],
                role="store",
                is_active=True,
                is_verified=True,
                created_at=datetime.utcnow() - timedelta(days=random.randint(30, 90)),
            )
            db.add(owner)
            store_owners.append(owner)
            # print(f"  ✓ Created store owner: {data['full_name']}")
        
        await db.commit()
        
        # ===========================================
        # 3. CREATE TEST STORES
        # ===========================================
        print("\n🏪 Creating test stores...")
        stores = []
        store_data = [
            {"name": "DMart Express", "code": "DMART-001", "city": "Mumbai", "address": "Mumbai Central", "is_active": True, "status": "approved"},
            {"name": "Reliance Fresh", "code": "REL-001", "city": "Mumbai", "address": "Goregaon East", "is_active": True, "status": "approved"},
            {"name": "BigBazaar", "code": "BB-001", "city": "Mumbai", "address": "Powai", "is_active": True, "status": "approved"},
            {"name": "More Supermarket", "code": "MORE-001", "city": "Mumbai", "address": "Dadar West", "is_active": True, "status": "approved"},
            {"name": "New Store Application", "code": "NEW-001", "city": "Mumbai", "address": "Mulund", "is_active": False, "status": "pending"},
            {"name": "Corner Grocery", "code": "CNR-002", "city": "Delhi", "address": "Connaught Place", "is_active": False, "status": "pending"},
             {"name": "Blocked Store", "code": "BLK-999", "city": "Pune", "address": "Unknown", "is_active": False, "status": "blocked"},
        ]
        
        for data in store_data:
            store = Store(
                id=str(uuid.uuid4()),
                name=data["name"],
                code=data["code"],
                city=data["city"],
                address=data["address"],
                is_active=data["is_active"],
                status=data["status"],
                created_at=datetime.utcnow() - timedelta(days=random.randint(10, 60)),
            )
            db.add(store)
            stores.append(store)
            status_emoji = "✅" if data["status"] == "approved" else "⏳" if data["status"] == "pending" else "🚫"
            print(f"  {status_emoji} Created store: {data['name']} ({data['status']})")
        
        await db.commit()
        
        # ===========================================
        # 4. CREATE TEST PRODUCTS
        # ===========================================
        print("\n📦 Creating test products...")
        products = []
        product_names = [
            "Milk (1L)", "Bread", "Rice (5kg)", "Dal (1kg)", "Sugar (1kg)",
            "Tea (250g)", "Coffee", "Biscuits", "Soap", "Shampoo",
            "Vegetables Pack", "Fruits Combo", "Cheese", "Butter", "Eggs (12)"
        ]
        
        for store in stores:
            if store.status == "approved":
                for i, name in enumerate(random.sample(product_names, 8)):
                    sku = f"SKU-{store.code}-{random.randint(1000, 9999)}"
                    product = Product(
                        id=str(uuid.uuid4()),
                        name=name,
                        description=f"Fresh {name} from {store.name}",
                        sku=sku,
                        price=float(random.randint(20, 500)),
                        store_id=str(store.id),
                        is_active=True,
                        created_at=datetime.utcnow() - timedelta(days=random.randint(1, 30)),
                    )
                    db.add(product)
                    products.append(product)
        
        print(f"  ✓ Created {len(products)} products across active stores")
        await db.commit()
        
        # ===========================================
        # 5. CREATE TEST ORDERS
        # ===========================================
        print("\n🛒 Creating test orders...")
        order_count = 0
        statuses = ["pending", "confirmed", "completed", "completed", "completed"]  # More completed
        
        for store in stores:
            if store.is_active:
                num_orders = random.randint(5, 15)
                for i in range(num_orders):
                    customer = random.choice(customers)
                    status = random.choice(statuses)
                    subtotal = float(random.randint(50, 2000))
                    
                    order = Order(
                        id=str(uuid.uuid4()),
                        order_number=f"ORD-{random.randint(100000, 999999)}",
                        store_id=str(store.id),
                        store_name=store.name,
                        user_id=str(customer.id),
                        subtotal=subtotal,
                        total_amount=subtotal,
                        status=status,
                        payment_status="paid" if status in ["confirmed", "completed"] else "pending",
                        created_at=datetime.utcnow() - timedelta(days=random.randint(0, 30), hours=random.randint(0, 23)),
                    )
                    db.add(order)
                    order_count += 1
        
        print(f"  ✓ Created {order_count} orders")
        await db.commit()
        
        # ===========================================
        # 6. CREATE RFID REQUESTS
        # ===========================================
        print("\n📡 Creating RFID requests...")
        rfid_data = [
            {"store_name": "DMart Express", "manager_name": "Somu", "tag_count": 60, "purpose": "For notebooks", "priority": "Medium", "status": "pending"},
            {"store_name": "Reliance Fresh", "manager_name": "Rajesh", "tag_count": 100, "purpose": "Product tagging", "priority": "High", "status": "pending"},
            {"store_name": "BigBazaar", "manager_name": "Meera", "tag_count": 200, "purpose": "Inventory management", "priority": "High", "status": "pending"},
            {"store_name": "More Supermarket", "manager_name": "Karthik", "tag_count": 50, "purpose": "New products", "priority": "Low", "status": "approved"},
            {"store_name": "Star Bazaar", "manager_name": "Anand", "tag_count": 75, "purpose": "Seasonal items", "priority": "Medium", "status": "pending"},
        ]
        
        rfid_requests = []
        for i, data in enumerate(rfid_data):
            store_id = stores[i].id if i < len(stores) else stores[0].id
            rfid_request = RfidRequest(
                id=str(uuid.uuid4()),
                store_id=store_id,
                store_name=data["store_name"],
                manager_name=data["manager_name"],
                tag_count=data["tag_count"],
                purpose=data["purpose"],
                priority=data["priority"],
                status=data["status"],
                request_date=f"{random.randint(1,28)}/12/2025",
                expected_delivery=f"{random.randint(1,28)}/01/2026",
                admin_notes="" if data["status"] == "pending" else "Approved by admin",
                created_at=datetime.utcnow() - timedelta(days=random.randint(1, 10)),
            )
            db.add(rfid_request)
            rfid_requests.append(rfid_request)
            print(f"  ✓ Created RFID request: {data['store_name']} ({data['tag_count']} tags)")
        
        await db.commit()
        
        # ===========================================
        # SUMMARY
        # ===========================================
        print("\n" + "="*50)
        print("🎉 SEEDING COMPLETE!")
        print("="*50)
        print(f"  • Customers: {len(customers)}")
        print(f"  • Store Owners: {len(store_owners)}")
        print(f"  • Stores: {len(stores)} ({sum(1 for s in stores if s.is_active)} active, {sum(1 for s in stores if not s.is_active)} pending)")
        print(f"  • Products: {len(products)}")
        print(f"  • Orders: {order_count}")
        print(f"  • RFID Requests: {len(rfid_requests)}")
        print("\n📋 Test Credentials:")
        print("  Customer: rahul.sharma@test.com / test123")
        print("  Store: somu.dmart@test.com / store123")
        print("\n🗑️ To clean up, run:")
        print("  python seed_admin_data.py --clean")
        print("="*50)


async def clean_data():
    """Remove seeded test data."""
    async with AsyncSessionLocal() as db:
        print("🧹 Cleaning seeded data...")
        
        from sqlalchemy import text
        
        # Delete test orders
        await db.execute(text("DELETE FROM orders WHERE store_name IN ('DMart Express', 'Reliance Fresh', 'BigBazaar', 'More Supermarket')"))
        
        # Delete test products
        await db.execute(text("DELETE FROM products WHERE store_id IN (SELECT id FROM stores WHERE code LIKE '%001')"))
        
        # Delete test stores
        await db.execute(text("DELETE FROM stores WHERE code LIKE '%001'"))
        
        # Delete test users
        await db.execute(text("DELETE FROM users WHERE email LIKE '%@test.com'"))
        
        await db.commit()
        print("✅ Cleanup complete!")


if __name__ == "__main__":
    import sys
    
    if len(sys.argv) > 1 and sys.argv[1] == "--clean":
        asyncio.run(clean_data())
    else:
        asyncio.run(seed_data())
