"""
Admin Dashboard API Routes
==========================
Production-level admin endpoints for the SoApp Admin Dashboard.
All endpoints require admin role authentication.

Features:
- Dashboard overview with stats
- Store management (view, approve, reject)
- Customer management
- Support tickets
- Recent activities

Author: SoApp Team
"""

from typing import List, Optional
from datetime import datetime
from fastapi import APIRouter, Depends, HTTPException, status, Query
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy.future import select
from sqlalchemy import func, desc, and_, or_
import logging

from app.db.database import get_db
from app.core.security import require_admin, TokenPayload
from app.models.user import User
from app.models.store import Store
from app.models.order import Order
from app.models.product import Product

# Configure logging
logger = logging.getLogger(__name__)

router = APIRouter(tags=["Admin Dashboard"])


# ============================================================
# DASHBOARD OVERVIEW
# ============================================================

@router.get("/dashboard/stats")
async def get_dashboard_stats(
    user: TokenPayload = Depends(require_admin),
    db: AsyncSession = Depends(get_db)
):
    """
    Get dashboard overview statistics.
    
    Returns:
        - total_stores: Count of approved stores
        - total_customers: Count of customers
        - total_orders: Count of all orders
        - revenue_generated: Sum of completed order amounts
        - pending_stores: Count of pending store applications
        - new_orders: Count of orders from today
        - active_tickets: Count of open support tickets (placeholder)
    """
    logger.info(f"Admin {user.user_id} fetching dashboard stats")
    
    try:
        # Total approved stores
        stores_result = await db.execute(
            select(func.count(Store.id)).where(Store.status == "approved")
        )
        total_stores = stores_result.scalar() or 0
        
        # Total customers
        customers_result = await db.execute(
            select(func.count(User.id)).where(User.role == "customer")
        )
        total_customers = customers_result.scalar() or 0
        
        # Total orders
        orders_result = await db.execute(
            select(func.count(Order.id))
        )
        total_orders = orders_result.scalar() or 0
        
        # Revenue generated (from completed orders)
        revenue_result = await db.execute(
            select(func.sum(Order.total_amount)).where(Order.status == "completed")
        )
        revenue_generated = float(revenue_result.scalar() or 0)
        
        # Pending store applications
        pending_result = await db.execute(
            select(func.count(Store.id)).where(Store.status == "pending")
        )
        pending_stores = pending_result.scalar() or 0
        
        # New orders today (placeholder - using all pending orders for now)
        new_orders_result = await db.execute(
            select(func.count(Order.id)).where(Order.status == "pending")
        )
        new_orders = new_orders_result.scalar() or 0
        
        return {
            "total_stores": total_stores,
            "total_customers": total_customers,
            "total_orders": total_orders,
            "revenue_generated": revenue_generated,
            "pending_stores": pending_stores,
            "new_orders": new_orders,
            "active_tickets": 0,  # TODO: Implement support ticket counting when system is built
            "last_updated": datetime.utcnow().isoformat()
        }
        
    except Exception as e:
        logger.error(f"Error fetching dashboard stats: {e}")
        raise HTTPException(status_code=500, detail="Failed to fetch dashboard stats")


@router.get("/dashboard/activities")
async def get_recent_activities(
    limit: int = Query(10, ge=1, le=50),
    user: TokenPayload = Depends(require_admin),
    db: AsyncSession = Depends(get_db)
):
    """
    Get recent platform activities for the dashboard.
    
    Returns list of recent activities including:
    - New store applications
    - Recent orders
    - Support tickets
    """
    logger.info(f"Admin {user.user_id} fetching recent activities")
    
    activities = []
    
    try:
        # Check pending stores
        pending_result = await db.execute(
            select(func.count(Store.id)).where(Store.status == "pending")
        )
        pending_count = pending_result.scalar() or 0
        
        if pending_count > 0:
            activities.append({
                "type": "store_approval",
                "icon": "store",
                "color": "orange",
                "title": f"{pending_count} pending store approval(s)",
                "subtitle": "Review required",
                "count": pending_count
            })
        else:
            activities.append({
                "type": "store_approval",
                "icon": "check_circle",
                "color": "green",
                "title": "No pending store approvals",
                "subtitle": "All caught up",
                "count": 0
            })
        
        # Check new orders
        new_orders_result = await db.execute(
            select(func.count(Order.id)).where(Order.status == "pending")
        )
        new_orders = new_orders_result.scalar() or 0
        
        if new_orders > 0:
            activities.append({
                "type": "new_orders",
                "icon": "shopping_cart",
                "color": "blue",
                "title": f"{new_orders} new order(s)",
                "subtitle": "Awaiting processing",
                "count": new_orders
            })
        else:
            activities.append({
                "type": "new_orders",
                "icon": "check_circle",
                "color": "green",
                "title": "No new orders",
                "subtitle": "All caught up",
                "count": 0
            })
        
        # Placeholder for support tickets - TODO: implement when support system is built
        activities.append({
            "type": "support_tickets",
            "icon": "support_agent",
            "color": "gray",
            "title": "Support system coming soon",
            "subtitle": "Feature in development",
            "count": 0
        })
        
        return {"activities": activities}
        
    except Exception as e:
        logger.error(f"Error fetching activities: {e}")
        return {"activities": []}


