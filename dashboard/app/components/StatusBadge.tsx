'use client';

import { cn } from '@/lib/utils';

type BadgeVariant = 'active' | 'inactive' | 'pending' | 'approved' | 'rejected' | 'warning' | 'info';

interface StatusBadgeProps {
    variant: BadgeVariant;
    children: React.ReactNode;
    className?: string;
    dot?: boolean;
}

const variantStyles: Record<BadgeVariant, { bg: string; text: string; dot: string; border: string }> = {
    active:   { bg: 'bg-success/10', text: 'text-success', dot: 'bg-success', border: 'border-success/20' },
    approved: { bg: 'bg-success/10', text: 'text-success', dot: 'bg-success', border: 'border-success/20' },
    inactive: { bg: 'bg-danger/10',  text: 'text-danger',  dot: 'bg-danger',  border: 'border-danger/20' },
    rejected: { bg: 'bg-danger/10',  text: 'text-danger',  dot: 'bg-danger',  border: 'border-danger/20' },
    pending:  { bg: 'bg-warning/10', text: 'text-warning', dot: 'bg-warning', border: 'border-warning/20' },
    warning:  { bg: 'bg-warning/10', text: 'text-warning', dot: 'bg-warning', border: 'border-warning/20' },
    info:     { bg: 'bg-info/10',    text: 'text-info',    dot: 'bg-info',    border: 'border-info/20' },
};

export default function StatusBadge({ variant, children, className, dot = true }: StatusBadgeProps) {
    const style = variantStyles[variant] || variantStyles.info;

    return (
        <span
            className={cn(
                'inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full text-[11px] font-bold uppercase tracking-wide border',
                style.bg,
                style.text,
                style.border,
                className
            )}
        >
            {dot && (
                <span className={cn('w-1.5 h-1.5 rounded-full shrink-0', style.dot)} />
            )}
            {children}
        </span>
    );
}
