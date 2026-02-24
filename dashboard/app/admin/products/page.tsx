'use client';

import { useState, useEffect, useCallback } from 'react';
import { Search, Filter, Ban, Package, Loader2, AlertTriangle } from 'lucide-react';
import DataTable from '@/app/components/DataTable';
import StatusBadge from '@/app/components/StatusBadge';
import { motion } from 'framer-motion';
import api from '@/lib/axios';

export default function AdminProductsPage() {
    const [products, setProducts] = useState<any[]>([]);
    const [isLoading, setIsLoading] = useState(true);
    const [searchQuery, setSearchQuery] = useState('');
    const [error, setError] = useState('');

    const fetchProducts = useCallback(async () => {
        setIsLoading(true);
        setError('');
        try {
            const params: Record<string, string> = {};
            if (searchQuery) params.search = searchQuery;
            const res = await api.get('/admin/products/', { params });
            setProducts(res.data || []);
        } catch (err: any) {
            setError(err?.response?.data?.detail || 'Failed to load products');
        } finally {
            setIsLoading(false);
        }
    }, [searchQuery]);

    useEffect(() => {
        const timer = setTimeout(fetchProducts, 300);
        return () => clearTimeout(timer);
    }, [fetchProducts]);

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
                <span className={`text-sm font-medium ${item.stock === 0 ? 'text-danger' : item.stock < 10 ? 'text-warning' : 'text-text-secondary'}`}>
                    {item.stock ?? item.stock_quantity ?? 0}
                </span>
            )
        },
        {
            key: 'status',
            header: 'Status',
            render: (item: any) => {
                const stock = item.stock ?? item.stock_quantity ?? 0;
                const variant = stock === 0 ? 'inactive' : item.is_active ? 'active' : 'warning';
                const statusLabel = stock === 0 ? 'Out of Stock' : item.is_active ? 'Active' : 'Inactive';
                return <StatusBadge variant={variant}>{statusLabel}</StatusBadge>;
            }
        },
        {
            key: 'actions',
            header: 'Actions',
            render: (item: any) => (
                <button className="p-1.5 hover:bg-bg-surface-hover rounded-md text-text-muted hover:text-danger transition-colors" title="Suspend Product">
                    <Ban size={16} />
                </button>
            )
        }
    ];

    if (error && !products.length) {
        return (
            <div className="flex items-center justify-center min-h-[50vh]">
                <div className="text-center p-8 bg-bg-surface border border-danger/20 rounded-2xl max-w-md">
                    <AlertTriangle className="w-12 h-12 text-danger mx-auto mb-4" />
                    <h3 className="text-lg font-bold text-text-primary mb-2">Failed to load products</h3>
                    <p className="text-text-secondary text-sm mb-6">{error}</p>
                    <button onClick={fetchProducts} className="px-6 py-2.5 rounded-xl bg-brand-indigo text-white font-semibold">Retry</button>
                </div>
            </div>
        );
    }

    return (
        <div className="space-y-6 max-w-7xl mx-auto">
            <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4">
                <div>
                    <h2 className="text-2xl font-bold text-text-primary tracking-tight">Global Products</h2>
                    <p className="text-text-secondary text-sm">Monitor inventory across all stores.</p>
                </div>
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

            <motion.div
                initial={{ opacity: 0, y: 10 }}
                animate={{ opacity: 1, y: 0 }}
                className="bg-bg-surface border border-border-subtle rounded-[var(--radius-xl)] shadow-sm overflow-hidden"
            >
                {isLoading ? (
                    <div className="p-16 flex flex-col items-center justify-center">
                        <Loader2 className="w-8 h-8 animate-spin text-brand-indigo mb-3" />
                        <span className="text-text-muted text-sm">Loading products...</span>
                    </div>
                ) : products.length === 0 ? (
                    <div className="p-16 flex flex-col items-center justify-center">
                        <Package className="w-12 h-12 text-text-muted/30 mb-3" />
                        <p className="text-text-muted">No products found.</p>
                    </div>
                ) : (
                    <DataTable columns={columns} data={products} />
                )}
            </motion.div>
        </div>
    );
}