# ============================================================
# STORE MANAGEMENT
# ============================================================

@router.get("/stores")
async def get_all_stores(
    status_filter: Optional[str] = Query(None, description="Filter by status: approved, pending, rejected"),
    category: Optional[str] = Query(None, description="Filter by category"),
    search: Optional[str] = Query(None, description="Search by name or email"),
    limit: int = Query(50, ge=1, le=100),
    offset: int = Query(0, ge=0),
    user: TokenPayload = Depends(require_admin),
    db: AsyncSession = Depends(get_db)
):
    """
    Get all stores with optional filters.
    
    Filters:
    - status: approved, pending, rejected
    - category: retail, restaurant, grocery, other
    - search: Search in name and email
    """
    logger.info(f"Admin {user.user_id} fetching stores (status={status_filter}, category={category})")
    
    try:
        query = select(Store).order_by(desc(Store.created_at))
        
        # Apply filters
        if status_filter:
            query = query.where(Store.status == status_filter)
        
        if category:
            query = query.where(Store.category == category)
        
        if search:
            search_term = f"%{search}%"
            query = query.where(
                or_(
                    Store.name.ilike(search_term),
                    Store.email.ilike(search_term)
                )
            )
        
        # Get count
        count_query = select(func.count()).select_from(query.subquery())
        count_result = await db.execute(count_query)
        total = count_result.scalar() or 0
        
        # Apply pagination
        query = query.limit(limit).offset(offset)
        result = await db.execute(query)
        stores = result.scalars().all()
        
        # Count by status
        approved_result = await db.execute(
            select(func.count(Store.id)).where(Store.status == "approved")
        )
        approved_count = approved_result.scalar() or 0
        
        pending_result = await db.execute(
            select(func.count(Store.id)).where(Store.status == "pending")
        )
        pending_count = pending_result.scalar() or 0
        
        return {
            "stores": [
                {
                    "id": str(s.id),
                    "name": s.name,
                    "email": s.email,
                    "phone": s.phone,
                    "pincode": s.zip_code,
                    "address": s.address,
                    "category": getattr(s, 'category', 'retail'),
                    "status": s.status,
                    "is_active": s.is_active,
                    "store_size": getattr(s, 'store_size', 0),
                    "product_count": getattr(s, 'product_count', 0),
                    "revenue": getattr(s, 'total_revenue', 0),
                    "created_at": s.created_at.isoformat() if s.created_at else None,
                }
                for s in stores
            ],
            "total": total,
            "approved_count": approved_count,
            "pending_count": pending_count,
        }
        
    except Exception as e:
        logger.error(f"Error fetching stores: {e}")
        raise HTTPException(status_code=500, detail="Failed to fetch stores")


