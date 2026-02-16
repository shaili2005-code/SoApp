'use client';

import { Store, Users, DollarSign, Activity, CheckCircle, AlertTriangle, Loader2, Server, Database, Nfc } from 'lucide-react';
import MetricCard from '@/app/components/MetricCard';
import ChartCard from '@/app/components/ChartCard';
import DataTable from '@/app/components/DataTable';
import StatusBadge from '@/app/components/StatusBadge';
import { motion, AnimatePresence } from 'framer-motion';
import { useState } from 'react';
import { useAdminDashboard } from '@/hooks/useDashboard';
import { approveStore, rejectStore, type AdminStore } from '@/lib/api';
import Link from 'next/link';
import { cn } from '@/lib/utils';

/** Format currency: $0–$999 shows as-is, $1k+, $1M+ etc. */
function formatCurrency(amount: number): string {
    if (amount >= 1_000_000) return `₹${(amount / 1_000_000).toFixed(1)}M`;
    if (amount >= 1_000) return `₹${(amount / 1_000).toFixed(1)}k`;
    return `₹${amount.toFixed(2)}`;
}

export default function AdminDashboard() {
    const { data: stats, isLoading, error, mutate } = useAdminDashboard();
    const [actionLoading, setActionLoading] = useState<string | null>(null);
    const [actionError, setActionError] = useState('');
    const [confirmModal, setConfirmModal] = useState<{ action: 'approve' | 'reject'; store: AdminStore } | null>(null);

    const handleStoreAction = async () => {
        if (!confirmModal) return;
        const { action, store } = confirmModal;
        setActionLoading(store.id);
        setActionError('');
        try {
            if (action === 'approve') {
                await approveStore(store.id);
            } else {
                await rejectStore(store.id);
            }
            setConfirmModal(null);
            mutate(); // Re-fetch dashboard data
        } catch (err: any) {
            setActionError(`Failed to ${action} store. ${err?.response?.data?.detail || ''}`);
        } finally {
            setActionLoading(null);
        }
    };

    const storeColumns = [
        {
            key: 'name',
            header: 'Store',
            render: (item: AdminStore) => (
                <div>
                    <span className="text-text-primary font-semibold block">{item.name}</span>
                    <span className="text-text-muted text-xs">{item.city || item.address || '—'}</span>
                </div>
            ),
        },
        {
            key: 'owner',
            header: 'Owner',
            render: (item: AdminStore) => (
                <span className="text-text-muted text-xs">{item.owner_email}</span>
            ),
        },
        {
            key: 'status',
            header: 'Status',
            render: (item: AdminStore) => (
                <StatusBadge variant={item.status as any}>
                    {item.status.charAt(0).toUpperCase() + item.status.slice(1)}
                </StatusBadge>
            ),
        },
        {
            key: 'actions',
            header: 'Actions',
            render: (item: AdminStore) => (
                <div className="flex items-center gap-2">
                    <button
                        onClick={(e) => { e.stopPropagation(); setConfirmModal({ action: 'approve', store: item }); }}
                        disabled={actionLoading === item.id}
                        className="p-1.5 rounded-lg bg-success/10 text-success hover:bg-success/20 transition-colors border border-success/20"
                        title="Approve"
                    >
                        <CheckCircle size={14} />
                    </button>
                    <button
                        onClick={(e) => { e.stopPropagation(); setConfirmModal({ action: 'reject', store: item }); }}
                        disabled={actionLoading === item.id}
                        className="p-1.5 rounded-lg bg-danger/10 text-danger hover:bg-danger/20 transition-colors border border-danger/20"
                        title="Reject"
                    >
                        <AlertTriangle size={14} />
                    </button>
                </div>
            ),
        },
    ];

    const pendingStores = stats?.pending_stores || [];

    // System Health Mock Data (To be connected to real API later)
    const systemHealth = [
        { name: 'Database', status: 'optimal', icon: Database, label: 'PostgreSQL - 98% Connections' },
        { name: 'API Server', status: 'optimal', icon: Server, label: 'Uptime: 99.99%' },
        { name: 'RFID Nodes', status: 'warning', icon: Nfc, label: '2/50 Nodes Offline' },
    ];

    return (
        <div className="space-y-8 max-w-7xl mx-auto">
            {/* ---- Greeting ---- */}
            <div className="flex items-center justify-between">
                <div>
                    <h2 className="text-2xl font-bold text-text-primary tracking-tight">Control Center</h2>
                    <p className="text-text-secondary text-sm">System performance and operational overview.</p>
                </div>
                <div className="flex gap-2">
                    <span className="px-3 py-1 bg-green-500/10 border border-green-500/20 text-green-500 text-xs font-semibold rounded-full flex items-center gap-1.5">
                        <span className="w-1.5 h-1.5 rounded-full bg-green-500 animate-pulse" />
                        System Operational
                    </span>
                </div>
            </div>

            {/* ---- Error Banner ---- */}
            <AnimatePresence>
                {(actionError || (error && stats)) && (
                    <motion.div
                        initial={{ opacity: 0, height: 0 }}
                        animate={{ opacity: 1, height: 'auto' }}
                        exit={{ opacity: 0, height: 0 }}
                        className="p-4 rounded-xl bg-danger/10 border border-danger/20 text-danger text-sm font-medium flex items-center gap-2"
                    >
                        <AlertTriangle className="w-4 h-4 shrink-0" />
                        {actionError || error}
                    </motion.div>
                )}
            </AnimatePresence>

            {/* ---- Top Row: Key Metrics ---- */}
            <div className="grid gap-6 md:grid-cols-3">
                <MetricCard
                    title="Platform Revenue"
                    value={formatCurrency(stats?.revenue.total ?? 0)}
                    trend={stats?.revenue.growth ?? 0}
                    trendLabel="vs prev 30d"
                    icon={DollarSign}
                    delay={0}
                    loading={isLoading}
                />
                <MetricCard
                    title="Active Stores"
                    value={String(stats?.stores.total ?? 0)}
                    trend={stats?.stores.growth ?? 0}
                    trendLabel="vs prev 30d"
                    icon={Store}
                    delay={0.1}
                    loading={isLoading}
                />
                <MetricCard
                    title="Total Users"
                    value={String(stats?.users.total ?? 0)}
                    trend={stats?.users.growth ?? 0}
                    trendLabel="vs prev 30d"
                    icon={Users}
                    delay={0.2}
                    loading={isLoading}
                />
            </div>

            {/* ---- Middle Row: Health & Trends ---- */}
            <div className="grid gap-6 md:grid-cols-3 h-full">
                {/* System Health Panel (1 col) */}
                <motion.div
                    initial={{ opacity: 0, y: 20 }}
                    animate={{ opacity: 1, y: 0 }}
                    transition={{ delay: 0.3 }}
                    className="md:col-span-1 bg-bg-surface border border-border-subtle rounded-[var(--radius-xl)] p-6 flex flex-col gap-4 shadow-sm"
                >
                    <h3 className="text-sm font-bold text-text-secondary uppercase tracking-wider">System Health</h3>
                    <div className="space-y-4">
                        {systemHealth.map((item, i) => (
                            <div key={i} className="flex items-start gap-4 p-3 rounded-xl bg-bg-deep/50 hover:bg-bg-deep transition-colors border border-transparent hover:border-border-subtle group">
                                <div className={cn(
                                    "p-2.5 rounded-lg shrink-0",
                                    item.status === 'optimal' ? "bg-emerald-500/10 text-emerald-500" : "bg-amber-500/10 text-amber-500"
                                )}>
                                    <item.icon size={18} />
                                </div>
                                <div>
                                    <div className="text-sm font-semibold text-text-primary">{item.name}</div>
                                    <div className="text-xs text-text-muted mt-0.5">{item.label}</div>
                                </div>
                            </div>
                        ))}
                    </div>
                    <div className="mt-auto pt-4 border-t border-border-subtle">
                        <Link href="/app/admin/settings" className="text-xs font-medium text-text-muted hover:text-text-primary flex items-center gap-1 transition-colors">
                            View Server Logs →
                        </Link>
                    </div>
                </motion.div>

                {/* Revenue Trend Chart (2 cols) */}
                <div className="md:col-span-2 min-h-[300px]">
                    {isLoading ? (
                        <div className="h-full bg-bg-surface border border-border-subtle rounded-[var(--radius-xl)] animate-pulse" />
                    ) : stats?.revenue_trend && stats.revenue_trend.reduce((a: any, b: any) => a + (b.value || 0), 0) > 0 ? (
                        <ChartCard
                            title="Revenue Trend"
                            subtitle="30-day transaction volume"
                            data={stats.revenue_trend}
                            color="#22C55E"
                            growth={stats.revenue.growth}
                            valuePrefix="₹"
                            delay={0.4}
                        />
                    ) : (
                        <motion.div
                            initial={{ opacity: 0 }} animate={{ opacity: 1 }}
                            className="h-full bg-bg-surface border border-border-subtle rounded-[var(--radius-xl)] flex flex-col items-center justify-center p-8 text-center"
                        >
                            <div className="w-16 h-16 rounded-full bg-bg-deep flex items-center justify-center mb-4">
                                <Activity className="w-8 h-8 text-text-muted" />
                            </div>
                            <h3 className="text-lg font-semibold text-text-primary">No Recent Activity</h3>
                            <p className="text-sm text-text-secondary max-w-xs mt-2">Revenue trends will appear here once orders start coming in.</p>
                        </motion.div>
                    )}
                </div>
            </div>

            {/* ---- Bottom Row: Actions ---- */}
            <div className="grid gap-6 md:grid-cols-1">
                {/* Store Approvals */}
                <motion.div
                    initial={{ opacity: 0, y: 16 }}
                    animate={{ opacity: 1, y: 0 }}
                    transition={{ delay: 0.5 }}
                    className="bg-bg-surface border border-border-subtle rounded-[var(--radius-xl)] overflow-hidden shadow-sm"
                >
                    <div className="flex items-center justify-between p-6 border-b border-border-subtle bg-bg-surface/50">
                        <div className="flex items-center gap-3">
                            <Activity className="w-4 h-4 text-brand-indigo" />
                            <h3 className="text-sm font-bold text-text-primary">Pending Actions</h3>
                            {pendingStores.length > 0 && (
                                <span className="px-2 py-0.5 rounded-full bg-brand-indigo/10 text-brand-indigo text-xs font-bold border border-brand-indigo/20">
                                    {pendingStores.length}
                                </span>
                            )}
                        </div>
                        <Link href="/app/admin/stores" className="text-xs font-semibold text-text-muted hover:text-text-primary transition-colors">
                            Manage Stores
                        </Link>
                    </div>

                    {isLoading ? (
                        <div className="p-4 space-y-2">
                            {[...Array(2)].map((_, i) => <div key={i} className="h-10 rounded bg-bg-surface-hover animate-pulse" />)}
                        </div>
                    ) : pendingStores.length > 0 ? (
                        <div className="p-2">
                            <DataTable columns={storeColumns} data={pendingStores} />
                        </div>
                    ) : (
                        <div className="py-12 flex flex-col items-center justify-center text-center">
                            <div className="w-12 h-12 rounded-full bg-success/10 flex items-center justify-center mb-3">
                                <CheckCircle className="w-6 h-6 text-success" />
                            </div>
                            <p className="text-text-primary font-medium">All caught up!</p>
                            <p className="text-text-muted text-xs mt-1">No pending store applications requiring review.</p>
                        </div>
                    )}
                </motion.div>
            </div>

            {/* ---- Confirmation Modal ---- */}
            <AnimatePresence>
                {confirmModal && (
                    <>
                        <motion.div
                            initial={{ opacity: 0 }}
                            animate={{ opacity: 1 }}
                            exit={{ opacity: 0 }}
                            className="fixed inset-0 bg-black/60 backdrop-blur-sm z-50"
                            onClick={() => setConfirmModal(null)}
                        />
                        <motion.div
                            initial={{ opacity: 0, scale: 0.95, y: 20 }}
                            animate={{ opacity: 1, scale: 1, y: 0 }}
                            exit={{ opacity: 0, scale: 0.95, y: 20 }}
                            transition={{ type: 'spring', stiffness: 350, damping: 30 }}
                            className="fixed top-1/2 left-1/2 -translate-x-1/2 -translate-y-1/2 z-50 bg-bg-surface border border-border-highlight rounded-2xl p-8 w-[400px] max-w-[90vw] shadow-2xl"
                        >
                            <h3 className="text-lg font-bold text-text-primary mb-2">
                                {confirmModal.action === 'approve' ? 'Approve Store' : 'Reject Store'}
                            </h3>
                            <p className="text-sm text-text-secondary mb-6">
                                Are you sure you want to {confirmModal.action} <strong>{confirmModal.store.name}</strong>?
                            </p>
                            <div className="flex justify-end gap-3">
                                <button
                                    onClick={() => setConfirmModal(null)}
                                    className="px-4 py-2 rounded-lg text-sm font-medium text-text-secondary hover:bg-bg-surface-hover"
                                >
                                    Cancel
                                </button>
                                <button
                                    onClick={handleStoreAction}
                                    disabled={!!actionLoading}
                                    className={cn(
                                        "px-4 py-2 rounded-lg text-sm font-bold text-white shadow-lg flex items-center gap-2",
                                        confirmModal.action === 'approve' ? 'bg-success hover:bg-success-muted' : 'bg-danger hover:bg-danger-muted'
                                    )}
                                >
                                    {actionLoading && <Loader2 className="w-3 h-3 animate-spin" />}
                                    Confirm
                                </button>
                            </div>
                        </motion.div>
                    </>
                )}
            </AnimatePresence>
        </div>
    );
}
