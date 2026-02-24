'use client';

import { motion } from 'framer-motion';
import { TrendingUp, TrendingDown } from 'lucide-react';
import { cn } from '@/lib/utils';

interface MetricCardProps {
    title: string;
    value: string;
    trend?: number;
    trendLabel?: string;
    icon?: React.ElementType;
    delay?: number;
    loading?: boolean;
}

export default function MetricCard({
    title,
    value,
    trend,
    trendLabel,
    icon: Icon,
    delay = 0,
    loading = false,
}: MetricCardProps) {
    if (loading) {
        return (
            <div className="bg-bg-surface border border-border-subtle rounded-[var(--radius-xl)] p-6 shadow-sm">
                <div className="flex items-center justify-between mb-4">
                    <div className="h-3 w-24 rounded-full shimmer" />
                    <div className="w-10 h-10 rounded-xl shimmer" />
                </div>
                <div className="h-8 w-20 rounded-lg shimmer mb-2" />
                <div className="h-3 w-32 rounded-full shimmer" />
            </div>
        );
    }

    const isPositive = trend !== undefined && trend >= 0;
    const isNeutral = trend === undefined || trend === 0;

    return (
        <motion.div
            initial={{ opacity: 0, y: 16 }}
            animate={{ opacity: 1, y: 0 }}
            transition={{
                duration: 0.5,
                delay,
                ease: [0.19, 1, 0.22, 1],
            }}
            whileHover={{ y: -2, transition: { duration: 0.2 } }}
            className="group relative bg-bg-surface border border-border-subtle rounded-[var(--radius-xl)] p-6 shadow-sm hover:shadow-md hover:border-border-highlight transition-all duration-300 overflow-hidden"
        >
            {/* Subtle gradient accent on hover */}
            <div className="absolute inset-0 bg-gradient-to-br from-brand-indigo/[0.02] to-brand-cyan/[0.02] opacity-0 group-hover:opacity-100 transition-opacity duration-500" />

            <div className="relative z-10">
                {/* Header */}
                <div className="flex items-center justify-between mb-4">
                    <span className="text-xs font-semibold text-text-muted uppercase tracking-wider">
                        {title}
                    </span>
                    {Icon && (
                        <div className="w-10 h-10 rounded-xl bg-gradient-to-br from-brand-indigo/10 to-brand-cyan/10 border border-brand-indigo/10 flex items-center justify-center group-hover:from-brand-indigo/15 group-hover:to-brand-cyan/15 transition-all duration-300">
                            <Icon size={18} className="text-brand-indigo" />
                        </div>
                    )}
                </div>

                {/* Value */}
                <motion.p
                    className="text-3xl font-black text-text-primary tracking-tight mb-1"
                    initial={{ opacity: 0, scale: 0.9 }}
                    animate={{ opacity: 1, scale: 1 }}
                    transition={{ delay: delay + 0.15, duration: 0.4, ease: [0.19, 1, 0.22, 1] }}
                >
                    {value}
                </motion.p>

                {/* Trend */}
                {trend !== undefined && (
                    <div className="flex items-center gap-2 mt-2">
                        <span
                            className={cn(
                                'inline-flex items-center gap-1 text-xs font-bold px-2 py-0.5 rounded-full',
                                isNeutral
                                    ? 'bg-text-muted/10 text-text-muted'
                                    : isPositive
                                        ? 'bg-success/10 text-success'
                                        : 'bg-danger/10 text-danger'
                            )}
                        >
                            {!isNeutral && (
                                isPositive
                                    ? <TrendingUp size={12} />
                                    : <TrendingDown size={12} />
                            )}
                            {isPositive && trend > 0 ? '+' : ''}{trend}%
                        </span>
                        {trendLabel && (
                            <span className="text-[11px] text-text-muted">{trendLabel}</span>
                        )}
                    </div>
                )}
            </div>

            {/* Bottom accent line */}
            <div className="absolute bottom-0 left-0 right-0 h-[2px] bg-gradient-to-r from-brand-indigo to-brand-cyan opacity-0 group-hover:opacity-100 transition-opacity duration-500" />
        </motion.div>
    );
}