@router.get("/stores/pending")
async def get_pending_stores(
    category: Optional[str] = Query(None),
    search: Optional[str] = Query(None),
    user: TokenPayload = Depends(require_admin),
    db: AsyncSession = Depends(get_db)
):
    """
    Get pending store applications for approval.
    """
    logger.info(f"Admin {user.user_id} fetching pending stores")
    
    try:
        query = select(Store).where(Store.status == "pending").order_by(desc(Store.created_at))
        
        if category:
            query = query.where(Store.category == category)
        
        if search:
            search_term = f"%{search}%"
            query = query.where(
                or_(Store.name.ilike(search_term), Store.email.ilike(search_term))
            )
        
        result = await db.execute(query)
        stores = result.scalars().all()
        
        return {
            "stores": [
                {
                    "id": str(s.id),
                    "name": s.name,
                    "email": s.email,
                    "phone": s.phone,
                    "pincode": s.zip_code,
                    "address": s.address,
                    "category": getattr(s, 'category', 'retail'),
                    "status": s.status,
                    "created_at": s.created_at.isoformat() if s.created_at else None,
                }
                for s in stores
            ],
            "pending_count": len(stores),
        }
        
    except Exception as e:
        logger.error(f"Error fetching pending stores: {e}")
        raise HTTPException(status_code=500, detail="Failed to fetch pending stores")


@router.get("/stores/{store_id}")
async def get_store_details(
    store_id: str,
    user: TokenPayload = Depends(require_admin),
    db: AsyncSession = Depends(get_db)
):
    """
    Get detailed store information including revenue.
    """
    logger.info(f"Admin {user.user_id} fetching store details: {store_id}")
    
    try:
        result = await db.execute(select(Store).where(Store.id == store_id))
        store = result.scalar_one_or_none()
        
        if not store:
            raise HTTPException(status_code=404, detail="Store not found")
        
        # Get store owner info
        owner_result = await db.execute(select(User).where(User.id == store.owner_id))
        owner = owner_result.scalar_one_or_none()
        
        # Calculate revenue from orders
        revenue_result = await db.execute(
            select(func.sum(Order.total_amount)).where(
                and_(Order.store_id == store_id, Order.status == "completed")
            )
        )
        store_revenue = float(revenue_result.scalar() or 0)
        
        # Calculate SoApp commission (1%)
        soapp_commission = store_revenue * 0.01
        
        # Count products
        product_result = await db.execute(
            select(func.count(Product.id)).where(Product.store_id == store_id)
        )
        product_count = product_result.scalar() or 0
        
        # Count confirmed orders
        order_count_result = await db.execute(
            select(func.count(Order.id)).where(
                and_(Order.store_id == store_id, Order.status == "completed")
            )
        )
        confirmed_orders = order_count_result.scalar() or 0
        
        return {
            "store": {
                "id": str(store.id),
                "name": store.name,
                "manager_name": owner.full_name if owner else "Unknown",
                "email": store.email,
                "phone": store.phone,
                "pincode": store.pincode,
                "address": store.address,
                "store_size": getattr(store, 'store_size', 0),
                "product_volume": product_count,
                "status": store.status,
                "category": getattr(store, 'category', 'retail'),
                "image_url": getattr(store, 'image_url', None),
            },
            "performance": {
                "store_revenue": store_revenue,
                "confirmed_orders": confirmed_orders,
                "soapp_commission": soapp_commission,
                "commission_rate": 0.01,
                "total_products": product_count,
            }
        }
        
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error fetching store details: {e}")
        raise HTTPException(status_code=500, detail="Failed to fetch store details")


@router.patch("/stores/{store_id}/approve")
async def approve_store(
    store_id: str,
    user: TokenPayload = Depends(require_admin),
    db: AsyncSession = Depends(get_db)
):
    """
    Approve a pending store application.
    """
    logger.info(f"Admin {user.user_id} approving store: {store_id}")
    
    try:
        result = await db.execute(select(Store).where(Store.id == store_id))
        store = result.scalar_one_or_none()
        
        if not store:
            raise HTTPException(status_code=404, detail="Store not found")
        
        store.status = "approved"
        store.is_active = True
        await db.commit()
        
        logger.info(f"Store {store_id} approved by admin {user.user_id}")
        
        return {"message": "Store approved successfully", "store_id": store_id}
        
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error approving store: {e}")
        await db.rollback()
        raise HTTPException(status_code=500, detail="Failed to approve store")


