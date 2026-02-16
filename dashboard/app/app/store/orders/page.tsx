'use client';

import { useState, useEffect, useCallback } from 'react';
import {
    Search,
    Loader2,
    AlertTriangle,
    Package,
    CheckCircle,
    XCircle,
    Clock,
    ChevronDown,
    ChevronUp,
    ShoppingBag,
} from 'lucide-react';
import api from '@/lib/axios';
import StatusBadge from '@/app/components/StatusBadge';

interface OrderItem {
    id: string;
    product_name: string;
    product_sku: string;
    quantity: number;
    unit_price: number;
    subtotal: number;
}

interface OrderData {
    id: string;
    order_number: string;
    customer_id: string;
    total_amount: number;
    subtotal: number;
    tax_amount: number;
    payment_method: string;
    payment_status: string;
    status: string;
    item_count: number;
    notes: string | null;
    created_at: string | null;
    accepted_at: string | null;
    completed_at: string | null;
}

const statusConfig: Record<string, { variant: string; label: string }> = {
    pending: { variant: 'pending', label: 'Pending' },
    accepted: { variant: 'info', label: 'Accepted' },
    completed: { variant: 'approved', label: 'Completed' },
    cancelled: { variant: 'rejected', label: 'Cancelled' },
};

function formatDate(iso: string | null): string {
    if (!iso) return '—';
    return new Date(iso).toLocaleDateString('en-US', {
        month: 'short', day: 'numeric', hour: '2-digit', minute: '2-digit',
    });
}

function formatCurrency(amount: number): string {
    return `₹${amount.toFixed(2)}`;
}

