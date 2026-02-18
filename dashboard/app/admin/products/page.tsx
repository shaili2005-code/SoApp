'use client';

import { useState } from 'react';
import { Search, Filter, Ban, CheckCircle, Package } from 'lucide-react';
import DataTable from '@/app/components/DataTable';
import StatusBadge from '@/app/components/StatusBadge';
import { motion } from 'framer-motion';

// Mock data for initial UI dev - replace with API call later
const mockProducts = [
    { id: '1', name: 'Premium Wireless Headphones', store: 'Tech Haven', price: 2499, stock: 45, status: 'active', sku: 'TH-WH-001' },
    { id: '2', name: 'Organic Green Tea', store: 'Nature Basket', price: 450, stock: 120, status: 'active', sku: 'NB-GT-055' },
    { id: '3', name: 'Leather Wallet', store: 'Urban Style', price: 1200, stock: 8, status: 'low_stock', sku: 'US-LW-889' },
    { id: '4', name: 'Gaming Mouse', store: 'Tech Haven', price: 1800, stock: 0, status: 'out_of_stock', sku: 'TH-GM-002' },
    { id: '5', name: 'Yoga Mat', store: 'FitLife', price: 800, stock: 25, status: 'active', sku: 'FL-YM-101' },
];

export default function AdminProductsPage() {
    const [searchQuery, setSearchQuery] = useState('');
    // const { data: products, isLoading } = useAdminProducts(); // To be implemented

    const columns = [
        {
            key: 'name',
            header: 'Product',
            render: (item: any) => (
                <div className="flex items-center gap-3">
                    <div className="w-10 h-10 rounded-lg bg-bg-surface-hover border border-border-subtle flex items-center justify-center shrink-0">
                        <Package size={18} className="text-text-muted" />
                    </div>
                    <div>
                        <span className="text-sm font-medium text-text-primary block">{item.name}</span>
                        <span className="text-xs text-text-muted">{item.sku}</span>
                    </div>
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
            key: 'price',
            header: 'Price',
            render: (item: any) => (
                <span className="text-sm font-medium text-text-primary">₹{item.price}</span>
            )
        },
        {
            key: 'stock',
            header: 'Stock',
            render: (item: any) => (
                <div className="flex items-center gap-2">
                    <span className={`text-sm font-medium ${item.stock === 0 ? 'text-danger' : item.stock < 10 ? 'text-warning' : 'text-text-secondary'}`}>
                        {item.stock}
                    </span>
                </div>
            )
        },
        {
            key: 'status',
            header: 'Status',
            render: (item: any) => {
                const variant = item.status === 'active' ? 'active' : item.status === 'out_of_stock' ? 'inactive' : 'warning';
                return <StatusBadge variant={variant}>{item.status.replace('_', ' ')}</StatusBadge>;
            }
        },
        {
            key: 'actions',
            header: 'Actions',
            render: (item: any) => (
                <div className="flex gap-2">
                    <button className="p-1.5 hover:bg-bg-surface-hover rounded-md text-text-muted hover:text-danger transition-colors" title="Suspend Product">
                        <Ban size={16} />
                    </button>
                </div>
            )
        }
    ];

    return (
        <div className="space-y-6 max-w-7xl mx-auto">
            {/* Header */}
            <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4">
                <div>
                    <h2 className="text-2xl font-bold text-text-primary tracking-tight">Global Products</h2>
                    <p className="text-text-secondary text-sm">Monitor inventory across all stores.</p>
                </div>
                {/* Search & Filter */}
                <div className="flex items-center gap-3">
                    <div className="relative">
                        <Search className="absolute left-3 top-1/2 -translate-y-1/2 text-text-muted w-4 h-4" />
                        <input
                            type="text"
                            placeholder="Search products, SKU..."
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
                <DataTable columns={columns} data={mockProducts} />
                {/* Empty State / Pagination would go here */}
            </motion.div>
        </div>
    );
}