@router.patch("/stores/{store_id}/reject")
async def reject_store(
    store_id: str,
    reason: Optional[str] = None,
    user: TokenPayload = Depends(require_admin),
    db: AsyncSession = Depends(get_db)
):
    """
    Reject a pending store application.
    """
    logger.info(f"Admin {user.user_id} rejecting store: {store_id}")
    
    try:
        result = await db.execute(select(Store).where(Store.id == store_id))
        store = result.scalar_one_or_none()
        
        if not store:
            raise HTTPException(status_code=404, detail="Store not found")
        
        store.status = "rejected"
        store.is_active = False
        await db.commit()
        
        logger.info(f"Store {store_id} rejected by admin {user.user_id}")
        
        return {"message": "Store rejected", "store_id": store_id, "reason": reason}
        
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error rejecting store: {e}")
        await db.rollback()
        raise HTTPException(status_code=500, detail="Failed to reject store")


# ============================================================
# CUSTOMER MANAGEMENT
# ============================================================

@router.get("/customers")
async def get_all_customers(
    status_filter: Optional[str] = Query(None, description="active or inactive"),
    search: Optional[str] = Query(None),
    limit: int = Query(50, ge=1, le=100),
    offset: int = Query(0, ge=0),
    user: TokenPayload = Depends(require_admin),
    db: AsyncSession = Depends(get_db)
):
    """
    Get all customers with their wallet balance and order count.
    """
    logger.info(f"Admin {user.user_id} fetching customers")
    
    try:
        query = select(User).where(User.role == "customer").order_by(desc(User.created_at))
        
        if status_filter == "active":
            query = query.where(User.is_active == True)
        elif status_filter == "inactive":
            query = query.where(User.is_active == False)
        
        if search:
            search_term = f"%{search}%"
            query = query.where(
                or_(
                    User.full_name.ilike(search_term),
                    User.email.ilike(search_term),
                    User.phone.ilike(search_term)
                )
            )
        
        # Count total
        count_query = select(func.count()).select_from(query.subquery())
        count_result = await db.execute(count_query)
        total = count_result.scalar() or 0
        
        # Apply pagination
        query = query.limit(limit).offset(offset)
        result = await db.execute(query)
        customers = result.scalars().all()
        
        # Get order counts and wallet balances for each customer
        customer_data = []
        for c in customers:
            # Count orders
            order_result = await db.execute(
                select(func.count(Order.id)).where(Order.user_id == str(c.id))
            )
            order_count = order_result.scalar() or 0
            
            customer_data.append({
                "id": str(c.id),
                "full_name": c.full_name or "Unknown",
                "email": c.email,
                "phone": c.phone,
                "pincode": getattr(c, 'zip_code', None) or getattr(c, 'pincode', None),
                "avatar_url": c.avatar_url,
                "is_active": c.is_active,
                "wallet_balance": getattr(c, 'wallet_balance', 0),
                "order_count": order_count,
                "created_at": c.created_at.isoformat() if c.created_at else None,
            })
        
        return {
            "customers": customer_data,
            "total": total,
        }
        
    except Exception as e:
        logger.error(f"Error fetching customers: {e}")
        raise HTTPException(status_code=500, detail="Failed to fetch customers")


@router.get("/customers/{customer_id}")
async def get_customer_details(
    customer_id: str,
    user: TokenPayload = Depends(require_admin),
    db: AsyncSession = Depends(get_db)
):
    """
    Get detailed customer information.
    """
    logger.info(f"Admin {user.user_id} fetching customer details: {customer_id}")
    
    try:
        result = await db.execute(select(User).where(User.id == customer_id))
        customer = result.scalar_one_or_none()
        
        if not customer:
            raise HTTPException(status_code=404, detail="Customer not found")
        
        # Get order stats
        orders_result = await db.execute(
            select(Order).where(Order.user_id == customer_id).order_by(desc(Order.created_at)).limit(10)
        )
        recent_orders = orders_result.scalars().all()
        
        order_count_result = await db.execute(
            select(func.count(Order.id)).where(Order.user_id == customer_id)
        )
        total_orders = order_count_result.scalar() or 0
        
        total_spent_result = await db.execute(
            select(func.sum(Order.total_amount)).where(
                and_(Order.user_id == customer_id, Order.status == "completed")
            )
        )
        total_spent = float(total_spent_result.scalar() or 0)
        
        return {
            "customer": {
                "id": str(customer.id),
                "full_name": customer.full_name,
                "email": customer.email,
                "phone": customer.phone,
                "address": getattr(customer, 'address', None),
                "city": getattr(customer, 'city', None),
                "pincode": getattr(customer, 'zip_code', None),
                "avatar_url": customer.avatar_url,
                "is_active": customer.is_active,
                "wallet_balance": getattr(customer, 'wallet_balance', 0),
                "created_at": customer.created_at.isoformat() if customer.created_at else None,
            },
            "stats": {
                "total_orders": total_orders,
                "total_spent": total_spent,
            },
            "recent_orders": [
                {
                    "id": str(o.id),
                    "order_number": o.order_number,
                    "store_name": o.store_name,
                    "total_amount": float(o.total_amount) if o.total_amount else 0,
                    "status": o.status,
                    "created_at": o.created_at.isoformat() if o.created_at else None,
                }
                for o in recent_orders
            ]
        }
        
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error fetching customer details: {e}")
        raise HTTPException(status_code=500, detail="Failed to fetch customer details")


