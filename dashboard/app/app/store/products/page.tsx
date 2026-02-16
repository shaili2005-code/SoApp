'use client';

import { useState, useEffect, useCallback } from 'react';
import {
    Plus,
    Search,
    Tag,
    Edit,
    Trash2,
    Loader2,
    Package,
    AlertTriangle,
} from 'lucide-react';
import api from '@/lib/axios';
import StatusBadge from '@/app/components/StatusBadge';

interface ProductData {
    id: string;
    name: string;
    category: string;
    price: number;
    stock_quantity: number;
    sku: string;
    is_active: boolean;
    nfc_tag_id: string | null;
    created_at: string;
}

export default function ProductsPage() {
    const [products, setProducts] = useState<ProductData[]>([]);
    const [total, setTotal] = useState(0);
    const [isLoading, setIsLoading] = useState(true);
    const [searchTerm, setSearchTerm] = useState('');
    const [error, setError] = useState('');

    const fetchProducts = useCallback(async () => {
        setIsLoading(true);
        setError('');
        try {
            const params: Record<string, string | number> = { limit: 50 };
            if (searchTerm) params.search = searchTerm;
            const response = await api.get('/store/products/', { params });
            if (response.data.success) {
                setProducts(response.data.products);
                setTotal(response.data.total);
            }
        } catch (err: any) {
            setError(err?.response?.data?.detail || 'Failed to load products');
        } finally {
            setIsLoading(false);
        }
    }, [searchTerm]);

    useEffect(() => {
        const debounce = setTimeout(fetchProducts, searchTerm ? 300 : 0);
        return () => clearTimeout(debounce);
    }, [fetchProducts]);

    if (error && !products.length) {
        return (
            <div className="flex items-center justify-center min-h-[50vh]">
                <div className="text-center p-8 bg-bg-surface border border-danger/20 rounded-2xl max-w-md">
                    <AlertTriangle className="w-12 h-12 text-danger mx-auto mb-4" />
                    <h3 className="text-lg font-bold text-text-primary mb-2">Failed to load products</h3>
                    <p className="text-text-secondary text-sm mb-6">{error}</p>
                    <button
                        onClick={fetchProducts}
                        className="px-6 py-2.5 rounded-xl bg-brand-indigo text-white font-semibold hover:bg-brand-indigo-light transition-colors"
                    >
                        Retry
                    </button>
                </div>
            </div>
        );
    }

    return (
        <div className="space-y-6">
            {/* Header Actions */}
            <div className="flex flex-col sm:flex-row gap-4 justify-between items-start sm:items-center">
                <div>
                    <h2 className="text-2xl font-bold text-text-primary tracking-tight">Products</h2>
                    <p className="text-text-muted text-sm mt-1">
                        {isLoading ? 'Loading…' : `${total} product${total !== 1 ? 's' : ''} in your inventory`}
                    </p>
                </div>
                <div className="flex gap-3 w-full sm:w-auto">
                    <div className="relative flex-1 sm:w-64 sm:flex-initial">
                        <Search className="absolute left-3 top-1/2 -translate-y-1/2 text-text-muted w-4 h-4" />
                        <input
                            type="text"
                            placeholder="Search by name or SKU…"
                            className="w-full pl-10 pr-4 py-2.5 rounded-xl border border-border-subtle bg-bg-surface text-text-primary text-sm focus:outline-none focus:border-brand-cyan/50 focus:ring-2 focus:ring-brand-cyan/10 placeholder:text-text-muted/50 transition-all"
                            value={searchTerm}
                            onChange={(e) => setSearchTerm(e.target.value)}
                        />
                    </div>
                    <button className="flex items-center gap-2 px-5 py-2.5 bg-brand-indigo text-white rounded-xl hover:bg-brand-indigo-light text-sm font-semibold shadow-lg shadow-brand-indigo/20 transition-all">
                        <Plus className="w-4 h-4" /> Add Product
                    </button>
                </div>
            </div>

            {/* Product Table */}
            <div className="bg-bg-surface rounded-[var(--radius-card)] border border-border-default overflow-hidden shadow-lg">
                <div className="overflow-x-auto">
                    <table className="w-full text-sm">
                        <thead>
                            <tr className="border-b border-border-default">
                                <th className="px-6 py-4 text-left text-xs font-semibold uppercase tracking-wider text-text-muted">Product</th>
                                <th className="px-6 py-4 text-left text-xs font-semibold uppercase tracking-wider text-text-muted">Category</th>
                                <th className="px-6 py-4 text-left text-xs font-semibold uppercase tracking-wider text-text-muted">Price</th>
                                <th className="px-6 py-4 text-left text-xs font-semibold uppercase tracking-wider text-text-muted">Stock</th>
                                <th className="px-6 py-4 text-left text-xs font-semibold uppercase tracking-wider text-text-muted">RFID</th>
                                <th className="px-6 py-4 text-right text-xs font-semibold uppercase tracking-wider text-text-muted">Actions</th>
                            </tr>
                        </thead>
                        <tbody>
                            {isLoading ? (
                                <tr>
                                    <td colSpan={6} className="px-6 py-16 text-center">
                                        <Loader2 className="w-6 h-6 animate-spin text-brand-cyan mx-auto mb-2" />
                                        <span className="text-text-muted text-sm">Loading products…</span>
                                    </td>
                                </tr>
                            ) : products.length === 0 ? (
                                <tr>
                                    <td colSpan={6} className="px-6 py-16 text-center">
                                        <Package className="w-10 h-10 text-text-muted/30 mx-auto mb-3" />
                                        <p className="text-text-muted text-sm">
                                            {searchTerm ? 'No products match your search.' : 'No products yet. Add your first product to get started.'}
                                        </p>
                                    </td>
                                </tr>
                            ) : (
                                products.map((product) => (
                                    <tr key={product.id} className="border-b border-border-default/50 table-row-hover transition-colors">
                                        <td className="px-6 py-4">
                                            <div>
                                                <div className="font-semibold text-text-primary">{product.name}</div>
                                                <div className="text-xs text-text-muted font-mono">{product.sku}</div>
                                            </div>
                                        </td>
                                        <td className="px-6 py-4">
                                            <span className="inline-flex items-center px-2.5 py-1 rounded-full text-xs font-medium bg-brand-cyan/10 text-brand-cyan border border-brand-cyan/20">
                                                {product.category}
                                            </span>
                                        </td>
                                        <td className="px-6 py-4 text-text-primary font-semibold">₹{product.price.toFixed(2)}</td>
                                        <td className="px-6 py-4">
                                            <span className={`font-semibold ${product.stock_quantity < 10 ? 'text-danger' : product.stock_quantity < 25 ? 'text-warning' : 'text-text-primary'}`}>
                                                {product.stock_quantity}
                                            </span>
                                            {product.stock_quantity < 10 && (
                                                <span className="ml-2 text-xs text-danger font-medium">Low</span>
                                            )}
                                        </td>
                                        <td className="px-6 py-4">
                                            <div className="flex items-center gap-2">
                                                <Tag className="w-3.5 h-3.5 text-text-muted" />
                                                <StatusBadge variant={product.nfc_tag_id ? 'active' : 'inactive'}>
                                                    {product.nfc_tag_id ? 'Tagged' : 'Untagged'}
                                                </StatusBadge>
                                            </div>
                                        </td>
                                        <td className="px-6 py-4 text-right">
                                            <div className="flex items-center justify-end gap-1">
                                                <button className="p-2 rounded-lg text-brand-cyan hover:bg-brand-cyan/10 transition-colors" title="Map RFID">
                                                    <Tag className="w-4 h-4" />
                                                </button>
                                                <button className="p-2 rounded-lg text-text-muted hover:text-text-primary hover:bg-white/5 transition-colors" title="Edit">
                                                    <Edit className="w-4 h-4" />
                                                </button>
                                                <button className="p-2 rounded-lg text-text-muted hover:text-danger hover:bg-danger/10 transition-colors" title="Delete">
                                                    <Trash2 className="w-4 h-4" />
                                                </button>
                                            </div>
                                        </td>
                                    </tr>
                                ))
                            )}
                        </tbody>
                    </table>
                </div>

                {/* Footer with count */}
                {!isLoading && products.length > 0 && (
                    <div className="px-6 py-4 border-t border-border-default flex items-center justify-between text-sm text-text-muted">
                        <span>Showing {products.length} of {total} products</span>
                    </div>
                )}
            </div>
        </div>
    );
}
