'use client';

import React, { useState, useEffect, useCallback } from 'react';
import { Search, Nfc, RefreshCw, Trash2, Loader2, AlertTriangle } from 'lucide-react';
import DataTable from '@/app/components/DataTable';
import StatusBadge from '@/app/components/StatusBadge';
import { motion, AnimatePresence } from 'framer-motion';
import api from '@/lib/axios';
import { toast } from 'react-hot-toast';

interface RfidTag {
    id: string;
    db_id: string;
    type: string;
    linkedTo: string;
    sku: string;
    store_name: string;
    status: string;
    lastScanned: string | null;
    created_at: string | null;
}

export default function AdminRFIDPage() {
    const [tags, setTags] = useState<RfidTag[]>([]);
    const [isLoading, setIsLoading] = useState(true);
    const [searchQuery, setSearchQuery] = useState('');
    const [statusFilter, setStatusFilter] = useState<string>('');
    const [total, setTotal] = useState(0);
    const [error, setError] = useState('');
    const [deleteConfirm, setDeleteConfirm] = useState<RfidTag | null>(null);
    const [isDeleting, setIsDeleting] = useState(false);

    const fetchTags = useCallback(async () => {
        setIsLoading(true);
        setError('');
        try {
            const params: Record<string, string | number> = { limit: 50 };
            if (searchQuery) params.search = searchQuery;
            if (statusFilter) params.status = statusFilter;

            const res = await api.get('/admin/rfid/tags', { params });
            if (res.data) {
                setTags(res.data.tags ?? []);
                setTotal(res.data.total ?? 0);
            }
        } catch (err: unknown) {
            const msg = err instanceof Error ? err.message : 'Failed to load RFID tags';
            setError(msg);
            toast.error('Failed to load RFID tags');
        } finally {
            setIsLoading(false);
        }
    }, [searchQuery, statusFilter]);

    useEffect(() => {
        const timer = setTimeout(fetchTags, 500);
        return () => clearTimeout(timer);
    }, [fetchTags]);

    const handleDelete = async () => {
        if (!deleteConfirm) return;
        setIsDeleting(true);
        try {
            await api.delete(`/admin/rfid/tags/${deleteConfirm.db_id}`);
            toast.success('Tag deleted successfully');
            setDeleteConfirm(null);
            fetchTags();
        } catch (err: unknown) {
            const msg = err instanceof Error ? err.message : 'Failed to delete tag';
            toast.error(msg);
        } finally {
            setIsDeleting(false);
        }
    };

    const columns = [
        {
            key: 'id',
            header: 'Tag UID',
            render: (item: RfidTag) => (
                <div className="flex items-center gap-2">
                    <div className="w-8 h-8 rounded-lg bg-bg-surface-hover/50 flex items-center justify-center shrink-0 border border-border-subtle">
                        <Nfc size={14} className="text-brand-indigo" />
                    </div>
                    <div className="flex flex-col">
                        <span className="font-mono text-xs text-text-primary font-medium">{item.id}</span>
                        <span className="text-[10px] text-text-muted">SKU: {item.sku || '—'}</span>
                    </div>
                </div>
            )
        },
        {
            key: 'linkedTo',
            header: 'Product / Entity',
            render: (item: RfidTag) => (
                <div className="flex flex-col">
                    <span className="text-sm text-text-primary font-medium truncate max-w-[180px]">{item.linkedTo || '—'}</span>
                    <span className="text-xs text-text-muted">{item.store_name || '—'}</span>
                </div>
            )
        },
        {
            key: 'status',
            header: 'Status',
            render: (item: RfidTag) => {
                const variant = item.status === 'active' ? 'active' :
                    item.status === 'sold' ? 'info' :
                    item.status === 'damaged' ? 'rejected' : 'inactive';
                return <StatusBadge variant={variant}>{item.status || 'unknown'}</StatusBadge>;
            }
        },
        {
            key: 'lastScanned',
            header: 'Registered',
            render: (item: RfidTag) => (
                <span className="text-xs text-text-muted">
                    {item.created_at ? new Date(item.created_at).toLocaleDateString() : '—'}
                </span>
            )
        },
        {
            key: 'actions',
            header: 'Actions',
            render: (item: RfidTag) => (
                <button
                    onClick={() => setDeleteConfirm(item)}
                    className="p-1.5 hover:bg-danger/10 rounded-md text-text-muted hover:text-danger transition-colors"
                    title="Delete Tag"
                >
                    <Trash2 size={14} />
                </button>
            )
        }
    ];

    if (error && !tags.length) {
        return (
            <div className="flex items-center justify-center min-h-[50vh]">
                <div className="text-center p-8 bg-bg-surface border border-danger/20 rounded-2xl max-w-md">
                    <AlertTriangle className="w-12 h-12 text-danger mx-auto mb-4" />
                    <h3 className="text-lg font-bold text-text-primary mb-2">Failed to load RFID tags</h3>
                    <p className="text-text-secondary text-sm mb-6">{error}</p>
                    <button onClick={fetchTags} className="px-6 py-2.5 rounded-xl bg-brand-indigo text-white font-semibold">Retry</button>
                </div>
            </div>
        );
    }

    return (
        <div className="space-y-6 max-w-7xl mx-auto">
            {/* Header */}
            <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4">
                <div>
                    <h2 className="text-2xl font-bold text-text-primary tracking-tight">RFID Management</h2>
                    <p className="text-text-secondary text-sm">Monitor all registered tags across stores.</p>
                </div>
                <div className="text-xs text-text-muted bg-bg-surface px-3 py-1 rounded-full border border-border-subtle">
                    Total Tags: <span className="text-text-primary font-bold">{total}</span>
                </div>
            </div>

            {/* Search & Filters */}
            <div className="flex flex-col sm:flex-row gap-3 mb-6">
                <div className="relative flex-1 max-w-md">
                    <Search className="absolute left-3 top-1/2 -translate-y-1/2 text-text-muted w-4 h-4" />
                    <input
                        type="text"
                        placeholder="Search UID, Product, or Store..."
                        value={searchQuery}
                        onChange={(e) => setSearchQuery(e.target.value)}
                        className="w-full pl-9 pr-4 py-2 bg-bg-surface border border-border-subtle rounded-xl text-sm focus:outline-none focus:ring-2 focus:ring-brand-indigo/20 transition-all"
                    />
                </div>
                <select
                    value={statusFilter}
                    onChange={(e) => setStatusFilter(e.target.value)}
                    className="px-4 py-2 bg-bg-surface border border-border-subtle rounded-xl text-sm focus:outline-none focus:ring-2 focus:ring-brand-indigo/20"
                >
                    <option value="">All Status</option>
                    <option value="active">Active</option>
                    <option value="sold">Sold</option>
                    <option value="damaged">Damaged</option>
                </select>
                <button
                    onClick={fetchTags}
                    className="px-4 py-2 bg-bg-surface border border-border-subtle rounded-xl text-sm font-medium text-text-secondary hover:text-text-primary hover:border-border-highlight transition-all flex items-center gap-2"
                >
                    <RefreshCw size={14} className={isLoading ? 'animate-spin' : ''} /> Refresh
                </button>
            </div>

            {/* Content */}
            <motion.div
                initial={{ opacity: 0, y: 10 }}
                animate={{ opacity: 1, y: 0 }}
                className="bg-bg-surface border border-border-subtle rounded-[var(--radius-xl)] shadow-sm overflow-hidden min-h-[400px]"
            >
                {isLoading ? (
                    <div className="flex flex-col items-center justify-center h-64">
                        <Loader2 className="w-8 h-8 animate-spin text-brand-indigo mb-2" />
                        <p className="text-text-muted text-sm">Loading RFID registry...</p>
                    </div>
                ) : tags.length === 0 ? (
                    <div className="flex flex-col items-center justify-center h-64">
                        <Nfc className="w-12 h-12 text-text-muted/20 mb-3" />
                        <p className="text-text-secondary font-medium">No tags found</p>
                        <p className="text-text-muted text-xs mt-1">
                            {searchQuery || statusFilter ? 'Try adjusting your filters.' : 'No RFID tags have been registered yet.'}
                        </p>
                    </div>
                ) : (
                    <DataTable columns={columns} data={tags} />
                )}
            </motion.div>

            {/* Delete Confirmation Modal */}
            <AnimatePresence>
                {deleteConfirm && (
                    <>
                        <motion.div
                            initial={{ opacity: 0 }}
                            animate={{ opacity: 1 }}
                            exit={{ opacity: 0 }}
                            className="fixed inset-0 bg-black/60 backdrop-blur-sm z-50"
                            onClick={() => setDeleteConfirm(null)}
                        />
                        <motion.div
                            initial={{ opacity: 0, scale: 0.95, y: 20 }}
                            animate={{ opacity: 1, scale: 1, y: 0 }}
                            exit={{ opacity: 0, scale: 0.95, y: 20 }}
                            transition={{ type: 'spring', stiffness: 350, damping: 30 }}
                            className="fixed top-1/2 left-1/2 -translate-x-1/2 -translate-y-1/2 z-50 bg-bg-surface border border-border-highlight rounded-2xl p-8 w-[400px] max-w-[90vw] shadow-2xl"
                        >
                            <h3 className="text-lg font-bold text-text-primary mb-2">Delete RFID Tag</h3>
                            <p className="text-sm text-text-secondary mb-2">
                                Are you sure you want to permanently delete this tag?
                            </p>
                            <p className="text-xs font-mono text-text-muted bg-bg-deep p-2 rounded-lg mb-6">
                                UID: {deleteConfirm.id} — {deleteConfirm.linkedTo || 'Unlinked'}
                            </p>
                            <div className="flex justify-end gap-3">
                                <button
                                    onClick={() => setDeleteConfirm(null)}
                                    className="px-4 py-2 rounded-lg text-sm font-medium text-text-secondary hover:bg-bg-surface-hover"
                                >
                                    Cancel
                                </button>
                                <button
                                    onClick={handleDelete}
                                    disabled={isDeleting}
                                    className="px-4 py-2 rounded-lg text-sm font-bold text-white bg-danger hover:bg-danger/90 shadow-lg flex items-center gap-2"
                                >
                                    {isDeleting && <Loader2 className="w-3 h-3 animate-spin" />}
                                    Delete
                                </button>
                            </div>
                        </motion.div>
                    </>
                )}
            </AnimatePresence>
        </div>
    );
}