@router.patch("/customers/{customer_id}/toggle-status")
async def toggle_customer_status(
    customer_id: str,
    user: TokenPayload = Depends(require_admin),
    db: AsyncSession = Depends(get_db)
):
    """
    Toggle customer active status (blacklist/activate).
    """
    logger.info(f"Admin {user.user_id} toggling customer status: {customer_id}")
    
    try:
        result = await db.execute(select(User).where(User.id == customer_id))
        customer = result.scalar_one_or_none()
        
        if not customer:
            raise HTTPException(status_code=404, detail="Customer not found")
        
        # Toggle the status
        customer.is_active = not customer.is_active
        await db.commit()
        
        status_text = "activated" if customer.is_active else "blacklisted"
        logger.info(f"Customer {customer_id} {status_text} by admin {user.user_id}")
        
        return {
            "success": True,
            "message": f"Customer {status_text} successfully",
            "customer": {
                "id": str(customer.id),
                "full_name": customer.full_name,
                "is_active": customer.is_active,
            }
        }
        
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error toggling customer status: {e}")
        raise HTTPException(status_code=500, detail="Failed to update customer status")


@router.patch("/stores/{store_id}/toggle-status")
async def toggle_store_status(
    store_id: str,
    user: TokenPayload = Depends(require_admin),
    db: AsyncSession = Depends(get_db)
):
    """
    Toggle store active status (blacklist/activate).
    """
    logger.info(f"Admin {user.user_id} toggling store status: {store_id}")
    
    try:
        result = await db.execute(select(Store).where(Store.id == store_id))
        store = result.scalar_one_or_none()
        
        if not store:
            raise HTTPException(status_code=404, detail="Store not found")
        
        # Toggle the status
        store.is_active = not store.is_active
        await db.commit()
        
        status_text = "activated" if store.is_active else "blacklisted"
        logger.info(f"Store {store_id} {status_text} by admin {user.user_id}")
        
        return {
            "success": True,
            "message": f"Store {status_text} successfully",
            "store": {
                "id": str(store.id),
                "name": store.name,
                "is_active": store.is_active,
            }
        }
        
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error toggling store status: {e}")
        raise HTTPException(status_code=500, detail="Failed to update store status")


# ============================================================
# ORDERS MANAGEMENT
# ============================================================

@router.get("/orders")
async def get_all_orders(
    status_filter: Optional[str] = Query(None),
    search: Optional[str] = Query(None),
    limit: int = Query(50, ge=1, le=100),
    offset: int = Query(0, ge=0),
    user: TokenPayload = Depends(require_admin),
    db: AsyncSession = Depends(get_db)
):
    """
    Get all orders across all stores.
    """
    logger.info(f"Admin {user.user_id} fetching orders")
    
    try:
        query = select(Order).order_by(desc(Order.created_at))
        
        if status_filter:
            query = query.where(Order.status == status_filter)
        
        if search:
            search_term = f"%{search}%"
            query = query.where(
                or_(
                    Order.order_number.ilike(search_term),
                    Order.store_name.ilike(search_term)
                )
            )
        
        # Count
        count_query = select(func.count()).select_from(query.subquery())
        count_result = await db.execute(count_query)
        total = count_result.scalar() or 0
        
        # Pagination
        query = query.limit(limit).offset(offset)
        result = await db.execute(query)
        orders = result.scalars().all()
        
        return {
            "orders": [
                {
                    "id": str(o.id),
                    "order_number": o.order_number,
                    "store_id": o.store_id,
                    "store_name": o.store_name,
                    "user_id": o.user_id,
                    "total_amount": float(o.total_amount) if o.total_amount else 0,
                    "status": o.status,
                    "payment_status": o.payment_status,
                    "created_at": o.created_at.isoformat() if o.created_at else None,
                }
                for o in orders
            ],
            "total": total,
        }
        
    except Exception as e:
        logger.error(f"Error fetching orders: {e}")
        raise HTTPException(status_code=500, detail="Failed to fetch orders")


