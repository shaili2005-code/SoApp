/**
 * SoApp Dashboard — API Service Layer
 * Typed wrappers around lib/axios for every dashboard endpoint.
 * Zero hardcoded values — all data comes from backend.
 */

import api from './axios';

// ─── Shared Types ────────────────────────────────────────────
export interface TrendPoint {
    date: string;
    value: number;
}

// ─── Admin Types ─────────────────────────────────────────────
export interface AdminStats {
    stores: { total: number; pending: number; growth: number };
    users: { total: number; growth: number };
    revenue: { total: number; growth: number };
    revenue_trend: TrendPoint[];
    user_growth_trend: TrendPoint[];
    store_growth_trend: TrendPoint[];
    pending_stores: AdminStore[];
    recent_users: AdminUser[];
}

export interface AdminStore {
    id: string;
    name: string;
    address: string | null;
    city: string | null;
    status: string;
    owner_email: string;
    created_at: string;
}

export interface AdminUser {
    id: string;
    email: string;
    full_name: string | null;
    role: string;
    is_active: boolean;
    created_at: string;
}

// ─── Store Types ─────────────────────────────────────────────
export interface StoreStats {
    store_name: string;
    revenue: number;
    revenue_growth: number;
    transactions: number;
    transactions_growth: number;
    products: number;
    low_stock_count: number;
    avg_order_value: number;
    avg_items_per_order: number;
    active_rfid_tags: number;
    revenue_trend: TrendPoint[];
    order_trend: TrendPoint[];
    recent_transactions: StoreTransaction[];
    low_stock_products: LowStockProduct[];
}

export interface StoreTransaction {
    id: string;
    amount: number;
    items: number;
    payment: string;
    time: string;
}

export interface LowStockProduct {
    name: string;
    stock: number;
    threshold: number;
}

export interface StoreOrder {
    id: string;
    order_number: string;
    customer_id: string;
    total_amount: number;
    subtotal: number;
    tax_amount: number;
    payment_method: string | null;
    payment_status: string;
    status: string;
    item_count: number;
    notes: string | null;
    created_at: string | null;
    accepted_at: string | null;
    completed_at: string | null;
}

// ─── Admin API ───────────────────────────────────────────────

export async function getAdminStats(): Promise<AdminStats> {
    const { data } = await api.get('/admin/dashboard/stats');
    return data;
}

export async function getAdminStores(statusFilter?: string): Promise<{ stores: AdminStore[]; total: number }> {
    const params: Record<string, string> = {};
    if (statusFilter) params.status_filter = statusFilter;
    const { data } = await api.get('/admin/stores/', { params });
    return data;
}

export async function getAdminUsers(limit = 50): Promise<{ users: AdminUser[] }> {
    const { data } = await api.get('/admin/users/', { params: { limit } });
    return data;
}

export async function approveStore(storeId: string): Promise<{ success: boolean; message: string }> {
    const { data } = await api.patch(`/admin/stores/${storeId}/approve`);
    return data;
}

export async function rejectStore(storeId: string): Promise<{ success: boolean; message: string }> {
    const { data } = await api.patch(`/admin/stores/${storeId}/reject`);
    return data;
}

// ─── Store API ───────────────────────────────────────────────

export async function getStoreStats(): Promise<StoreStats> {
    const { data } = await api.get('/store/dashboard/stats');
    return data;
}

export async function getStoreOrders(statusFilter?: string, limit = 50): Promise<{ orders: StoreOrder[]; total: number }> {
    const params: Record<string, string | number> = { limit };
    if (statusFilter) params.status_filter = statusFilter;
    const { data } = await api.get('/store/orders/', { params });
    return data;
}

export interface StoreProfile {
    id: string;
    name: string;
    status: string;
    email: string;
    created_at: string;
    description?: string;
    address?: string;
    city?: string;
    state?: string;
    zip_code?: string;
    image_url?: string;
    logo_url?: string;
}

export async function getStoreProfile(): Promise<StoreProfile> {
    const { data } = await api.get('/store/profile');
    return data;
}
