'use client';

import { BarChart3, TrendingUp, AlertTriangle, Users } from 'lucide-react';
import ChartCard from '@/app/components/ChartCard';
import MetricCard from '@/app/components/MetricCard';
import { useAdminDashboard } from '@/hooks/useDashboard';

export default function AdminAnalyticsPage() {
    const { data: stats, isLoading, error, mutate } = useAdminDashboard();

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

    const revenueGrowth = stats?.revenue.growth ?? 0;
    const usersGrowth = stats?.users.growth ?? 0;

    return (
        <div className="space-y-8">
            <div className="mb-8">
                <h2 className="text-3xl font-bold text-text-primary tracking-tight">Platform Analytics</h2>
                <p className="text-text-secondary mt-1">Global performance metrics and growth trends.</p>
            </div>

            {/* Key Metrics */}
            <div className="grid gap-6 md:grid-cols-3">
                <MetricCard
                    title="Platform Revenue Growth"
                    value={`${revenueGrowth > 0 ? '+' : ''}${revenueGrowth}%`}
                    trend={revenueGrowth}
                    trendLabel="vs last month"
                    icon={TrendingUp}
                    delay={0}
                    loading={isLoading}
                />
                <MetricCard
                    title="User Acquisition"
                    value={`${usersGrowth > 0 ? '+' : ''}${usersGrowth}%`}
                    trend={usersGrowth}
                    trendLabel="new users vs last month"
                    icon={Users}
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
                            subtitle="Total platform revenue (30 days)"
                            data={stats?.revenue_trend || []}
                            color="#22C55E"
                            growth={revenueGrowth}
                            valuePrefix="₹"
                            delay={0.2}
                        />
                        <ChartCard
                            title="User Growth"
                            subtitle="New user registrations (30 days)"
                            data={stats?.user_growth_trend || []}
                            color="#6366F1"
                            growth={usersGrowth}
                            delay={0.3}
                        />
                    </>
                )}
            </div>

            <div className="p-6 bg-bg-surface border border-border-subtle rounded-2xl">
                <h3 className="text-lg font-bold text-text-primary mb-4">Platform Health</h3>
                <p className="text-text-secondary text-sm">
                    {stats?.stores.pending && stats.stores.pending > 0
                        ? `${stats.stores.pending} stores are awaiting approval. Reviewing them promptly can increase platform revenue.`
                        : "All store applications have been reviewed. Focus on user acquisition campaigns."}
                </p>
            </div>
        </div>
    );
}
