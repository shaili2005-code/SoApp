
import asyncio
import os
import sys
import uuid
from datetime import datetime

# Add parent directory to path
sys.path.append(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from sqlalchemy import select, delete
from fastapi.testclient import TestClient
from app.main import app
from app.db.database import engine, Base
from app.models import User, Store, Product, RfidTag, NFCTag, CartItem, Order
from app.core.security import create_access_token

from httpx import AsyncClient, ASGITransport

async def run_verification():
    print("🚀 Starting Phase 6 Refined Verification...")
    
    # Create Session
    from app.db.database import AsyncSessionLocal
    db = AsyncSessionLocal()

    try:
        # 1. Setup Data
        print("--> Setting up Test Data...")
        
        # User
        user_id = str(uuid.uuid4())
        print(f"    Creating User {user_id}...")
        user = User(
            id=user_id,
            email=f"test_p6_{uuid.uuid4()}@example.com",
            hashed_password="hashed_secret",
            full_name="Test User P6",
            role="customer",
            is_active=True
        )
        db.add(user)
        await db.flush()
        
        # Store
        store_id = str(uuid.uuid4())
        print(f"    Creating Store {store_id}...")
        store = Store(
            id=store_id,
            owner_id=str(uuid.uuid4()), # Dummy owner
            name="Test Store P6",
            code=f"ST-P6-{uuid.uuid4().hex[:6]}",
            status="approved"
        )
        db.add(store)
        await db.flush()
        
        # Product
        product_id = str(uuid.uuid4())
        tag_uid = f"uid_p6_{uuid.uuid4()}"
        print(f"    Creating Product {product_id} with Tag {tag_uid}...")
        product = Product(
            id=product_id,
            store_id=store_id,
            name="Test RFID Product",
            sku=f"SKU-P6-{uuid.uuid4()}",
            price=10.0,
            stock_quantity=10,
            nfc_tag_id=tag_uid, # Main UID
            is_active=True
        )
        db.add(product)
        await db.flush()
        
        # RFID Tag
        print("    Creating RFID Tag...")
        rfid_tag_obj = RfidTag(
            id=str(uuid.uuid4()),
            product_id=product_id,
            store_id=store_id,
            tag_uid=tag_uid,
            sku=product.sku,
            status="available"
        )
        db.add(rfid_tag_obj)
        
        await db.commit()
        await db.refresh(user)
        
        # Token
        headers = {"Authorization": f"Bearer {create_access_token({'sub': user.id})}"}
        
        # USE ASYNC CLIENT
        async with AsyncClient(transport=ASGITransport(app=app), base_url="http://test") as client:
        
            # 2. Test Check-In
            print("--> Testing Check-In...")
            resp = await client.post(
                "/api/v1/customer/store/check-in",
                json={"store_id": store_id},
                headers=headers
            )
            assert resp.status_code == 200, f"Check-In failed: {resp.text}"
            print("    ✅ Check-In Successful")
            
            # 3. Test Scan (Strict Context)
            print("--> Testing Scan...")
            resp = await client.post(
                "/api/v1/customer/scan/",
                json={"tag_uid": tag_uid},  # No store_id sent!
                headers=headers
            )
            assert resp.status_code == 200, f"Scan failed: {resp.text}"
            data = resp.json()
            assert data["type"] == "product"
            assert data["data"]["id"] == product_id
            print("    ✅ Scan Successful (Context Verified)")
            
            # 4. Add to Cart (RFID)
            print("--> Testing Add to Cart (RFID)...")
            resp = await client.post(
                "/api/v1/customer/cart/add",
                json={"nfc_tag_id": tag_uid, "quantity": 1},
                headers=headers
            )
            assert resp.status_code == 200, f"Add to Cart failed: {resp.text}"
            print("    ✅ Add to Cart Successful")
            
            # 5. Checkout
            print("--> Testing Checkout...")
            resp = await client.post(
                "/api/v1/customer/orders/checkout",
                json={
                    "store_id": store_id,
                    "payment_method": "card"
                },
                headers=headers
            )
            assert resp.status_code == 200, f"Checkout failed: {resp.text}"
            print("    ✅ Checkout Successful")
            
            # 6. Verify Post-Checkout State
            print("--> Verifying State...")
            # Verify RfidTag status is SOLD
            # Need to query distinct session to see changes?
            # db session is still open.
            await db.refresh(rfid_tag_obj)
            # Re-fetch from DB to be sure
            result = await db.execute(select(RfidTag).where(RfidTag.id == rfid_tag_obj.id))
            fresh_tag = result.scalar_one()
            assert fresh_tag.status == "sold", f"Tag status is {fresh_tag.status}, expected 'sold'"
            print("    ✅ Tag Status is SOLD")
            
            # 7. Anti-Reuse Scan
            print("--> Testing Anti-Reuse Scan...")
            resp = await client.post(
                "/api/v1/customer/scan/",
                json={"tag_uid": tag_uid},
                headers=headers
            )
            assert resp.status_code == 400, f"Anti-Reuse Failed: Expected 400, got {resp.status_code}"
            assert "already been sold" in resp.text, "Expected 'already been sold' message"
            print("    ✅ Anti-Reuse Successful (Scan Rejected)")
        
    except Exception as e:
        print(f"❌ Error: {e}")
        import traceback
        traceback.print_exc()
    finally:
        await db.close()
        await engine.dispose()

if __name__ == "__main__":
    asyncio.run(run_verification())