export default function StoreOrdersPage() {
    const [orders, setOrders] = useState<OrderData[]>([]);
    const [total, setTotal] = useState(0);
    const [isLoading, setIsLoading] = useState(true);
    const [statusFilter, setStatusFilter] = useState<string>('');
    const [error, setError] = useState('');
    const [actionLoading, setActionLoading] = useState<string | null>(null);
    const [expandedOrder, setExpandedOrder] = useState<string | null>(null);
    const [orderDetails, setOrderDetails] = useState<Record<string, OrderItem[]>>({});

    const fetchOrders = useCallback(async () => {
        setIsLoading(true);
        setError('');
        try {
            const params: Record<string, string | number> = { limit: 50 };
            if (statusFilter) params.status_filter = statusFilter;
            const response = await api.get('/store/orders/', { params });
            setOrders(response.data.orders);
            setTotal(response.data.total);
        } catch (err: any) {
            setError(err?.response?.data?.detail || 'Failed to load orders');
        } finally {
            setIsLoading(false);
        }
    }, [statusFilter]);

    useEffect(() => {
        fetchOrders();
    }, [fetchOrders]);

    const handleAction = async (orderId: string, action: 'accept' | 'complete' | 'reject') => {
        setActionLoading(orderId);
        try {
            await api.put(`/store/orders/${orderId}/${action}`);
            fetchOrders();
        } catch (err: any) {
            setError(err?.response?.data?.detail || `Failed to ${action} order`);
        } finally {
            setActionLoading(null);
        }
    };

    const toggleDetails = async (orderId: string) => {
        if (expandedOrder === orderId) {
            setExpandedOrder(null);
            return;
        }
        setExpandedOrder(orderId);
        if (!orderDetails[orderId]) {
            try {
                const response = await api.get(`/store/orders/${orderId}`);
                setOrderDetails(prev => ({ ...prev, [orderId]: response.data.items || [] }));
            } catch {
                // silently fail — row still shows
            }
        }
    };

    if (error && !orders.length) {
        return (
            <div className="flex items-center justify-center min-h-[50vh]">
                <div className="text-center p-8 bg-bg-surface border border-danger/20 rounded-2xl max-w-md">
                    <AlertTriangle className="w-12 h-12 text-danger mx-auto mb-4" />
                    <h3 className="text-lg font-bold text-text-primary mb-2">Failed to load orders</h3>
                    <p className="text-text-secondary text-sm mb-6">{error}</p>
                    <button onClick={fetchOrders} className="px-6 py-2.5 rounded-xl bg-brand-indigo text-white font-semibold hover:bg-brand-indigo-light transition-colors">
                        Retry
                    </button>
                </div>
            </div>
        );
    }

    return (
        <div className="space-y-6">
            {/* Header */}
            <div className="flex flex-col sm:flex-row gap-4 justify-between items-start sm:items-center">
                <div>
                    <h2 className="text-2xl font-bold text-text-primary tracking-tight">Orders</h2>
                    <p className="text-text-muted text-sm mt-1">
                        {isLoading ? 'Loading…' : `${total} total order${total !== 1 ? 's' : ''}`}
                    </p>
                </div>
                <div className="flex gap-3">
                    <select
                        className="px-4 py-2.5 border border-border-subtle rounded-xl bg-bg-surface text-text-primary text-sm focus:outline-none focus:border-brand-cyan/50 focus:ring-2 focus:ring-brand-cyan/10 transition-all"
                        value={statusFilter}
                        onChange={(e) => setStatusFilter(e.target.value)}
                    >
                        <option value="">All Orders</option>
                        <option value="pending">Pending</option>
                        <option value="accepted">Accepted</option>
                        <option value="completed">Completed</option>
                        <option value="cancelled">Cancelled</option>
                    </select>
                </div>
            </div>

            {/* Orders Table */}
            <div className="bg-bg-surface rounded-[var(--radius-card)] border border-border-default overflow-hidden shadow-lg">
                <table className="w-full text-sm">
                    <thead>
                        <tr className="border-b border-border-default">
                            <th className="px-6 py-4 text-left text-xs font-semibold uppercase tracking-wider text-text-muted w-8"></th>
                            <th className="px-6 py-4 text-left text-xs font-semibold uppercase tracking-wider text-text-muted">Order</th>
                            <th className="px-6 py-4 text-left text-xs font-semibold uppercase tracking-wider text-text-muted">Date</th>
                            <th className="px-6 py-4 text-left text-xs font-semibold uppercase tracking-wider text-text-muted">Items</th>
                            <th className="px-6 py-4 text-left text-xs font-semibold uppercase tracking-wider text-text-muted">Total</th>
                            <th className="px-6 py-4 text-left text-xs font-semibold uppercase tracking-wider text-text-muted">Payment</th>
                            <th className="px-6 py-4 text-left text-xs font-semibold uppercase tracking-wider text-text-muted">Status</th>
                            <th className="px-6 py-4 text-right text-xs font-semibold uppercase tracking-wider text-text-muted">Actions</th>
                        </tr>
                    </thead>
                    <tbody>
                        {isLoading ? (
                            <tr>
                                <td colSpan={8} className="px-6 py-16 text-center">
                                    <Loader2 className="w-6 h-6 animate-spin text-brand-cyan mx-auto mb-2" />
                                    <span className="text-text-muted text-sm">Loading orders…</span>
                                </td>
                            </tr>
                        ) : orders.length === 0 ? (
                            <tr>
                                <td colSpan={8} className="px-6 py-16 text-center">
                                    <ShoppingBag className="w-10 h-10 text-text-muted/30 mx-auto mb-3" />
                                    <p className="text-text-muted text-sm">
                                        {statusFilter ? 'No orders match this filter.' : 'No orders yet.'}
                                    </p>
                                </td>
                            </tr>
                        ) : (
                            orders.map((order) => {
                                const cfg = statusConfig[order.status] || { variant: 'inactive', label: order.status };
                                const isExpanded = expandedOrder === order.id;
                                const items = orderDetails[order.id];

                                return (
                                    <>
                                        <tr key={order.id} className="border-b border-border-default/50 table-row-hover transition-colors cursor-pointer" onClick={() => toggleDetails(order.id)}>
                                            <td className="pl-6 py-4">
                                                {isExpanded ? <ChevronUp className="w-4 h-4 text-text-muted" /> : <ChevronDown className="w-4 h-4 text-text-muted" />}
                                            </td>
                                            <td className="px-6 py-4">
                                                <div className="font-semibold text-text-primary font-mono text-xs">
                                                    #{order.order_number || order.id.slice(0, 8)}
                                                </div>
                                            </td>
                                            <td className="px-6 py-4 text-text-secondary text-xs">
                                                {formatDate(order.created_at)}
                                            </td>
                                            <td className="px-6 py-4 text-text-primary">
                                                {order.item_count} item{order.item_count !== 1 ? 's' : ''}
                                            </td>
                                            <td className="px-6 py-4 text-text-primary font-semibold">
                                                {formatCurrency(order.total_amount)}
                                            </td>
                                            <td className="px-6 py-4">
                                                <span className="text-xs text-text-muted capitalize">{order.payment_method || '—'}</span>
                                            </td>
                                            <td className="px-6 py-4">
                                                <StatusBadge variant={cfg.variant as any}>{cfg.label}</StatusBadge>
                                            </td>
                                            <td className="px-6 py-4 text-right" onClick={(e) => e.stopPropagation()}>
                                                <div className="flex justify-end gap-2">
                                                    {order.status === 'pending' && (
                                                        <>
                                                            <button
                                                                onClick={() => handleAction(order.id, 'accept')}
                                                                disabled={actionLoading === order.id}
                                                                className="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-lg bg-brand-cyan/15 text-brand-cyan text-xs font-semibold hover:bg-brand-cyan/25 transition-colors border border-brand-cyan/20 disabled:opacity-50"
                                                            >
                                                                {actionLoading === order.id ? <Loader2 className="w-3 h-3 animate-spin" /> : <CheckCircle className="w-3.5 h-3.5" />}
                                                                Accept
                                                            </button>
                                                            <button
                                                                onClick={() => handleAction(order.id, 'reject')}
                                                                disabled={actionLoading === order.id}
                                                                className="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-lg bg-danger/15 text-danger text-xs font-semibold hover:bg-danger/25 transition-colors border border-danger/20 disabled:opacity-50"
                                                            >
                                                                <XCircle className="w-3.5 h-3.5" /> Reject
                                                            </button>
                                                        </>
                                                    )}
                                                    {order.status === 'accepted' && (
                                                        <button
                                                            onClick={() => handleAction(order.id, 'complete')}
                                                            disabled={actionLoading === order.id}
                                                            className="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-lg bg-success/15 text-success text-xs font-semibold hover:bg-success/25 transition-colors border border-success/20 disabled:opacity-50"
                                                        >
                                                            {actionLoading === order.id ? <Loader2 className="w-3 h-3 animate-spin" /> : <CheckCircle className="w-3.5 h-3.5" />}
                                                            Complete
                                                        </button>
                                                    )}
                                                </div>
                                            </td>
                                        </tr>
                                        {/* Expanded Details */}
                                        {isExpanded && (
                                            <tr key={`${order.id}-details`} className="bg-bg-deep/50">
                                                <td colSpan={8} className="px-10 py-4">
                                                    <div className="grid grid-cols-3 gap-6 mb-4 text-xs">
                                                        <div>
                                                            <span className="text-text-muted block mb-1">Subtotal</span>
                                                            <span className="text-text-primary font-semibold">{formatCurrency(order.subtotal)}</span>
                                                        </div>
                                                        <div>
                                                            <span className="text-text-muted block mb-1">Tax</span>
                                                            <span className="text-text-primary font-semibold">{formatCurrency(order.tax_amount)}</span>
                                                        </div>
                                                        <div>
                                                            <span className="text-text-muted block mb-1">Payment Status</span>
                                                            <span className="text-text-primary font-semibold capitalize">{order.payment_status || '—'}</span>
                                                        </div>
                                                    </div>
                                                    {order.notes && (
                                                        <p className="text-xs text-text-muted italic mb-4">Note: {order.notes}</p>
                                                    )}
                                                    {items ? (
                                                        items.length > 0 ? (
                                                            <table className="w-full text-xs">
                                                                <thead>
                                                                    <tr className="border-b border-border-default/30">
                                                                        <th className="text-left py-2 text-text-muted font-semibold">Product</th>
                                                                        <th className="text-left py-2 text-text-muted font-semibold">SKU</th>
                                                                        <th className="text-right py-2 text-text-muted font-semibold">Qty</th>
                                                                        <th className="text-right py-2 text-text-muted font-semibold">Unit Price</th>
                                                                        <th className="text-right py-2 text-text-muted font-semibold">Subtotal</th>
                                                                    </tr>
                                                                </thead>
                                                                <tbody>
                                                                    {items.map((item) => (
                                                                        <tr key={item.id} className="border-b border-border-default/20">
                                                                            <td className="py-2 text-text-primary">{item.product_name}</td>
                                                                            <td className="py-2 text-text-muted font-mono">{item.product_sku}</td>
                                                                            <td className="py-2 text-text-primary text-right">{item.quantity}</td>
                                                                            <td className="py-2 text-text-primary text-right">{formatCurrency(item.unit_price)}</td>
                                                                            <td className="py-2 text-text-primary text-right font-semibold">{formatCurrency(item.subtotal)}</td>
                                                                        </tr>
                                                                    ))}
                                                                </tbody>
                                                            </table>
                                                        ) : (
                                                            <p className="text-xs text-text-muted">No item details available.</p>
                                                        )
                                                    ) : (
                                                        <div className="flex items-center gap-2 text-text-muted text-xs">
                                                            <Loader2 className="w-3 h-3 animate-spin" /> Loading items…
                                                        </div>
                                                    )}
                                                </td>
                                            </tr>
                                        )}
                                    </>
                                );
                            })
                        )}
                    </tbody>
                </table>

                {/* Footer */}
                {!isLoading && orders.length > 0 && (
                    <div className="px-6 py-4 border-t border-border-default flex items-center justify-between text-sm text-text-muted">
                        <span>Showing {orders.length} of {total} orders</span>
                    </div>
                )}
            </div>
        </div>
    );
}
