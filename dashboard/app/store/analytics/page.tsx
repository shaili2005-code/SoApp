'use client';

import { BarChart3, TrendingUp, AlertTriangle } from 'lucide-react';
import ChartCard from '@/app/components/ChartCard';
import MetricCard from '@/app/components/MetricCard';
import { useStoreDashboard } from '@/hooks/useDashboard';

export default function StoreAnalyticsPage() {
    const { data: stats, isLoading, error, mutate } = useStoreDashboard();

    if (error && !stats) {
        return (
            <div className="flex items-center justify-center min-h-[50vh]">
                <div className="text-center p-8 bg-bg-surface border border-danger/20 rounded-2xl max-w-md">
                    <AlertTriangle className="w-12 h-12 text-danger mx-auto mb-4" />
                    <h3 className="text-lg font-bold text-text-primary mb-2">Connection Error</h3>
                    <p className="text-text-secondary text-sm mb-6">{error}</p>
                    <button onClick={() => mutate()} className="px-6 py-2.5 rounded-xl bg-brand-indigo text-white font-semibold">Retry</button>
                </div>
            </div>
        );
    }

    return (
        <div className="space-y-8">
            <div className="mb-8">
                <h2 className="text-3xl font-bold text-text-primary tracking-tight">Analytics</h2>
                <p className="text-text-secondary mt-1">Detailed performance metrics and trends.</p>
            </div>

            {/* Key Metrics */}
            <div className="grid gap-6 md:grid-cols-3">
                <MetricCard
                    title="Revenue Growth"
                    value={`${(stats?.revenue_growth ?? 0) > 0 ? '+' : ''}${stats?.revenue_growth ?? 0}%`}
                    trend={stats?.revenue_growth ?? 0}
                    trendLabel="vs last month"
                    icon={TrendingUp}
                    delay={0}
                    loading={isLoading}
                />
                <MetricCard
                    title="Avg Order Value"
                    value={`₹${(stats?.avg_order_value ?? 0).toFixed(2)}`}
                    trend={0}
                    trendLabel="per transaction"
                    icon={BarChart3}
                    delay={0.1}
                    loading={isLoading}
                />
            </div>

            {/* Charts Area */}
            <div className="grid gap-6 lg:grid-cols-2">
                {isLoading ? (
                    <>
                        <div className="h-[300px] bg-bg-surface border border-border-subtle rounded-2xl animate-pulse" />
                        <div className="h-[300px] bg-bg-surface border border-border-subtle rounded-2xl animate-pulse" />
                    </>
                ) : (
                    <>
                        <ChartCard
                            title="Revenue Trend"
                            subtitle="Daily revenue over the last 30 days"
                            data={stats?.revenue_trend || []}
                            color="#38BDF8"
                            growth={stats?.revenue_growth}
                            valuePrefix="₹"
                            delay={0.2}
                        />
                        <ChartCard
                            title="Order Volume"
                            subtitle="Daily order count over the last 30 days"
                            data={stats?.order_trend || []}
                            color="#6366F1"
                            growth={stats?.transactions_growth}
                            delay={0.3}
                        />
                    </>
                )}
            </div>

            <div className="p-6 bg-bg-surface border border-border-subtle rounded-2xl">
                <h3 className="text-lg font-bold text-text-primary mb-4">Performance Insights</h3>
                <p className="text-text-secondary text-sm">
                    {stats?.revenue_growth && stats.revenue_growth > 0
                        ? "Your store is growing! Revenue is up compared to last month. Keep up the great work with inventory management."
                        : "Revenue is currently stable. Consider running promotions to boost daily transaction volume."}
                </p>
            </div>
        </div>
    );
}
