'use client';

import { cn } from '@/lib/utils';

interface SkeletonProps {
    className?: string;
    style?: React.CSSProperties;
}

export function Skeleton({ className, style }: SkeletonProps) {
    return (
        <div
            className={cn(
                'bg-bg-surface-hover rounded-[var(--radius-card)] skeleton-pulse',
                className
            )}
            style={style}
        />
    );
}

export function MetricCardSkeleton() {
    return (
        <div className="bg-bg-surface border border-border-default rounded-[var(--radius-card)] p-6">
            <div className="flex items-start justify-between mb-4">
                <Skeleton className="h-4 w-24 rounded-lg" />
                <Skeleton className="h-10 w-10 rounded-xl" />
            </div>
            <Skeleton className="h-8 w-32 rounded-lg mb-2" />
            <Skeleton className="h-3 w-20 rounded-lg" />
        </div>
    );
}

export function TableRowSkeleton({ columns = 5 }: { columns?: number }) {
    return (
        <tr className="border-b border-border-default">
            {Array.from({ length: columns }).map((_, i) => (
                <td key={i} className="px-4 py-4">
                    <Skeleton className={cn('h-4 rounded-lg', i === 0 ? 'w-32' : 'w-20')} />
                </td>
            ))}
        </tr>
    );
}

export function ChartSkeleton() {
    return (
        <div className="bg-bg-surface border border-border-default rounded-[var(--radius-card)] p-6">
            <Skeleton className="h-5 w-40 rounded-lg mb-6" />
            <div className="flex items-end gap-2 h-48">
                {Array.from({ length: 12 }).map((_, i) => (
                    <Skeleton
                        key={i}
                        className="flex-1 rounded-t-md"
                        style={{ height: `${30 + Math.random() * 60}%` } as React.CSSProperties}
                    />
                ))}
            </div>
        </div>
    );
}
