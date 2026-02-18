'use client';

import React, { useState, useEffect, useCallback } from 'react';

import { Search, Filter, Nfc, RefreshCw, Trash2, Loader2, AlertTriangle } from 'lucide-react';
import DataTable from '@/app/components/DataTable';
import StatusBadge from '@/app/components/StatusBadge';
import { motion } from 'framer-motion';
import api from '@/lib/axios';
import { toast } from 'react-hot-toast';

interface RfidTag {
    id: string; // The UID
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

    const fetchTags = useCallback(async () => {
        setIsLoading(true);
        try {
            const params: any = { limit: 50 };
            if (searchQuery) params.search = searchQuery;
            if (statusFilter) params.status = statusFilter;

            const res = await api.get('/admin/rfid/tags', { params });
            if (res.data) {
                setTags(res.data.tags);
                setTotal(res.data.total);
            }
        } catch (error) {
            console.error('Failed to fetch tags', error);
            toast.error('Failed to load RFID tags');
        } finally {
            setIsLoading(false);
        }
    }, [searchQuery, statusFilter]);

    // Debounce search
    useEffect(() => {
        const timer = setTimeout(() => {
            fetchTags();
        }, 500);
        return () => clearTimeout(timer);
    }, [fetchTags]);

    const handleDelete = async (tagId: string) => {
        if (!confirm('Are you sure you want to force delete this tag? This action cannot be undone.')) return;

        try {
            await api.delete(`/admin/rfid/tags/${tagId}`);
            toast.success('Tag deleted successfully');
            fetchTags();
        } catch (error: any) {
            toast.error(error?.response?.data?.detail || 'Failed to delete tag');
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
                        <span className="text-[10px] text-text-muted">SKU: {item.sku}</span>
                    </div>
                </div>
            )
        },
        {
            key: 'linkedTo',
            header: 'Product / Entity',
            render: (item: RfidTag) => (
                <div className="flex flex-col">
                    <span className="text-sm text-text-primary font-medium truncate max-w-[180px]">{item.linkedTo}</span>
                    <span className="text-xs text-text-muted">{item.store_name}</span>
                </div>
            )
        },
        {
            key: 'status',
            header: 'Status',
            render: (item: RfidTag) => (
                <StatusBadge variant={item.status as any}>{item.status}</StatusBadge>
            )
        },
        {
            key: 'lastScanned',
            header: 'Registered',
            render: (item: RfidTag) => (
                <span className="text-xs text-text-muted">
                    {item.created_at ? new Date(item.created_at).toLocaleDateString() : '-'}
                </span>
            )
        },
        {
            key: 'actions',
            header: 'Actions',
            render: (item: RfidTag) => (
                <div className="flex gap-2">
                    <button
                        onClick={() => handleDelete(item.db_id)}
                        className="p-1.5 hover:bg-danger/10 rounded-md text-text-muted hover:text-danger transition-colors"
                        title="Force Delete"
                    >
                        <Trash2 size={14} />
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
                    onClick={() => fetchTags()}
                    className="px-4 py-2 bg-bg-surface border border-border-subtle rounded-xl text-sm font-medium text-text-secondary hover:text-text-primary hover:border-border-highlight transition-all flex items-center gap-2"
                >
                    <RefreshCw size={14} /> Refresh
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
                        <p className="text-text-muted text-xs">Try adjusting your filters</p>
                    </div>
                ) : (
                    <DataTable columns={columns} data={tags} />
                )}
            </motion.div>
        </div>
    );
}
