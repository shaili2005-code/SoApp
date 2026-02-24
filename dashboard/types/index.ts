/**
 * Centralized TypeScript types for SoApp Dashboard
 */

// ─── Auth Types ──────────────────────────────────────────────
export interface User {
    id: string;
    email: string;
    full_name?: string;
    role: 'customer' | 'store' | 'admin';
    is_active: boolean;
    created_at?: string;
}

export interface JwtPayload {
    sub: string;
    role?: string;
    email?: string;
    full_name?: string;
    exp: number;
}

// ─── API Response Types ──────────────────────────────────────
export interface ApiResponse<T = unknown> {
    success: boolean;
    message?: string;
    data?: T;
}

export interface PaginatedResponse<T> {
    items: T[];
    total: number;
    page: number;
    limit: number;
}

// ─── Trend/Chart Types ───────────────────────────────────────
export interface TrendPoint {
    date: string;
    value: number;
}

// ─── Store Types ─────────────────────────────────────────────
export interface Store {
    id: string;
    name: string;
    code?: string;
    description?: string;
    email?: string;
    phone?: string;
    address?: string;
    city?: string;
    state?: string;
    country?: string;
    zip_code?: string;
    status: 'pending' | 'approved' | 'rejected' | 'blocked';
    is_active: boolean;
    image_url?: string;
    logo_url?: string;
    hours?: Record<string, string>;
    created_at?: string;
    owner_email?: string;
}

// ─── Product Types ───────────────────────────────────────────
export interface Product {
    id: string;
    name: string;
    sku: string;
    category: string;
    price: number;
    stock_quantity: number;
    nfc_tag_id?: string;
    description?: string;
    is_active: boolean;
    store_id?: string;
    created_at?: string;
}

// ─── Order Types ─────────────────────────────────────────────
export interface Order {
    id: string;
    order_number: string;
    customer_id: string;
    store_id: string;
    total_amount: number;
    subtotal: number;
    tax_amount: number;
    item_count: number;
    status: 'pending' | 'accepted' | 'processing' | 'completed' | 'cancelled' | 'refunded';
    payment_method?: string;
    payment_status: string;
    notes?: string;
    created_at?: string;
    completed_at?: string;
}

export interface OrderItem {
    id: string;
    order_id: string;
    product_id: string;
    product_name: string;
    product_sku: string;
    quantity: number;
    unit_price: number;
    subtotal: number;
}

// ─── RFID Types ──────────────────────────────────────────────
export interface RfidTag {
    id: string;
    uid: string;
    product_id: string;
    product_name?: string;
    sku?: string;
    store_id: string;
    store_name?: string;
    status: 'active' | 'sold' | 'damaged';
    created_at?: string;
    last_scanned?: string;
}

// ─── Support Types ───────────────────────────────────────────
export interface SupportTicket {
    id: string;
    subject: string;
    user_id: string;
    user_name?: string;
    user_email?: string;
    status: 'open' | 'in_progress' | 'resolved' | 'closed';
    priority: 'low' | 'medium' | 'high' | 'critical';
    category: string;
    created_at: string;
    updated_at?: string;
}

export interface TicketMessage {
    id: string;
    ticket_id: string;
    sender_id: string;
    sender_name: string;
    content: string;
    is_admin: boolean;
    created_at: string;
}
