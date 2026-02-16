'use client';

import { useState } from 'react';
import { Search, Filter, Eye, ShoppingBag } from 'lucide-react';
import DataTable from '@/app/components/DataTable';
import StatusBadge from '@/app/components/StatusBadge';
import { motion } from 'framer-motion';

// Mock data
const mockOrders = [
    { id: 'ORD-7782-XJ', customer: 'Rahul Sharma', store: 'Tech Haven', total: 5400, status: 'completed', date: '2023-10-25' },
    { id: 'ORD-9921-MC', customer: 'Priya Singh', store: 'Nature Basket', total: 850, status: 'pending', date: '2023-10-25' },
    { id: 'ORD-3321-KL', customer: 'Amit Verma', store: 'Urban Style', total: 3200, status: 'processing', date: '2023-10-24' },
    { id: 'ORD-1102-PP', customer: 'Sneha Gupta', store: 'Tech Haven', total: 12500, status: 'cancelled', date: '2023-10-24' },
    { id: 'ORD-5541-QA', customer: 'Vikram Malhotra', store: 'FitLife', total: 1500, status: 'completed', date: '2023-10-23' },
];

export default function AdminOrdersPage() {
    const [searchQuery, setSearchQuery] = useState('');

    const columns = [
        {
            key: 'id',
            header: 'Order ID',
            render: (item: any) => (
                <span className="font-mono text-xs text-text-primary font-medium">{item.id}</span>
            )
        },
        {
            key: 'customer',
            header: 'Customer',
            render: (item: any) => (
                <div className="flex items-center gap-2">
                    <div className="w-6 h-6 rounded-full bg-gradient-to-br from-brand-indigo to-brand-cyan flex items-center justify-center text-[10px] text-white font-bold">
                        {item.customer.charAt(0)}
                    </div>
                    <span className="text-sm text-text-primary">{item.customer}</span>
                </div>
            )
        },
        {
            key: 'store',
            header: 'Store',
            render: (item: any) => (
                <span className="text-sm text-text-secondary">{item.store}</span>
            )
        },
        {
            key: 'total',
            header: 'Total',
            render: (item: any) => (
                <span className="text-sm font-bold text-text-primary">₹{item.total.toLocaleString()}</span>
            )
        },
        {
            key: 'date',
            header: 'Date',
            render: (item: any) => (
                <span className="text-xs text-text-muted">{item.date}</span>
            )
        },
        {
            key: 'status',
            header: 'Status',
            render: (item: any) => {
                let variant: 'active' | 'inactive' | 'warning' | 'info' | 'approved' | 'rejected' | 'pending' = 'info';
                if (item.status === 'completed') variant = 'active'; // or 'approved'/success-like
                else if (item.status === 'cancelled') variant = 'inactive'; // or 'rejected'
                else if (item.status === 'pending') variant = 'warning';
                else if (item.status === 'processing') variant = 'info';

                return <StatusBadge variant={variant}>{item.status}</StatusBadge>;
            }
        },
        {
            key: 'actions',
            header: 'View',
            render: (item: any) => (
                <button className="p-1.5 hover:bg-bg-surface-hover rounded-md text-text-muted hover:text-brand-cyan transition-colors">
                    <Eye size={16} />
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
                            placeholder="Search Order ID, Customer..."
                            value={searchQuery}
                            onChange={(e) => setSearchQuery(e.target.value)}
                            className="pl-9 pr-4 py-2 bg-bg-surface border border-border-subtle rounded-xl text-sm focus:outline-none focus:ring-2 focus:ring-brand-indigo/20 w-64 transition-all"
                        />
                    </div>
                </div>
            </div>

            {/* Content */}
            <motion.div
                initial={{ opacity: 0, y: 10 }}
                animate={{ opacity: 1, y: 0 }}
                className="bg-bg-surface border border-border-subtle rounded-[var(--radius-xl)] shadow-sm overflow-hidden"
            >
                <DataTable columns={columns} data={mockOrders} />
            </motion.div>
        </div>
    );
}
