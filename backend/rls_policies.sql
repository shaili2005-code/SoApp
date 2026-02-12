-- Enable RLS
ALTER TABLE products ENABLE ROW LEVEL SECURITY;
ALTER TABLE orders ENABLE ROW LEVEL SECURITY;

-- PRODUCTS POLICIES
-- 1. Customers can view active products
CREATE POLICY "Customers can view active products" 
ON products FOR SELECT 
TO authenticated 
USING (is_active = true);

-- 2. Store Owners can do everything with THEIR products
CREATE POLICY "Store owners manage their own products" 
ON products FOR ALL 
TO authenticated 
USING (
    store_id IN (
        SELECT store_id FROM users 
        WHERE id = auth.uid()
    )
);

-- 3. Admins have full access
-- Note: Assuming admins have a way to identified via auth.uid() or a specific claim/role table check if needed.
-- But typically we might rely on the backend via service role if the backend is doing admin tasks.
-- If using RLS for Admin via frontend directly:
-- CREATE POLICY "Admins have full access" ON products FOR ALL TO authenticated USING (
--    EXISTS (SELECT 1 FROM users WHERE id = auth.uid() AND role = 'admin')
-- );


-- ORDERS POLICIES
-- 1. Customers can view/create their own orders
CREATE POLICY "Customers manage own orders" 
ON orders FOR ALL 
TO authenticated 
USING (user_id = auth.uid())
WITH CHECK (user_id = auth.uid());

-- 2. Store Owners can view orders for their store
CREATE POLICY "Store owners view store orders" 
ON orders FOR SELECT 
TO authenticated 
USING (
    store_id IN (
        SELECT store_id FROM users 
        WHERE id = auth.uid()
    )
);

-- 3. Store Owners can update status of orders for their store
CREATE POLICY "Store owners update store orders" 
ON orders FOR UPDATE
TO authenticated 
USING (
    store_id IN (
        SELECT store_id FROM users 
        WHERE id = auth.uid()
    )
);

