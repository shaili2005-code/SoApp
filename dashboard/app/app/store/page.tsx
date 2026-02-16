'use client';

import { DollarSign, ShoppingBag, Package, AlertTriangle, TrendingUp, ArrowUpRight } from 'lucide-react';
import MetricCard from '@/app/components/MetricCard';
import ChartCard from '@/app/components/ChartCard';
import DataTable from '@/app/components/DataTable';
import StatusBadge from '@/app/components/StatusBadge';
import { motion } from 'framer-motion';
import Link from 'next/link';
import { useStoreDashboard } from '@/hooks/useDashboard';
import type { StoreTransaction, LowStockProduct } from '@/lib/api';

export default function StoreDashboard() {
    const { data: stats, isLoading, error, mutate } = useStoreDashboard();

    const orderColumns = [
        {
            key: 'id',
            header: 'Order ID',
            render: (item: StoreTransaction) => (
                <span className="font-mono text-brand-cyan text-sm">{item.id}</span>
            ),
        },
        {
            key: 'items',
            header: 'Items',
            render: (item: StoreTransaction) => (
                <span className="text-text-secondary">{item.items} items</span>
            ),
        },
        {
            key: 'total',
            header: 'Total',
            render: (item: StoreTransaction) => (
                <span className="text-text-primary font-semibold">₹{item.amount.toFixed(2)}</span>
            ),
        },
        {
            key: 'payment',
            header: 'Payment',
            render: (item: StoreTransaction) => (
                <StatusBadge variant="active">{item.payment}</StatusBadge>
            ),
        },
        {
            key: 'time',
            header: 'Time',
            render: (item: StoreTransaction) => (
                <span className="text-text-muted text-xs">{item.time}</span>
            ),
        },
    ];

    // ── Error State ──
    if (error && !stats) {
        return (
            <div className="flex items-center justify-center min-h-[50vh]">
                <div className="text-center p-8 bg-bg-surface border border-danger/20 rounded-2xl max-w-md">
                    <AlertTriangle className="w-12 h-12 text-danger mx-auto mb-4" />
                    <h3 className="text-lg font-bold text-text-primary mb-2">Connection Error</h3>
                    <p className="text-text-secondary text-sm mb-6">{error}</p>
                    <button
                        onClick={() => mutate()}
                        className="px-6 py-2.5 rounded-xl bg-brand-indigo text-white font-semibold hover:bg-brand-indigo-light transition-colors"
                    >
                        Retry
                    </button>
                </div>
            </div>
        );
    }

    const recentTransactions = stats?.recent_transactions || [];

    return (
        <div className="space-y-8">
            {/* ---- Greeting ---- */}
            <div className="flex items-center justify-between mb-4">
                <div>
                    <h2 className="text-3xl font-bold text-text-primary tracking-tight">
                        {stats?.store_name ? `${stats.store_name} — Overview` : isLoading ? '' : 'Store Overview'}
                    </h2>
                    <p className="text-text-secondary mt-1">
                        Real-time performance metrics for today, {new Date().toLocaleDateString('en-US', { weekday: 'long', month: 'long', day: 'numeric' })}.
                    </p>
                </div>
                <Link
                    href="/app/store/products"
                    className="hidden md:inline-flex items-center gap-2 px-5 py-2.5 rounded-xl bg-brand-indigo text-white text-sm font-semibold hover:bg-brand-indigo-light transition-colors shadow-lg shadow-brand-indigo/20"
                >
                    <Package size={16} /> Manage Products
                </Link>
            </div>

            {/* ---- KPI Cards ---- */}
            <div className="grid gap-6 md:grid-cols-2 lg:grid-cols-4">
                <MetricCard
                    title="Today's Revenue"
                    value={`₹${(stats?.revenue ?? 0).toFixed(2)}`}
                    trend={stats?.revenue_growth ?? 0}
                    trendLabel="vs yesterday"
                    icon={DollarSign}
                    delay={0}
                    loading={isLoading}
                />
                <MetricCard
                    title="Transactions"
                    value={String(stats?.transactions ?? 0)}
                    trend={stats?.transactions_growth ?? 0}
                    trendLabel="vs yesterday"
                    icon={ShoppingBag}
                    delay={0.1}
                    loading={isLoading}
                />
                <MetricCard
                    title="Avg Order Value"
                    value={`₹${(stats?.avg_order_value ?? 0).toFixed(2)}`}
                    trend={0}
                    trendLabel="per order"
                    icon={TrendingUp}
                    delay={0.2}
                    loading={isLoading}
                />
                <MetricCard
                    title="Low Stock"
                    value={String(stats?.low_stock_count ?? 0)}
                    trend={stats?.low_stock_count ? -1 : 0}
                    trendLabel="need restock"
                    icon={AlertTriangle}
                    delay={0.3}
                    loading={isLoading}
                />
            </div>

            {/* ---- Summary Row ---- */}
            {!isLoading && stats && (
                <motion.div
                    initial={{ opacity: 0, y: 12 }}
                    animate={{ opacity: 1, y: 0 }}
                    transition={{ delay: 0.35, duration: 0.4 }}
                    className="grid gap-6 md:grid-cols-3"
                >
                    <div className="motion-card p-5 flex items-center justify-between">
                        <div>
                            <p className="text-xs text-text-muted font-medium">Total Products</p>
                            <p className="text-2xl font-bold text-text-primary mt-1">{stats.products.toLocaleString()}</p>
                        </div>
                        <Package className="w-8 h-8 text-brand-cyan/40" />
                    </div>
                    <div className="motion-card p-5 flex items-center justify-between">
                        <div>
                            <p className="text-xs text-text-muted font-medium">Avg Items / Order</p>
                            <p className="text-2xl font-bold text-text-primary mt-1">{stats.avg_items_per_order}</p>
                        </div>
                        <ShoppingBag className="w-8 h-8 text-brand-indigo/40" />
                    </div>
                    <div className="motion-card p-5 flex items-center justify-between">
                        <div>
                            <p className="text-xs text-text-muted font-medium">Active RFID Tags</p>
                            <p className="text-2xl font-bold text-text-primary mt-1">{stats.active_rfid_tags}</p>
                        </div>
                        <ArrowUpRight className="w-8 h-8 text-success/40" />
                    </div>
                </motion.div>
            )}

            {/* ---- Charts Row (Recharts) ---- */}
            <div className="grid gap-6 md:grid-cols-2">
                {isLoading ? (
                    <>
                        <div className="h-[280px] bg-bg-surface border border-border-subtle rounded-[var(--radius-xl)] animate-pulse" />
                        <div className="h-[280px] bg-bg-surface border border-border-subtle rounded-[var(--radius-xl)] animate-pulse" />
                    </>
                ) : (
                    <>
                        <ChartCard
                            title="Revenue Trend"
                            subtitle="Daily gross revenue (30 days)"
                            data={stats?.revenue_trend || []}
                            color="#38BDF8"
                            growth={stats?.revenue_growth}
                            valuePrefix="₹"
                            delay={0.4}
                        />
                        <ChartCard
                            title="Order Volume"
                            subtitle="Daily transactions (30 days)"
                            data={stats?.order_trend || []}
                            color="#6366F1"
                            growth={stats?.transactions_growth}
                            delay={0.5}
                        />
                    </>
                )}
            </div>

            {/* ---- Recent Orders Table ---- */}
            <motion.div
                initial={{ opacity: 0, y: 16 }}
                animate={{ opacity: 1, y: 0 }}
                transition={{ delay: 0.6, duration: 0.5, ease: [0.22, 0.61, 0.36, 1] }}
                className="bg-bg-surface border border-border-subtle rounded-[var(--radius-xl)] overflow-hidden shadow-lg"
            >
                <div className="flex items-center justify-between p-6 border-b border-border-subtle">
                    <h3 className="text-lg font-bold text-text-primary">Recent Orders</h3>
                    <Link href="/app/store/orders" className="text-sm font-medium text-brand-cyan hover:text-brand-cyan-light transition-colors">
                        View All Orders →
                    </Link>
                </div>
                <div className="p-2">
                    {isLoading ? (
                        <div className="space-y-3 p-4">
                            {[...Array(3)].map((_, i) => <div key={i} className="h-12 rounded-lg bg-bg-surface-hover animate-pulse" />)}
                        </div>
                    ) : recentTransactions.length > 0 ? (
                        <DataTable columns={orderColumns} data={recentTransactions} />
                    ) : (
                        <div className="text-center py-12 text-text-muted text-sm">No orders yet today.</div>
                    )}
                </div>
            </motion.div>

            {/* ---- Low Stock Alert ---- */}
            {!isLoading && stats?.low_stock_products && stats.low_stock_products.length > 0 && (
                <motion.div
                    initial={{ opacity: 0, y: 16 }}
                    animate={{ opacity: 1, y: 0 }}
                    transition={{ delay: 0.7, duration: 0.5, ease: [0.22, 0.61, 0.36, 1] }}
                    className="bg-bg-surface border border-warning/20 rounded-[var(--radius-xl)] overflow-hidden shadow-lg"
                >
                    <div className="flex items-center gap-3 p-6 border-b border-border-subtle">
                        <AlertTriangle className="w-5 h-5 text-warning" />
                        <h3 className="text-lg font-bold text-text-primary">Low Stock Alert</h3>
                        <span className="px-2.5 py-0.5 rounded-full bg-warning/15 text-warning text-xs font-semibold border border-warning/20">
                            {stats.low_stock_products.length} products
                        </span>
                    </div>
                    <div className="p-6">
                        <div className="space-y-3">
                            {stats.low_stock_products.map((p: LowStockProduct, i: number) => (
                                <div key={i} className="flex items-center justify-between p-3 rounded-xl bg-bg-deep/50 border border-border-subtle">
                                    <span className="text-text-primary font-medium text-sm">{p.name}</span>
                                    <div className="flex items-center gap-3">
                                        <span className={`text-sm font-bold ${p.stock <= 3 ? 'text-danger' : 'text-warning'}`}>
                                            {p.stock} left
                                        </span>
                                        <span className="text-text-muted text-xs">/ {p.threshold} min</span>
                                    </div>
                                </div>
                            ))}
                        </div>
                    </div>
                </motion.div>
            )}
        </div>
    );
}
