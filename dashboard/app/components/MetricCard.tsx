'use client';

import { motion } from 'framer-motion';
import { ArrowUpRight, ArrowDownRight, Minus } from 'lucide-react';

interface MetricCardProps {
    title: string;
    value: string;
    trend?: number;
    trendLabel?: string;
    icon?: React.ElementType;
    delay?: number;
    loading?: boolean;
}

export default function MetricCard({ title, value, trend, trendLabel, icon: Icon, delay = 0, loading = false }: MetricCardProps) {
    const isPositive = trend !== undefined && trend > 0;
    const isNeutral = trend === 0 || trend === undefined;

    if (loading) {
        return (
            <div className="motion-card relative animate-pulse">
                <div className="flex justify-between items-start mb-4">
                    <div className="p-3 rounded-xl bg-bg-base border border-border-subtle w-11 h-11" />
                    <div className="w-16 h-6 rounded-full bg-bg-surface-hover" />
                </div>
                <div className="space-y-2">
                    <div className="w-24 h-4 rounded bg-bg-surface-hover" />
                    <div className="w-20 h-8 rounded bg-bg-surface-hover" />
                    <div className="w-32 h-3 rounded bg-bg-surface-hover mt-2" />
                </div>
            </div>
        );
    }

    return (
        <motion.div
            initial={{ opacity: 0, y: 20 }}
            animate={{ opacity: 1, y: 0 }}
            transition={{ duration: 0.5, delay, ease: [0.19, 1, 0.22, 1] }}
            className="motion-card relative group"
        >
            <div className="flex justify-between items-start mb-4">
                <div className="p-3 rounded-xl bg-bg-base border border-border-subtle text-text-secondary group-hover:text-brand-cyan group-hover:border-brand-cyan/20 transition-colors duration-300">
                    {Icon && <Icon size={20} />}
                </div>
                {trend !== undefined && (
                    <div className={`flex items-center gap-1 text-xs font-semibold px-2.5 py-1 rounded-full border ${isPositive
                        ? 'bg-success/10 text-success border-success/20'
                        : isNeutral
                            ? 'bg-text-muted/10 text-text-muted border-text-muted/20'
                            : 'bg-danger/10 text-danger border-danger/20'
                        }`}>
                        {isPositive ? <ArrowUpRight size={12} /> : isNeutral ? <Minus size={12} /> : <ArrowDownRight size={12} />}
                        <span>{Math.abs(trend)}%</span>
                    </div>
                )}
            </div>

            <div className="space-y-1">
                <h3 className="text-sm font-medium text-text-secondary">{title}</h3>
                <div className="text-3xl font-bold tracking-tight text-text-primary group-hover:text-gradient-cinematic transition-all duration-300">
                    {value}
                </div>
                {trendLabel && (
                    <p className="text-xs text-text-muted mt-2">
                        <span className={isPositive ? 'text-success' : 'text-text-muted'}>
                            {trend !== undefined && trend > 0 ? '+' : ''}{trend}%
                        </span>{' '}
                        {trendLabel}
                    </p>
                )}
            </div>

            {/* Decorative Glow */}
            <div className="absolute top-0 right-0 w-32 h-32 bg-brand-cyan/5 blur-3xl rounded-full opacity-0 group-hover:opacity-100 transition-opacity duration-500 pointer-events-none" />
        </motion.div>
    );
}