# ============================================================
# REVENUE ANALYTICS
# ============================================================

@router.get("/revenue")
async def get_revenue_analytics(
    user: TokenPayload = Depends(require_admin),
    db: AsyncSession = Depends(get_db)
):
    """
    Get platform-wide revenue analytics.
    """
    logger.info(f"Admin {user.user_id} fetching revenue analytics")
    
    try:
        # Total revenue
        revenue_result = await db.execute(
            select(func.sum(Order.total_amount)).where(Order.status == "completed")
        )
        total_revenue = float(revenue_result.scalar() or 0)
        
        # Order count
        order_count_result = await db.execute(
            select(func.count(Order.id)).where(Order.status == "completed")
        )
        completed_orders = order_count_result.scalar() or 0
        
        # Active Stores Count
        active_stores_result = await db.execute(
            select(func.count(Store.id)).where(Store.is_active == True)
        )
        active_stores_count = active_stores_result.scalar() or 0
        
        # Average order value
        avg_order_value = total_revenue / completed_orders if completed_orders > 0 else 0
        
        # SoApp commission (1%)
        soapp_commission = total_revenue * 0.01
        store_earnings = total_revenue - soapp_commission
        
        # Top stores by revenue
        # Join Store and Order to get revenue per store
        top_stores_stmt = (
            select(
                Store.id,
                Store.name,
                func.sum(Order.total_amount).label("revenue"),
                func.count(Order.id).label("orders_count")
            )
            .join(Order, Order.store_id == Store.id)
            .where(Order.status == "completed")
            .group_by(Store.id, Store.name)
            .order_by(desc("revenue"))
            .limit(5)
        )
        
        top_stores_result = await db.execute(top_stores_stmt)
        top_stores_data = top_stores_result.all()
        
        return {
            "total_revenue": total_revenue,
            "completed_orders": completed_orders,
            "active_stores_count": active_stores_count,
            "avg_order_value": avg_order_value,
            "soapp_commission": soapp_commission,
            "store_earnings": store_earnings,
            "commission_rate": 0.01,
            "top_stores": [
                {
                    "id": str(r.id),
                    "name": r.name,
                    "revenue": float(r.revenue or 0),
                    "orders_count": r.orders_count or 0
                }
                for r in top_stores_data
            ]
        }
        
    except Exception as e:
        logger.error(f"Error fetching revenue analytics: {e}")
        # Return empty/zero data instead of 500 to allow UI to render
        return {
            "total_revenue": 0,
            "completed_orders": 0,
            "active_stores_count": 0,
            "avg_order_value": 0,
            "soapp_commission": 0,
            "store_earnings": 0,
            "commission_rate": 0.01,
            "top_stores": []
        }


# ============================================================
# SUPPORT TICKETS
# ============================================================

