'use client';

import { useState, useEffect } from 'react';
import {
    LayoutDashboard,
    ArrowUpRight,
    ArrowDownRight,
    Package,
    ShoppingCart,
    DollarSign,
    TrendingUp,
    AlertTriangle,
    Nfc
} from 'lucide-react';
import { getStoreStats } from '@/lib/api';
import { motion } from 'framer-motion';
import { AreaChart, Area, XAxis, YAxis, CartesianGrid, Tooltip, ResponsiveContainer } from 'recharts';

export default function StoreDashboard() {
    const [stats, setStats] = useState<any>(null);
    const [isLoading, setIsLoading] = useState(true);

    useEffect(() => {
        const fetchStats = async () => {
            try {
                const data = await getStoreStats();
                setStats(data);
            } catch (error) {
                console.error('Failed to fetch store stats:', error);
            } finally {
                setIsLoading(false);
            }
        };

        fetchStats();
    }, []);

    if (isLoading) {
        return (
            <div className="flex items-center justify-center h-96">
                <div className="w-8 h-8 border-2 border-brand-cyan border-t-transparent rounded-full animate-spin" />
            </div>
        );
    }

    if (!stats) return null;

    return (
        <div className="space-y-8">
            {/* Header */}
            <div>
                <h1 className="text-2xl font-bold text-text-primary tracking-tight">
                    {stats.store_name} Dashboard
                </h1>
                <p className="text-text-secondary text-sm">Overview of your store's performance.</p>
            </div>

            {/* KPI Cards */}
            <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-4">
                <KPICard
                    title="Daily Revenue"
                    value={`₹${stats.revenue.toLocaleString()}`}
                    change={stats.revenue_growth}
                    icon={<DollarSign size={20} />}
                    trend="up"
                />
                <KPICard
                    title="Today's Orders"
                    value={stats.transactions}
                    change={stats.transactions_growth}
                    icon={<ShoppingCart size={20} />}
                    trend="up"
                />
                <KPICard
                    title="Total Products"
                    value={stats.products}
                    icon={<Package size={20} />}
                    subtext={`${stats.low_stock_count} Low Stock`}
                />
                <KPICard
                    title="Active RFID Tags"
                    value={stats.active_rfid_tags}
                    icon={<Nfc size={20} />}
                />
            </div>

            <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
                {/* Revenue Chart */}
                <motion.div
                    initial={{ opacity: 0, y: 20 }}
                    animate={{ opacity: 1, y: 0 }}
                    className="lg:col-span-2 bg-bg-surface border border-border-subtle rounded-[var(--radius-xl)] p-6 shadow-sm"
                >
                    <div className="flex items-center justify-between mb-6">
                        <h3 className="font-bold text-text-primary">Revenue Trend (30 Days)</h3>
                        <div className="flex items-center gap-2 text-xs font-medium text-success bg-success/10 px-2 py-1 rounded-lg">
                            <TrendingUp size={14} />
                            <span>+12.5%</span>
                        </div>
                    </div>
                    <div className="h-[300px] w-full">
                        <ResponsiveContainer width="100%" height="100%">
                            <AreaChart data={stats.revenue_trend}>
                                <defs>
                                    <linearGradient id="colorRev" x1="0" y1="0" x2="0" y2="1">
                                        <stop offset="5%" stopColor="#6366f1" stopOpacity={0.3} />
                                        <stop offset="95%" stopColor="#6366f1" stopOpacity={0} />
                                    </linearGradient>
                                </defs>
                                <CartesianGrid strokeDasharray="3 3" stroke="#334155" opacity={0.2} vertical={false} />
                                <XAxis
                                    dataKey="date"
                                    tickFormatter={(val) => new Date(val).getDate().toString()}
                                    axisLine={false}
                                    tickLine={false}
                                    tick={{ fill: '#94a3b8', fontSize: 12 }}
                                    dy={10}
                                />
                                <YAxis
                                    axisLine={false}
                                    tickLine={false}
                                    tick={{ fill: '#94a3b8', fontSize: 12 }}
                                    tickFormatter={(val) => `₹${val / 1000}k`}
                                />
                                <Tooltip
                                    contentStyle={{ backgroundColor: '#1e293b', borderColor: '#334155', borderRadius: '12px' }}
                                    itemStyle={{ color: '#fff' }}
                                    labelStyle={{ color: '#94a3b8' }}
                                />
                                <Area
                                    type="monotone"
                                    dataKey="value"
                                    stroke="#6366f1"
                                    strokeWidth={3}
                                    fillOpacity={1}
                                    fill="url(#colorRev)"
                                />
                            </AreaChart>
                        </ResponsiveContainer>
                    </div>
                </motion.div>

                {/* Right Column: Alerts & Recent */}
                <div className="space-y-6">
                    {/* Low Stock Alert */}
                    <motion.div
                        initial={{ opacity: 0, y: 20 }}
                        animate={{ opacity: 1, y: 0 }}
                        transition={{ delay: 0.1 }}
                        className="bg-bg-surface border border-border-subtle rounded-[var(--radius-xl)] p-6 shadow-sm"
                    >
                        <h3 className="font-bold text-text-primary mb-4 flex items-center gap-2">
                            <AlertTriangle size={18} className="text-warning" />
                            Low Stock Alerts
                        </h3>
                        <div className="space-y-3">
                            {stats.low_stock_products.length > 0 ? (
                                stats.low_stock_products.map((item: any, i: number) => (
                                    <div key={i} className="flex items-center justify-between p-3 rounded-lg bg-bg-surface-hover/50 border border-border-subtle">
                                        <div>
                                            <p className="text-sm font-medium text-text-primary truncate max-w-[150px]">{item.name}</p>
                                            <p className="text-xs text-text-muted">Stock: <span className="text-warning font-bold">{item.stock}</span></p>
                                        </div>
                                        <button className="text-xs font-semibold text-brand-cyan hover:underline">Restock</button>
                                    </div>
                                ))
                            ) : (
                                <p className="text-sm text-text-muted">No low stock items.</p>
                            )}
                        </div>
                    </motion.div>

                    {/* Recent Orders */}
                    <motion.div
                        initial={{ opacity: 0, y: 20 }}
                        animate={{ opacity: 1, y: 0 }}
                        transition={{ delay: 0.2 }}
                        className="bg-bg-surface border border-border-subtle rounded-[var(--radius-xl)] p-6 shadow-sm"
                    >
                        <h3 className="font-bold text-text-primary mb-4">Recent Orders</h3>
                        <div className="space-y-0">
                            {stats.recent_transactions.map((tx: any, i: number) => (
                                <div key={i} className="flex items-center justify-between py-3 border-b border-border-subtle last:border-0 hover:bg-white/5 px-2 -mx-2 rounded-lg transition-colors cursor-pointer">
                                    <div className="flex items-center gap-3">
                                        <div className="w-8 h-8 rounded-full bg-brand-indigo/20 flex items-center justify-center text-brand-indigo">
                                            <ShoppingCart size={14} />
                                        </div>
                                        <div>
                                            <p className="text-sm font-medium text-text-primary">Order #{tx.id}</p>
                                            <p className="text-xs text-text-muted">{tx.items} items • {tx.time}</p>
                                        </div>
                                    </div>
                                    <span className="text-sm font-bold text-text-primary">₹{tx.amount}</span>
                                </div>
                            ))}
                        </div>
                    </motion.div>
                </div>
            </div>
        </div>
    );
}

