'use client';

import { useState, useEffect, useCallback } from 'react';
import { Search, MoreHorizontal, Store as StoreIcon, Check, X, Loader2, AlertTriangle } from 'lucide-react';
import api from '@/lib/axios';
import StatusBadge from '@/app/components/StatusBadge';

interface StoreData {
    id: string;
    name: string;
    address: string;
    city: string;
    status: 'pending' | 'approved' | 'rejected' | 'blocked';
    product_count: number;
    owner_email: string;
    created_at: string;
}

export default function StoresList() {
    const [stores, setStores] = useState<StoreData[]>([]);
    const [isLoading, setIsLoading] = useState(true);
    const [statusFilter, setStatusFilter] = useState<string>('all');
    const [searchQuery, setSearchQuery] = useState('');
    const [actionLoading, setActionLoading] = useState<string | null>(null);
    const [error, setError] = useState('');

    const fetchStores = useCallback(async () => {
        setIsLoading(true);
        setError('');
        try {
            const params: Record<string, string> = {};
            if (statusFilter !== 'all') params.status_filter = statusFilter;
            const response = await api.get('/admin/stores', { params });
            if (response.data?.success && Array.isArray(response.data.stores)) {
                setStores(response.data.stores);
            } else if (Array.isArray(response.data)) {
                setStores(response.data);
            } else {
                setStores([]);
            }
        } catch (err: unknown) {
            const msg = err instanceof Error ? err.message : 'Failed to load stores';
            setError(msg);
        } finally {
            setIsLoading(false);
        }
    }, [statusFilter]);

    useEffect(() => {
        fetchStores();
    }, [fetchStores]);

    const handleAction = async (storeId: string, action: 'approve' | 'reject') => {
        setActionLoading(storeId);
        setError('');
        try {
            await api.patch(`/admin/stores/${storeId}/${action}`);
            // Optimistic update
            setStores(prev => prev.map(s =>
                s.id === storeId ? { ...s, status: action === 'approve' ? 'approved' : 'rejected' } as StoreData : s
            ));
        } catch (err: unknown) {
            const msg = err instanceof Error ? err.message : `Failed to ${action} store`;
            setError(msg);
            // Revert on failure
            fetchStores();
        } finally {
            setActionLoading(null);
        }
    };

    // Client-side search filter
    const filteredStores = stores.filter(store => {
        if (!searchQuery) return true;
        const q = searchQuery.toLowerCase();
        return store.name.toLowerCase().includes(q) ||
            (store.owner_email && store.owner_email.toLowerCase().includes(q)) ||
            (store.city && store.city.toLowerCase().includes(q));
    });

    if (error && !stores.length) {
        return (
            <div className="flex items-center justify-center min-h-[50vh]">
                <div className="text-center p-8 bg-bg-surface border border-danger/20 rounded-2xl max-w-md">
                    <AlertTriangle className="w-12 h-12 text-danger mx-auto mb-4" />
                    <h3 className="text-lg font-bold text-text-primary mb-2">Failed to load stores</h3>
                    <p className="text-text-secondary text-sm mb-6">{error}</p>
                    <button
                        onClick={fetchStores}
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
            <div className="flex justify-between items-center">
                <h2 className="text-2xl font-bold text-text-primary tracking-tight">Store Management</h2>
                <div className="flex gap-3">
                    <div className="relative">
                        <Search className="absolute left-3 top-1/2 -translate-y-1/2 text-text-muted w-4 h-4" />
                        <input
                            type="text"
                            placeholder="Search stores..."
                            className="pl-10 pr-4 py-2.5 border border-border-subtle rounded-xl text-sm bg-bg-surface text-text-primary w-64 focus:outline-none focus:border-brand-cyan/50 focus:ring-2 focus:ring-brand-cyan/10 placeholder:text-text-muted/50 transition-all"
                            value={searchQuery}
                            onChange={(e) => setSearchQuery(e.target.value)}
                        />
                    </div>
                    <select
                        className="px-4 py-2.5 border border-border-subtle rounded-xl bg-bg-surface text-text-primary text-sm focus:outline-none focus:border-brand-cyan/50 focus:ring-2 focus:ring-brand-cyan/10 transition-all"
                        value={statusFilter}
                        onChange={(e) => setStatusFilter(e.target.value)}
                    >
                        <option value="all">All Status</option>
                        <option value="pending">Pending</option>
                        <option value="approved">Approved</option>
                        <option value="rejected">Rejected</option>
                    </select>
                </div>
            </div>

            <div className="bg-bg-surface rounded-[var(--radius-card)] border border-border-default overflow-hidden shadow-lg">
                <table className="w-full text-sm">
                    <thead>
                        <tr className="border-b border-border-default">
                            <th className="px-6 py-4 text-left text-xs font-semibold uppercase tracking-wider text-text-muted">Store</th>
                            <th className="px-6 py-4 text-left text-xs font-semibold uppercase tracking-wider text-text-muted">Location</th>
                            <th className="px-6 py-4 text-left text-xs font-semibold uppercase tracking-wider text-text-muted">Owner</th>
                            <th className="px-6 py-4 text-left text-xs font-semibold uppercase tracking-wider text-text-muted">Status</th>
                            <th className="px-6 py-4 text-right text-xs font-semibold uppercase tracking-wider text-text-muted">Actions</th>
                        </tr>
                    </thead>
                    <tbody>
                        {isLoading ? (
                            <tr>
                                <td colSpan={5} className="px-6 py-16 text-center">
                                    <Loader2 className="w-6 h-6 animate-spin text-brand-cyan mx-auto mb-2" />
                                    <span className="text-text-muted text-sm">Loading stores…</span>
                                </td>
                            </tr>
                        ) : filteredStores.length === 0 ? (
                            <tr>
                                <td colSpan={5} className="px-6 py-16 text-center text-text-muted text-sm">
                                    {searchQuery || statusFilter !== 'all' ? 'No stores match your filters.' : 'No stores found.'}
                                </td>
                            </tr>
                        ) : (
                            filteredStores.map((store) => (
                                <tr key={store.id} className="border-b border-border-default/50 table-row-hover transition-colors">
                                    <td className="px-6 py-4">
                                        <div className="flex items-center gap-3">
                                            <div className="w-9 h-9 rounded-xl bg-brand-indigo/15 border border-brand-indigo/20 flex items-center justify-center text-brand-indigo shrink-0">
                                                <StoreIcon className="w-4 h-4" />
                                            </div>
                                            <div>
                                                <div className="font-semibold text-text-primary">{store.name}</div>
                                                <div className="text-xs text-text-muted">
                                                    {store.created_at ? new Date(store.created_at).toLocaleDateString('en-US', { month: 'short', day: 'numeric', year: 'numeric' }) : '—'}
                                                </div>
                                            </div>
                                        </div>
                                    </td>
                                    <td className="px-6 py-4 text-text-secondary text-sm">
                                        {[store.city, store.address].filter(Boolean).join(', ') || '—'}
                                    </td>
                                    <td className="px-6 py-4 text-text-muted text-sm">{store.owner_email || '—'}</td>
                                    <td className="px-6 py-4">
                                        <StatusBadge variant={store.status as any}>
                                            {store.status.charAt(0).toUpperCase() + store.status.slice(1)}
                                        </StatusBadge>
                                    </td>
                                    <td className="px-6 py-4 text-right">
                                        <div className="flex justify-end gap-2">
                                            {store.status === 'pending' && (
                                                <>
                                                    <button
                                                        onClick={() => handleAction(store.id, 'approve')}
                                                        disabled={actionLoading === store.id}
                                                        className="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-lg bg-success/15 text-success text-xs font-semibold hover:bg-success/25 transition-colors border border-success/20 disabled:opacity-50"
                                                        title="Approve"
                                                    >
                                                        {actionLoading === store.id ? <Loader2 className="w-3 h-3 animate-spin" /> : <Check className="w-3.5 h-3.5" />}
                                                        Approve
                                                    </button>
                                                    <button
                                                        onClick={() => handleAction(store.id, 'reject')}
                                                        disabled={actionLoading === store.id}
                                                        className="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-lg bg-danger/15 text-danger text-xs font-semibold hover:bg-danger/25 transition-colors border border-danger/20 disabled:opacity-50"
                                                        title="Reject"
                                                    >
                                                        <X className="w-3.5 h-3.5" /> Reject
                                                    </button>
                                                </>
                                            )}
                                            <button className="p-2 rounded-lg text-text-muted hover:text-text-primary hover:bg-white/5 transition-colors">
                                                <MoreHorizontal className="w-4 h-4" />
                                            </button>
                                        </div>
                                    </td>
                                </tr>
                            ))
                        )}
                    </tbody>
                </table>
            </div>
        </div>
    );
}
