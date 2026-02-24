'use client';

import { motion } from 'framer-motion';
import { TrendingUp, TrendingDown, Activity } from 'lucide-react';
import { cn } from '@/lib/utils';

interface TrendPoint {
    date: string;
    value: number;
}

interface ChartCardProps {
    title: string;
    subtitle?: string;
    data: TrendPoint[];
    color?: string;
    growth?: number;
    valuePrefix?: string;
    delay?: number;
}

export default function ChartCard({
    title,
    subtitle,
    data,
    color = '#6366F1',
    growth,
    valuePrefix = '',
    delay = 0,
}: ChartCardProps) {
    const maxValue = Math.max(...data.map(d => d.value), 1);
    const total = data.reduce((sum, d) => sum + d.value, 0);
    const hasData = data.length > 0 && total > 0;

    if (!hasData) {
        return (
            <motion.div
                initial={{ opacity: 0, y: 12 }}
                animate={{ opacity: 1, y: 0 }}
                transition={{ delay, duration: 0.5, ease: [0.19, 1, 0.22, 1] }}
                className="h-full bg-bg-surface border border-border-subtle rounded-[var(--radius-xl)] flex flex-col items-center justify-center p-8 text-center shadow-sm"
            >
                <div className="w-14 h-14 rounded-2xl bg-bg-deep flex items-center justify-center mb-4">
                    <Activity className="w-7 h-7 text-text-muted" />
                </div>
                <h3 className="text-base font-bold text-text-primary">{title}</h3>
                <p className="text-sm text-text-secondary max-w-xs mt-1.5">No data available yet.</p>
            </motion.div>
        );
    }

    return (
        <motion.div
            initial={{ opacity: 0, y: 12 }}
            animate={{ opacity: 1, y: 0 }}
            transition={{ delay, duration: 0.5, ease: [0.19, 1, 0.22, 1] }}
            className="h-full bg-bg-surface border border-border-subtle rounded-[var(--radius-xl)] p-6 shadow-sm hover:shadow-md transition-shadow duration-300 flex flex-col"
        >
            {/* Header */}
            <div className="flex items-start justify-between mb-6">
                <div>
                    <h3 className="text-sm font-bold text-text-primary">{title}</h3>
                    {subtitle && <p className="text-xs text-text-muted mt-0.5">{subtitle}</p>}
                </div>
                {growth !== undefined && (
                    <span
                        className={cn(
                            'inline-flex items-center gap-1 text-xs font-bold px-2.5 py-1 rounded-full',
                            growth >= 0
                                ? 'bg-success/10 text-success'
                                : 'bg-danger/10 text-danger'
                        )}
                    >
                        {growth >= 0 ? <TrendingUp size={12} /> : <TrendingDown size={12} />}
                        {growth >= 0 ? '+' : ''}{growth}%
                    </span>
                )}
            </div>

            {/* Total */}
            <p className="text-2xl font-black text-text-primary tracking-tight mb-6">
                {valuePrefix}{total.toLocaleString()}
            </p>

            {/* Mini Bar Chart */}
            <div className="flex-1 flex items-end gap-[3px] min-h-[120px]">
                {data.map((point, i) => {
                    const height = Math.max((point.value / maxValue) * 100, 4);
                    return (
                        <motion.div
                            key={i}
                            className="flex-1 rounded-t-sm cursor-pointer group relative"
                            style={{ backgroundColor: color }}
                            initial={{ height: 0, opacity: 0 }}
                            animate={{ height: `${height}%`, opacity: 0.7 }}
                            whileHover={{ opacity: 1, scaleY: 1.05 }}
                            transition={{
                                height: { delay: delay + i * 0.02, duration: 0.6, ease: [0.19, 1, 0.22, 1] },
                                opacity: { delay: delay + i * 0.02, duration: 0.4 },
                            }}
                        >
                            {/* Tooltip */}
                            <div className="absolute -top-10 left-1/2 -translate-x-1/2 px-2 py-1 bg-bg-deep border border-border-subtle rounded-md text-[10px] text-text-primary font-bold opacity-0 group-hover:opacity-100 transition-opacity whitespace-nowrap pointer-events-none z-10 shadow-lg">
                                {valuePrefix}{point.value.toLocaleString()}
                            </div>
                        </motion.div>
                    );
                })}
            </div>

            {/* Date Range */}
            {data.length > 1 && (
                <div className="flex justify-between mt-3 px-1">
                    <span className="text-[10px] text-text-muted">
                        {new Date(data[0].date).toLocaleDateString('en-US', { month: 'short', day: 'numeric' })}
                    </span>
                    <span className="text-[10px] text-text-muted">
                        {new Date(data[data.length - 1].date).toLocaleDateString('en-US', { month: 'short', day: 'numeric' })}
                    </span>
                </div>
            )}
        </motion.div>
    );
}
