'use client';

import { useState, useEffect } from 'react';
import { Search, Filter, Eye, ShoppingBag, ArrowUpRight } from 'lucide-react';
import DataTable from '@/app/components/DataTable';
import StatusBadge from '@/app/components/StatusBadge';
import { motion } from 'framer-motion';

export default function AdminOrdersPage() {
    const [orders, setOrders] = useState<any[]>([]);
    const [isLoading, setIsLoading] = useState(true);
    const [searchQuery, setSearchQuery] = useState('');

    useEffect(() => {
        const fetchOrders = async () => {
            setIsLoading(true);
            try {
                const res = await fetch(`http://127.0.0.1:8000/api/v1/admin/orders/?search=${searchQuery}`, {
                    headers: { 'Authorization': `Bearer ${localStorage.getItem('token')}` }
                });
                if (res.ok) {
                    const data = await res.json();
                    setOrders(data);
                }
            } catch (e) {
                console.error(e);
            } finally {
                setIsLoading(false);
            }
        };

        const timer = setTimeout(fetchOrders, 300); // Debounce
        return () => clearTimeout(timer);
    }, [searchQuery]);

    const columns = [
        {
            key: 'id',
            header: 'Order ID',
            render: (item: any) => (
                <div className="flex flex-col">
                    <span className="font-mono text-xs text-text-primary font-medium">{item.order_number}</span>
                    <span className="text-[10px] text-text-muted">#{item.id.substring(0, 6)}</span>
                </div>
            )
        },
        {
            key: 'customer',
            header: 'Customer',
            render: (item: any) => (
                <div className="flex items-center gap-3">
                    <div className="w-8 h-8 rounded-full bg-gradient-to-br from-brand-indigo to-brand-cyan flex items-center justify-center text-xs text-white font-bold shrink-0">
                        {item.user?.full_name?.charAt(0) || item.user?.email?.charAt(0) || '?'}
                    </div>
                    <div className="flex flex-col">
                        <span className="text-sm font-medium text-text-primary">{item.user?.full_name || 'Guest'}</span>
                        <span className="text-xs text-text-secondary">{item.user?.email}</span>
                    </div>
                </div>
            )
        },
        {
            key: 'store',
            header: 'Store',
            render: (item: any) => (
                <span className="text-sm text-text-secondary">{item.store_name || '—'}</span>
            )
        },
        {
            key: 'total',
            header: 'Total',
            render: (item: any) => (
                <span className="text-sm font-bold text-text-primary">₹{item.total_amount.toLocaleString()}</span>
            )
        },
        {
            key: 'date',
            header: 'Date',
            render: (item: any) => {
                const date = new Date(item.created_at);
                return (
                    <div className="flex flex-col">
                        <span className="text-xs text-text-primary">{date.toLocaleDateString()}</span>
                        <span className="text-[10px] text-text-muted">{date.toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' })}</span>
                    </div>
                );
            }
        },
        {
            key: 'status',
            header: 'Status',
            render: (item: any) => {
                let variant: 'active' | 'inactive' | 'warning' | 'info' = 'info';
                // Map API status to Badge variant
                switch (item.status) {
                    case 'completed': variant = 'active'; break;
                    case 'cancelled':
                    case 'refunded': variant = 'inactive'; break;
                    case 'pending': variant = 'warning'; break;
                    case 'accepted':
                    case 'processing': variant = 'info'; break;
                }

                return <StatusBadge variant={variant}>{item.status.toUpperCase()}</StatusBadge>;
            }
        },
        {
            key: 'actions',
            header: 'View',
            render: (item: any) => (
                <button className="p-1.5 hover:bg-bg-surface-hover rounded-md text-text-muted hover:text-brand-cyan transition-colors" title="View Details">
                    <ArrowUpRight size={16} />
                </button>
            )
        }
    ];

    return (
        <div className="space-y-6 max-w-7xl mx-auto">
            {/* Header */}
            <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4">
                <div>
                    <h2 className="text-2xl font-bold text-text-primary tracking-tight">Global Orders</h2>
                    <p className="text-text-secondary text-sm">Track transactions across the platform.</p>
                </div>

                {/* Search & Filter */}
                <div className="flex items-center gap-3">
                    <div className="relative">
                        <Search className="absolute left-3 top-1/2 -translate-y-1/2 text-text-muted w-4 h-4" />
                        <input
                            type="text"
                            placeholder="Search Order #, Customer..."
                            value={searchQuery}
                            onChange={(e) => setSearchQuery(e.target.value)}
                            className="pl-9 pr-4 py-2 bg-bg-surface border border-border-subtle rounded-xl text-sm focus:outline-none focus:ring-2 focus:ring-brand-indigo/20 w-64 transition-all"
                        />
                    </div>
                    <button className="flex items-center gap-2 px-4 py-2 bg-bg-surface border border-border-subtle rounded-xl text-sm font-medium text-text-secondary hover:text-text-primary hover:border-border-highlight transition-all">
                        <Filter size={16} /> Filters
                    </button>
                </div>
            </div>

            {/* Content */}
            <motion.div
                initial={{ opacity: 0, y: 10 }}
                animate={{ opacity: 1, y: 0 }}
                className="bg-bg-surface border border-border-subtle rounded-[var(--radius-xl)] shadow-sm overflow-hidden"
            >
                {isLoading ? (
                    <div className="p-8 text-center text-text-muted">Loading orders...</div>
                ) : (
                    <DataTable columns={columns} data={orders} />
                )}
            </motion.div>
        </div>
    );
}
