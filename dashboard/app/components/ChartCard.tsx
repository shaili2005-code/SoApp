'use client';

import { motion } from 'framer-motion';
import {
    AreaChart,
    Area,
    XAxis,
    YAxis,
    CartesianGrid,
    Tooltip,
    ResponsiveContainer,
} from 'recharts';
import { ArrowUpRight, ArrowDownRight, Minus } from 'lucide-react';
import type { TrendPoint } from '@/lib/api';

interface ChartCardProps {
    title: string;
    subtitle?: string;
    data: TrendPoint[];
    color?: string;
    growth?: number;
    valuePrefix?: string;
    delay?: number;
}

function formatValue(value: number, prefix?: string): string {
    if (prefix === '$') {
        return value >= 1000 ? `$${(value / 1000).toFixed(1)}k` : `$${value.toFixed(0)}`;
    }
    return value >= 1000 ? `${(value / 1000).toFixed(1)}k` : String(value);
}

export default function ChartCard({
    title,
    subtitle,
    data,
    color = '#38BDF8',
    growth,
    valuePrefix,
    delay = 0,
}: ChartCardProps) {
    const isPositive = growth !== undefined && growth > 0;
    const isNeutral = growth === 0 || growth === undefined;

    const hasData = data.some((d) => d.value > 0);

    return (
        <motion.div
            initial={{ opacity: 0, y: 16 }}
            animate={{ opacity: 1, y: 0 }}
            transition={{ delay, duration: 0.5, ease: [0.22, 0.61, 0.36, 1] }}
            className="motion-card p-6"
        >
            <div className="flex items-center justify-between mb-6">
                <div>
                    <h3 className="text-base font-semibold text-text-primary">{title}</h3>
                    {subtitle && (
                        <p className="text-xs text-text-secondary mt-0.5">{subtitle}</p>
                    )}
                </div>
                {growth !== undefined && (
                    <div
                        className={`flex items-center gap-1.5 text-xs font-medium px-2 py-1 rounded-full border ${isPositive
                            ? 'bg-success/10 text-success border-success/20'
                            : isNeutral
                                ? 'bg-text-muted/10 text-text-muted border-text-muted/20'
                                : 'bg-danger/10 text-danger border-danger/20'
                            }`}
                    >
                        {isPositive ? (
                            <ArrowUpRight size={14} />
                        ) : isNeutral ? (
                            <Minus size={14} />
                        ) : (
                            <ArrowDownRight size={14} />
                        )}
                        {growth > 0 ? '+' : ''}
                        {growth}%
                    </div>
                )}
            </div>

            {hasData ? (
                <div className="-mx-2" style={{ height: 180 }}>
                    <ResponsiveContainer width="100%" height="100%">
                        <AreaChart data={data} margin={{ top: 5, right: 5, bottom: 5, left: 5 }}>
                            <defs>
                                <linearGradient id={`grad-${color.replace('#', '')}`} x1="0" y1="0" x2="0" y2="1">
                                    <stop offset="0%" stopColor={color} stopOpacity={0.25} />
                                    <stop offset="100%" stopColor={color} stopOpacity={0} />
                                </linearGradient>
                            </defs>
                            <CartesianGrid
                                strokeDasharray="3 3"
                                stroke="var(--color-border-subtle, #2a2d3a)"
                                vertical={false}
                            />
                            <XAxis
                                dataKey="date"
                                tick={{ fontSize: 10, fill: 'var(--color-text-muted, #888)' }}
                                tickLine={false}
                                axisLine={false}
                                tickFormatter={(v: string) => {
                                    const d = new Date(v);
                                    return `${d.getDate()}/${d.getMonth() + 1}`;
                                }}
                                interval={6}
                            />
                            <YAxis
                                tick={{ fontSize: 10, fill: 'var(--color-text-muted, #888)' }}
                                tickLine={false}
                                axisLine={false}
                                tickFormatter={(v: number) => formatValue(v, valuePrefix)}
                                width={45}
                            />
                            <Tooltip
                                contentStyle={{
                                    background: 'var(--color-bg-surface, #1e1f2b)',
                                    border: '1px solid var(--color-border-subtle, #2a2d3a)',
                                    borderRadius: 12,
                                    fontSize: 12,
                                    boxShadow: '0 8px 32px rgba(0,0,0,0.4)',
                                }}
                                labelStyle={{ color: 'var(--color-text-secondary, #aaa)' }}
                                formatter={(value: number | undefined) => [
                                    `${valuePrefix || ''}${(value ?? 0).toLocaleString()}`,
                                    title,
                                ]}
                                labelFormatter={(label: any) => {
                                    const d = new Date(String(label));
                                    return d.toLocaleDateString('en-US', {
                                        month: 'short',
                                        day: 'numeric',
                                    });
                                }}
                            />
                            <Area
                                type="monotone"
                                dataKey="value"
                                stroke={color}
                                strokeWidth={2}
                                fill={`url(#grad-${color.replace('#', '')})`}
                                animationDuration={1200}
                                animationEasing="ease-out"
                            />
                        </AreaChart>
                    </ResponsiveContainer>
                </div>
            ) : (
                <div className="flex items-center justify-center h-[180px] text-text-muted text-sm">
                    No data yet for this period.
                </div>
            )}
        </motion.div>
    );
}