function KPICard({ title, value, change, icon, trend, subtext }: any) {
    return (
        <motion.div
            whileHover={{ y: -2 }}
            className="bg-bg-surface border border-border-subtle rounded-[var(--radius-xl)] p-6 shadow-sm relative overflow-hidden group"
        >
            <div className="absolute top-0 right-0 p-6 opacity-10 group-hover:opacity-20 transition-opacity text-text-primary">
                {icon}
            </div>
            <p className="text-text-secondary text-xs font-medium uppercase tracking-wider mb-2">{title}</p>
            <div className="flex items-baseline gap-2">
                <h3 className="text-3xl font-bold text-text-primary">{value}</h3>
            </div>

            {(change !== undefined || subtext) && (
                <div className="mt-3 flex items-center gap-2">
                    {change !== undefined && (
                        <span className={`text-xs font-bold px-2 py-0.5 rounded-md flex items-center gap-1 ${change >= 0 ? 'bg-success/10 text-success' : 'bg-danger/10 text-danger'
                            }`}>
                            {change >= 0 ? <ArrowUpRight size={12} /> : <ArrowDownRight size={12} />}
                            {Math.abs(change)}%
                        </span>
                    )}
                    {subtext && (
                        <span className="text-xs text-text-muted font-medium">{subtext}</span>
                    )}
                </div>
            )}
        </motion.div>
    );
}
