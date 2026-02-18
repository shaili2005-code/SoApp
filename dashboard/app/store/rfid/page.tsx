'use client';

import React, { useState, useEffect, useCallback } from 'react';

import {
    Nfc,
    Search,
    Loader2,
    AlertTriangle,
    Plus,
    Trash2,
    RefreshCw,
    X,
} from 'lucide-react';
import api from '@/lib/axios';
import StatusBadge from '@/app/components/StatusBadge';

interface RfidTag {
    id: string;
    uid: string;
    product_id: string;
    product_name: string;
    sku: string;
    store_id: string;
    status: string;
    created_at: string | null;
}

const statusVariants: Record<string, string> = {
    active: 'active',
    sold: 'approved',
    damaged: 'rejected',
};

export default function RfidTagsPage() {
    const [tags, setTags] = useState<RfidTag[]>([]);
    const [total, setTotal] = useState(0);
    const [isLoading, setIsLoading] = useState(true);
    const [statusFilter, setStatusFilter] = useState<string>('');
    const [error, setError] = useState('');
    const [actionLoading, setActionLoading] = useState<string | null>(null);

    // Register form
    const [showRegister, setShowRegister] = useState(false);
    const [registerUid, setRegisterUid] = useState('');
    const [registerSku, setRegisterSku] = useState('');
    const [registerLoading, setRegisterLoading] = useState(false);
    const [registerError, setRegisterError] = useState('');
    const [registerSuccess, setRegisterSuccess] = useState('');

    const fetchTags = useCallback(async () => {
        setIsLoading(true);
        setError('');
        try {
            const params: Record<string, string | number> = { limit: 100 };
            if (statusFilter) params.status = statusFilter;
            const response = await api.get('/store/rfid/tags', { params });
            setTags(response.data.tags);
            setTotal(response.data.total);
        } catch (err: any) {
            setError(err?.response?.data?.detail || 'Failed to load RFID tags');
        } finally {
            setIsLoading(false);
        }
    }, [statusFilter]);

    useEffect(() => {
        fetchTags();
    }, [fetchTags]);

    const handleRegister = async (e: React.FormEvent) => {
        e.preventDefault();
        setRegisterLoading(true);
        setRegisterError('');
        setRegisterSuccess('');
        try {
            const response = await api.post('/store/rfid/register', { uid: registerUid, sku: registerSku });
            setRegisterSuccess(response.data.message || 'Tag registered successfully');
            setRegisterUid('');
            setRegisterSku('');
            fetchTags();
            setTimeout(() => { setShowRegister(false); setRegisterSuccess(''); }, 2000);
        } catch (err: any) {
            setRegisterError(err?.response?.data?.detail || 'Failed to register tag');
        } finally {
            setRegisterLoading(false);
        }
    };

    const handleDelete = async (tagId: string) => {
        setActionLoading(tagId);
        try {
            await api.delete(`/store/rfid/tags/${tagId}`);
            fetchTags();
        } catch (err: any) {
            setError(err?.response?.data?.detail || 'Failed to delete tag');
        } finally {
            setActionLoading(null);
        }
    };

    if (error && !tags.length) {
        return (
            <div className="flex items-center justify-center min-h-[50vh]">
                <div className="text-center p-8 bg-bg-surface border border-danger/20 rounded-2xl max-w-md">
                    <AlertTriangle className="w-12 h-12 text-danger mx-auto mb-4" />
                    <h3 className="text-lg font-bold text-text-primary mb-2">Failed to load RFID tags</h3>
                    <p className="text-text-secondary text-sm mb-6">{error}</p>
                    <button onClick={fetchTags} className="px-6 py-2.5 rounded-xl bg-brand-indigo text-white font-semibold hover:bg-brand-indigo-light transition-colors">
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
                    <h2 className="text-2xl font-bold text-text-primary tracking-tight">RFID Tags</h2>
                    <p className="text-text-muted text-sm mt-1">
                        {isLoading ? 'Loading…' : `${total} tag${total !== 1 ? 's' : ''} registered`}
                    </p>
                </div>
                <div className="flex gap-3">
                    <select
                        className="px-4 py-2.5 border border-border-subtle rounded-xl bg-bg-surface text-text-primary text-sm focus:outline-none focus:border-brand-cyan/50 focus:ring-2 focus:ring-brand-cyan/10 transition-all"
                        value={statusFilter}
                        onChange={(e) => setStatusFilter(e.target.value)}
                    >
                        <option value="">All Status</option>
                        <option value="active">Active</option>
                        <option value="sold">Sold</option>
                        <option value="damaged">Damaged</option>
                    </select>
                    <button
                        onClick={() => setShowRegister(!showRegister)}
                        className="flex items-center gap-2 px-5 py-2.5 bg-brand-indigo text-white rounded-xl hover:bg-brand-indigo-light text-sm font-semibold shadow-lg shadow-brand-indigo/20 transition-all"
                    >
                        <Plus className="w-4 h-4" /> Register Tag
                    </button>
                </div>
            </div>

            {/* Register Form Panel */}
            {showRegister && (
                <div className="bg-bg-surface rounded-[var(--radius-card)] border border-border-highlight p-6 shadow-lg relative">
                    <button onClick={() => { setShowRegister(false); setRegisterError(''); setRegisterSuccess(''); }} className="absolute top-4 right-4 text-text-muted hover:text-text-primary transition-colors">
                        <X className="w-5 h-5" />
                    </button>
                    <h3 className="text-lg font-bold text-text-primary mb-4">Register New RFID Tag</h3>
                    <form onSubmit={handleRegister} className="flex flex-col sm:flex-row gap-4 items-end">
                        <div className="flex-1 space-y-1.5 w-full">
                            <label className="text-xs font-semibold text-text-secondary uppercase tracking-wider ml-1">Tag UID</label>
                            <input
                                type="text"
                                required
                                value={registerUid}
                                onChange={(e) => setRegisterUid(e.target.value)}
                                placeholder="e.g. 04:A2:3B:7C:D1:EE"
                                className="w-full px-4 py-2.5 rounded-xl bg-bg-deep border border-border-subtle focus:border-brand-cyan/50 focus:ring-2 focus:ring-brand-cyan/10 outline-none text-text-primary text-sm placeholder:text-text-muted/50 transition-all font-mono"
                            />
                        </div>
                        <div className="flex-1 space-y-1.5 w-full">
                            <label className="text-xs font-semibold text-text-secondary uppercase tracking-wider ml-1">Product SKU</label>
                            <input
                                type="text"
                                required
                                value={registerSku}
                                onChange={(e) => setRegisterSku(e.target.value)}
                                placeholder="e.g. MILK-001"
                                className="w-full px-4 py-2.5 rounded-xl bg-bg-deep border border-border-subtle focus:border-brand-cyan/50 focus:ring-2 focus:ring-brand-cyan/10 outline-none text-text-primary text-sm placeholder:text-text-muted/50 transition-all font-mono"
                            />
                        </div>
                        <button
                            type="submit"
                            disabled={registerLoading}
                            className="px-6 py-2.5 bg-brand-cyan text-white rounded-xl font-semibold text-sm hover:bg-brand-cyan-light transition-colors disabled:opacity-50 flex items-center gap-2 whitespace-nowrap"
                        >
                            {registerLoading ? <Loader2 className="w-4 h-4 animate-spin" /> : <Nfc className="w-4 h-4" />}
                            Register
                        </button>
                    </form>
                    {registerError && <p className="text-danger text-sm mt-3 font-medium">{registerError}</p>}
                    {registerSuccess && <p className="text-success text-sm mt-3 font-medium">{registerSuccess}</p>}
                </div>
            )}

            {/* Tags Table */}
            <div className="bg-bg-surface rounded-[var(--radius-card)] border border-border-default overflow-hidden shadow-lg">
                <table className="w-full text-sm">
                    <thead>
                        <tr className="border-b border-border-default">
                            <th className="px-6 py-4 text-left text-xs font-semibold uppercase tracking-wider text-text-muted">Tag UID</th>
                            <th className="px-6 py-4 text-left text-xs font-semibold uppercase tracking-wider text-text-muted">Product</th>
                            <th className="px-6 py-4 text-left text-xs font-semibold uppercase tracking-wider text-text-muted">SKU</th>
                            <th className="px-6 py-4 text-left text-xs font-semibold uppercase tracking-wider text-text-muted">Status</th>
                            <th className="px-6 py-4 text-left text-xs font-semibold uppercase tracking-wider text-text-muted">Registered</th>
                            <th className="px-6 py-4 text-right text-xs font-semibold uppercase tracking-wider text-text-muted">Actions</th>
                        </tr>
                    </thead>
                    <tbody>
                        {isLoading ? (
                            <tr>
                                <td colSpan={6} className="px-6 py-16 text-center">
                                    <Loader2 className="w-6 h-6 animate-spin text-brand-cyan mx-auto mb-2" />
                                    <span className="text-text-muted text-sm">Loading RFID tags…</span>
                                </td>
                            </tr>
                        ) : tags.length === 0 ? (
                            <tr>
                                <td colSpan={6} className="px-6 py-16 text-center">
                                    <Nfc className="w-10 h-10 text-text-muted/30 mx-auto mb-3" />
                                    <p className="text-text-muted text-sm">
                                        {statusFilter ? 'No tags match this filter.' : 'No RFID tags registered yet. Register your first tag above.'}
                                    </p>
                                </td>
                            </tr>
                        ) : (
                            tags.map((tag) => (
                                <tr key={tag.id} className="border-b border-border-default/50 table-row-hover transition-colors">
                                    <td className="px-6 py-4">
                                        <div className="flex items-center gap-2">
                                            <Nfc className="w-4 h-4 text-brand-cyan shrink-0" />
                                            <span className="font-mono text-text-primary text-xs font-semibold">{tag.uid}</span>
                                        </div>
                                    </td>
                                    <td className="px-6 py-4 text-text-primary font-medium">{tag.product_name}</td>
                                    <td className="px-6 py-4 text-text-muted font-mono text-xs">{tag.sku}</td>
                                    <td className="px-6 py-4">
                                        <StatusBadge variant={(statusVariants[tag.status] || 'inactive') as any}>
                                            {tag.status.charAt(0).toUpperCase() + tag.status.slice(1)}
                                        </StatusBadge>
                                    </td>
                                    <td className="px-6 py-4 text-text-muted text-xs">
                                        {tag.created_at ? new Date(tag.created_at).toLocaleDateString('en-US', { month: 'short', day: 'numeric', year: 'numeric' }) : '—'}
                                    </td>
                                    <td className="px-6 py-4 text-right">
                                        <button
                                            onClick={() => handleDelete(tag.id)}
                                            disabled={actionLoading === tag.id || tag.status === 'sold'}
                                            className="p-2 rounded-lg text-text-muted hover:text-danger hover:bg-danger/10 transition-colors disabled:opacity-30 disabled:cursor-not-allowed"
                                            title={tag.status === 'sold' ? 'Cannot delete sold tag' : 'Delete tag'}
                                        >
                                            {actionLoading === tag.id ? <Loader2 className="w-4 h-4 animate-spin" /> : <Trash2 className="w-4 h-4" />}
                                        </button>
                                    </td>
                                </tr>
                            ))
                        )}
                    </tbody>
                </table>

                {/* Footer */}
                {!isLoading && tags.length > 0 && (
                    <div className="px-6 py-4 border-t border-border-default flex items-center justify-between text-sm text-text-muted">
                        <span>Showing {tags.length} of {total} tags</span>
                        <button
                            onClick={fetchTags}
                            className="flex items-center gap-2 text-brand-cyan hover:text-brand-cyan-light text-xs font-semibold transition-colors"
                        >
                            <RefreshCw className="w-3.5 h-3.5" /> Refresh
                        </button>
                    </div>
                )}
            </div>
        </div>
    );
}
