'use client';

import { useState } from 'react';
import { Search, Filter, Nfc, RefreshCw, Trash2, Plus } from 'lucide-react';
import DataTable from '@/app/components/DataTable';
import StatusBadge from '@/app/components/StatusBadge';
import { motion } from 'framer-motion';

// Mock data
const mockTags = [
    { id: 'TAG-88219-X', type: 'Product', linkedTo: 'Premium Wireless Headphones', status: 'active', lastScanned: '2 mins ago' },
    { id: 'TAG-11029-Y', type: 'Product', linkedTo: 'Organic Green Tea', status: 'sold', lastScanned: '1 day ago' },
    { id: 'TAG-55412-Z', type: 'User', linkedTo: 'Rahul Sharma', status: 'active', lastScanned: '5 hours ago' },
    { id: 'TAG-33211-A', type: 'Unassigned', linkedTo: '—', status: 'inactive', lastScanned: 'Never' },
    { id: 'TAG-99881-B', type: 'Product', linkedTo: 'Gaming Mouse', status: 'active', lastScanned: '10 mins ago' },
];

export default function AdminRFIDPage() {
    const [searchQuery, setSearchQuery] = useState('');

    const columns = [
        {
            key: 'id',
            header: 'Tag UID',
            render: (item: any) => (
                <div className="flex items-center gap-2">
                    <div className="w-8 h-8 rounded-lg bg-bg-surface-hover/50 flex items-center justify-center shrink-0 border border-border-subtle">
                        <Nfc size={14} className="text-brand-indigo" />
                    </div>
                    <span className="font-mono text-xs text-text-primary font-medium">{item.id}</span>
                </div>
            )
        },
        {
            key: 'type',
            header: 'Type',
            render: (item: any) => (
                <span className={`text-xs font-semibold px-2 py-1 rounded bg-bg-surface-hover ${item.type === 'Product' ? 'text-brand-cyan' : item.type === 'User' ? 'text-brand-indigo' : 'text-text-muted'
                    }`}>
                    {item.type}
                </span>
            )
        },
        {
            key: 'linkedTo',
            header: 'Linked Entity',
            render: (item: any) => (
                <span className="text-sm text-text-primary truncate max-w-[200px]">{item.linkedTo}</span>
            )
        },
        {
            key: 'status',
            header: 'Status',
            render: (item: any) => {
                const variant = item.status === 'active' ? 'active' : item.status === 'sold' ? 'approved' : 'inactive';
                return <StatusBadge variant={variant}>{item.status}</StatusBadge>;
            }
        },
        {
            key: 'lastScanned',
            header: 'Last Seen',
            render: (item: any) => (
                <span className="text-xs text-text-muted">{item.lastScanned}</span>
            )
        },
        {
            key: 'actions',
            header: 'Actions',
            render: (item: any) => (
                <div className="flex gap-2">
                    <button className="p-1.5 hover:bg-bg-surface-hover rounded-md text-text-muted hover:text-brand-cyan transition-colors" title="Remap">
                        <RefreshCw size={14} />
                    </button>
                    <button className="p-1.5 hover:bg-bg-surface-hover rounded-md text-text-muted hover:text-danger transition-colors" title="Delete">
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
                    <p className="text-text-secondary text-sm">Monitor and provision NFC/RFID tags.</p>
                </div>

                {/* Actions */}
                <div className="flex items-center gap-3">
                    <button className="flex items-center gap-2 px-4 py-2 bg-brand-indigo text-white rounded-xl text-sm font-bold hover:bg-brand-indigo-light shadow-lg shadow-brand-indigo/20 transition-all">
                        <Plus size={16} /> Register New Tag
                    </button>
                </div>
            </div>

            {/* Search */}
            <div className="flex items-center gap-3 mb-6">
                <div className="relative">
                    <Search className="absolute left-3 top-1/2 -translate-y-1/2 text-text-muted w-4 h-4" />
                    <input
                        type="text"
                        placeholder="Search Tag UID, Product..."
                        value={searchQuery}
                        onChange={(e) => setSearchQuery(e.target.value)}
                        className="pl-9 pr-4 py-2 bg-bg-surface border border-border-subtle rounded-xl text-sm focus:outline-none focus:ring-2 focus:ring-brand-indigo/20 w-64 transition-all"
                    />
                </div>
                <button className="flex items-center gap-2 px-4 py-2 bg-bg-surface border border-border-subtle rounded-xl text-sm font-medium text-text-secondary hover:text-text-primary hover:border-border-highlight transition-all">
                    <Filter size={16} /> Filters
                </button>
            </div>

            {/* Content */}
            <motion.div
                initial={{ opacity: 0, y: 10 }}
                animate={{ opacity: 1, y: 0 }}
                className="bg-bg-surface border border-border-subtle rounded-[var(--radius-xl)] shadow-sm overflow-hidden"
            >
                <DataTable columns={columns} data={mockTags} />
            </motion.div>
        </div>
    );
}