@router.get("/support/tickets")
async def get_support_tickets(
    status_filter: Optional[str] = Query(None, description="open, closed, pending"),
    ticket_type: Optional[str] = Query(None, description="customer_store, customer_admin, store_admin"),
    search: Optional[str] = Query(None),
    user: TokenPayload = Depends(require_admin),
    db: AsyncSession = Depends(get_db)
):
    """
    Get all support tickets.
    Note: Using placeholder data until SupportTicket model is created.
    """
    logger.info(f"Admin {user.user_id} fetching support tickets")
    
    # Placeholder tickets - in production, query from SupportTicket model
    tickets = [
        {
            "id": "1",
            "subject": "Fund related",
            "description": "It hasn't been solved yet.",
            "status": "closed",
            "priority": "medium",
            "ticket_type": "customer_store",
            "customer_name": "Rahul Sharma",
            "created_at": "2025-08-28T00:45:00Z",
            "updated_at": "2025-08-28T00:48:00Z",
        },
        {
            "id": "2",
            "subject": "Payment deduction",
            "description": "I paid for 2 notebooks, but the amount got deducted without generating a receipt",
            "status": "closed",
            "priority": "medium",
            "ticket_type": "customer_store",
            "customer_name": "Priya Patel",
            "created_at": "2025-08-28T00:30:00Z",
            "updated_at": "2025-08-28T00:42:00Z",
        },
        {
            "id": "3",
            "subject": "Order not delivered",
            "description": "My order was confirmed but never delivered",
            "status": "open",
            "priority": "high",
            "ticket_type": "customer_admin",
            "customer_name": "Amit Kumar",
            "created_at": "2025-08-27T20:44:00Z",
            "updated_at": "2025-08-27T23:45:00Z",
        },
        {
            "id": "4",
            "subject": "Store dashboard issue",
            "description": "Unable to update product prices",
            "status": "pending",
            "priority": "medium",
            "ticket_type": "store_admin",
            "customer_name": "Somu (DMart)",
            "created_at": "2025-08-27T17:11:00Z",
            "updated_at": "2025-08-27T17:49:00Z",
        },
    ]
    
    # Apply filters
    if status_filter:
        tickets = [t for t in tickets if t["status"] == status_filter]
    if ticket_type:
        tickets = [t for t in tickets if t["ticket_type"] == ticket_type]
    if search:
        search = search.lower()
        tickets = [t for t in tickets if search in t["subject"].lower() or search in t["description"].lower()]
    
    # Count by type
    all_tickets = 4  # Total
    customer_store = sum(1 for t in tickets if t["ticket_type"] == "customer_store")
    customer_admin = sum(1 for t in tickets if t["ticket_type"] == "customer_admin")
    store_admin = sum(1 for t in tickets if t["ticket_type"] == "store_admin")
    
    return {
        "tickets": tickets,
        "total": len(tickets),
        "counts": {
            "all": all_tickets,
            "customer_store": customer_store,
            "customer_admin": customer_admin,
            "store_admin": store_admin,
        }
    }


# ============================================================
# RFID REQUESTS (Database-backed)
# ============================================================

from app.models.rfid_request import RfidRequest


@router.get("/rfid/requests")
async def get_rfid_requests(
    status_filter: Optional[str] = Query(None, description="pending, approved, rejected"),
    search: Optional[str] = Query(None),
    user: TokenPayload = Depends(require_admin),
    db: AsyncSession = Depends(get_db)
):
    """Get all RFID tag requests from database."""
    logger.info(f"Admin {user.user_id} fetching RFID requests")
    
    try:
        # Build query
        query = select(RfidRequest)
        
        if status_filter:
            query = query.where(RfidRequest.status == status_filter)
        
        if search:
            search_lower = f"%{search.lower()}%"
            query = query.where(
                or_(
                    func.lower(RfidRequest.store_name).like(search_lower),
                    func.lower(RfidRequest.manager_name).like(search_lower)
                )
            )
        
        query = query.order_by(desc(RfidRequest.created_at))
        
        result = await db.execute(query)
        requests = result.scalars().all()
        
        # Get stats
        stats_result = await db.execute(select(RfidRequest))
        all_requests = stats_result.scalars().all()
        
        pending = sum(1 for r in all_requests if r.status == "pending")
        approved = sum(1 for r in all_requests if r.status == "approved")
        rejected = sum(1 for r in all_requests if r.status == "rejected")
        total_tags = sum(r.tag_count for r in all_requests)
        
        return {
            "success": True,
            "requests": [r.to_dict() for r in requests],
            "total": len(requests),
            "stats": {
                "total_requests": len(all_requests),
                "pending": pending,
                "approved": approved,
                "rejected": rejected,
                "total_tags": total_tags,
            }
        }
    except Exception as e:
        logger.error(f"Error fetching RFID requests: {e}")
        return {"success": True, "requests": [], "total": 0, "stats": {}}


