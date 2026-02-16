'use client';

import { useState, useEffect } from 'react';
import { Search, Filter, Ban, CheckCircle, Package } from 'lucide-react';
import DataTable from '@/app/components/DataTable';
import StatusBadge from '@/app/components/StatusBadge';
import { motion } from 'framer-motion';

export default function AdminProductsPage() {
    const [products, setProducts] = useState<any[]>([]);
    const [isLoading, setIsLoading] = useState(true);
    const [searchQuery, setSearchQuery] = useState('');

    useEffect(() => {
        const fetchProducts = async () => {
            setIsLoading(true);
            try {
                const res = await fetch(`http://127.0.0.1:8000/api/v1/admin/products/?search=${searchQuery}`, {
                    headers: { 'Authorization': `Bearer ${localStorage.getItem('token')}` }
                });
                if (res.ok) {
                    const data = await res.json();
                    setProducts(data);
                }
            } catch (e) {
                console.error(e);
            } finally {
                setIsLoading(false);
            }
        };

        const timer = setTimeout(fetchProducts, 300); // Debounce
        return () => clearTimeout(timer);
    }, [searchQuery]);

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
                <span className="text-sm text-text-secondary">{item.store?.name || '—'}</span>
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
                const variant = item.status === 'active' ? 'active' : (!item.is_active || item.stock === 0) ? 'inactive' : 'warning';
                // Backend returns is_active bool, checking stock for status derivation or just use is_active
                const statusLabel = item.stock === 0 ? 'Out of Stock' : item.is_active ? 'Active' : 'Inactive';
                return <StatusBadge variant={variant}>{statusLabel}</StatusBadge>;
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
                {isLoading ? (
                    <div className="p-8 text-center text-text-muted">Loading products...</div>
                ) : (
                    <DataTable columns={columns} data={products} />
                )}
            </motion.div>
        </div>
    );
}
