-- ============================================================================
-- Supabase Row Level Security (RLS) Policies for SoApp
-- ============================================================================

-- 1. Enable RLS on tables
ALTER TABLE products ENABLE ROW LEVEL SECURITY;
ALTER TABLE orders ENABLE ROW LEVEL SECURITY;
ALTER TABLE order_items ENABLE ROW LEVEL SECURITY;

-- ============================================================================
-- PRODUCTS POLICIES
-- ============================================================================

-- READ: Everyone can view active products (Customers need to scan/browse)
-- For a strictly private store, we could limit this, but generally products are public.
CREATE POLICY "Public products are viewable by everyone" 
ON products FOR SELECT 
USING ( true );

-- WRITE (Insert/Update/Delete): Only Store Owners for their OWN store
-- Requires: users.store_id to match products.store_id
CREATE POLICY "Store Owners can manage their own products" 
ON products FOR ALL 
USING (
  store_id IN (
    SELECT store_id FROM users 
    WHERE id = auth.uid()
  )
);

-- ============================================================================
-- ORDERS POLICIES
-- ============================================================================

-- READ: 
-- 1. Customers can see their own orders (user_id matches)
-- 2. Store Owners can see orders for their store (store_id matches)
-- 3. Admins can see all orders (implementation depends on admin role handling in Supabase)

CREATE POLICY "Users can see their own orders" 
ON orders FOR SELECT 
USING (
  auth.uid()::text = user_id
);

CREATE POLICY "Store Owners can see orders for their store" 
ON orders FOR SELECT 
USING (
  store_id IN (
    SELECT store_id FROM users 
    WHERE id = auth.uid()
  )
);

-- WRITE (Insert):
-- Customers can create orders (for themselves)
CREATE POLICY "Customers can create orders" 
ON orders FOR INSERT 
WITH CHECK (
  auth.uid()::text = user_id
);

-- ============================================================================
-- ORDER ITEMS POLICIES
-- ============================================================================

-- READ: Accessible if the parent order is accessible
CREATE POLICY "Order items are viewable if parent order is viewable" 
ON order_items FOR SELECT 
USING (
  EXISTS (
    SELECT 1 FROM orders 
    WHERE orders.id = order_items.order_id 
    AND (
      -- Customer check
      orders.user_id = auth.uid()::text
      OR 
      -- Store Owner check
      orders.store_id IN (
        SELECT store_id FROM users 
        WHERE id = auth.uid()
      )
    )
  )
);

-- WRITE (Insert): Customers can add items to their own orders
CREATE POLICY "Customers can add items to their orders" 
ON order_items FOR INSERT 
WITH CHECK (
  EXISTS (
    SELECT 1 FROM orders 
    WHERE orders.id = order_items.order_id 
    AND orders.user_id = auth.uid()::text
  )
);