@router.patch("/rfid/requests/{request_id}/approve")
async def approve_rfid_request(
    request_id: str,
    user: TokenPayload = Depends(require_admin),
    db: AsyncSession = Depends(get_db)
):
    """Approve an RFID request."""
    logger.info(f"Admin {user.user_id} approving RFID request: {request_id}")
    
    result = await db.execute(select(RfidRequest).where(RfidRequest.id == request_id))
    request = result.scalar_one_or_none()
    
    if not request:
        raise HTTPException(status_code=404, detail="Request not found")
    
    request.status = "approved"
    request.admin_notes = "Approved by admin"
    await db.commit()
    await db.refresh(request)
    
    return {"success": True, "message": "RFID request approved", "request": request.to_dict()}


@router.patch("/rfid/requests/{request_id}/reject")
async def reject_rfid_request(
    request_id: str,
    reason: Optional[str] = Query(None),
    user: TokenPayload = Depends(require_admin),
    db: AsyncSession = Depends(get_db)
):
    """Reject an RFID request."""
    logger.info(f"Admin {user.user_id} rejecting RFID request: {request_id}")
    
    result = await db.execute(select(RfidRequest).where(RfidRequest.id == request_id))
    request = result.scalar_one_or_none()
    
    if not request:
        raise HTTPException(status_code=404, detail="Request not found")
    
    request.status = "rejected"
    request.admin_notes = reason or "Rejected by admin"
    await db.commit()
    await db.refresh(request)
    
    return {"success": True, "message": "RFID request rejected", "request": request.to_dict()}


@router.delete("/rfid/requests/{request_id}")
async def delete_rfid_request(
    request_id: str,
    user: TokenPayload = Depends(require_admin),
    db: AsyncSession = Depends(get_db)
):
    """Delete an RFID request (only rejected ones can be deleted)."""
    logger.info(f"Admin {user.user_id} deleting RFID request: {request_id}")
    
    result = await db.execute(select(RfidRequest).where(RfidRequest.id == request_id))
    request = result.scalar_one_or_none()
    
    if not request:
        raise HTTPException(status_code=404, detail="Request not found")
    
    if request.status != "rejected":
        raise HTTPException(status_code=400, detail="Only rejected requests can be deleted")
    
    await db.delete(request)
    await db.commit()
    
    return {"success": True, "message": "Request deleted", "request_id": request_id}


# ============================================================
# ADMIN PROFILE
# ============================================================

@router.get("/profile")
async def get_admin_profile(
    user: TokenPayload = Depends(require_admin),
    db: AsyncSession = Depends(get_db)
):
    """Get admin profile information."""
    logger.info(f"Admin {user.user_id} fetching profile")
    
    try:
        result = await db.execute(select(User).where(User.id == user.user_id))
        admin = result.scalar_one_or_none()
        
        if not admin:
            raise HTTPException(status_code=404, detail="Admin not found")
        
        return {
            "id": str(admin.id),
            "full_name": admin.full_name,
            "email": admin.email,
            "phone": admin.phone,
            "role": admin.role,
            "avatar_url": admin.avatar_url,
            "region": "Global",  # Placeholder
            "is_active": admin.is_active,
            "created_at": admin.created_at.isoformat() if admin.created_at else None,
        }
        
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error fetching admin profile: {e}")
        raise HTTPException(status_code=500, detail="Failed to fetch profile")


@router.patch("/profile")
async def update_admin_profile(
    full_name: Optional[str] = None,
    phone: Optional[str] = None,
    region: Optional[str] = None,
    user: TokenPayload = Depends(require_admin),
    db: AsyncSession = Depends(get_db)
):
    """Update admin profile."""
    logger.info(f"Admin {user.user_id} updating profile")
    
    try:
        result = await db.execute(select(User).where(User.id == user.user_id))
        admin = result.scalar_one_or_none()
        
        if not admin:
            raise HTTPException(status_code=404, detail="Admin not found")
        
        if full_name:
            admin.full_name = full_name
        if phone:
            admin.phone = phone
        
        await db.commit()
        
        return {"message": "Profile updated successfully"}
        
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error updating profile: {e}")
        await db.rollback()
        raise HTTPException(status_code=500, detail="Failed to update profile")
