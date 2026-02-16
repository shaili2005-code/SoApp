'use client';

import { cn } from '@/lib/utils';

type BadgeVariant = 'approved' | 'pending' | 'rejected' | 'active' | 'inactive' | 'info';

interface StatusBadgeProps {
    variant: BadgeVariant;
    children: React.ReactNode;
    className?: string;
}

const variantStyles: Record<BadgeVariant, string> = {
    approved: 'bg-success/15 text-success border-success/20',
    active: 'bg-success/15 text-success border-success/20',
    pending: 'bg-warning/15 text-warning border-warning/20',
    rejected: 'bg-danger/15 text-danger border-danger/20',
    inactive: 'bg-text-muted/15 text-text-muted border-text-muted/20',
    info: 'bg-brand-cyan/15 text-brand-cyan border-brand-cyan/20',
};

export default function StatusBadge({ variant, children, className }: StatusBadgeProps) {
    return (
        <span
            className={cn(
                'inline-flex items-center px-2.5 py-0.5 rounded-[var(--radius-badge)] text-xs font-semibold border',
                variantStyles[variant],
                className
            )}
        >
            <span className={cn(
                'w-1.5 h-1.5 rounded-full mr-1.5',
                variant === 'approved' || variant === 'active' ? 'bg-success' :
                    variant === 'pending' ? 'bg-warning' :
                        variant === 'rejected' ? 'bg-danger' :
                            variant === 'info' ? 'bg-brand-cyan' :
                                'bg-text-muted'
            )} />
            {children}
        </span>
    );
}
