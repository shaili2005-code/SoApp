'use client';

import { cn } from '@/lib/utils';
import StatusBadge from './StatusBadge';

interface Column<T> {
    key: string;
    header: string;
    render?: (item: T) => React.ReactNode;
    className?: string;
}

interface DataTableProps<T> {
    columns: Column<T>[];
    data: T[];
    onRowClick?: (item: T) => void;
    emptyMessage?: string;
}

export default function DataTable<T extends Record<string, any>>({
    columns,
    data,
    onRowClick,
    emptyMessage = 'No data available',
}: DataTableProps<T>) {
    return (
        <div className="overflow-x-auto rounded-[var(--radius-card)] border border-border-default bg-bg-surface">
            <table className="w-full text-sm">
                <thead>
                    <tr className="border-b border-border-default">
                        {columns.map((col) => (
                            <th
                                key={col.key}
                                className={cn(
                                    'px-4 py-3.5 text-left text-xs font-semibold uppercase tracking-wider text-text-muted',
                                    col.className
                                )}
                            >
                                {col.header}
                            </th>
                        ))}
                    </tr>
                </thead>
                <tbody>
                    {data.length === 0 ? (
                        <tr>
                            <td
                                colSpan={columns.length}
                                className="px-4 py-12 text-center text-text-muted"
                            >
                                {emptyMessage}
                            </td>
                        </tr>
                    ) : (
                        data.map((item, idx) => (
                            <tr
                                key={idx}
                                onClick={() => onRowClick?.(item)}
                                className={cn(
                                    'border-b border-border-default/50 table-row-hover',
                                    onRowClick && 'cursor-pointer'
                                )}
                            >
                                {columns.map((col) => (
                                    <td key={col.key} className={cn('px-4 py-3.5', col.className)}>
                                        {col.render
                                            ? col.render(item)
                                            : (
                                                <span className="text-text-primary">
                                                    {String(item[col.key] ?? '')}
                                                </span>
                                            )}
                                    </td>
                                ))}
                            </tr>
                        ))
                    )}
                </tbody>
            </table>
        </div>
    );
}

export { StatusBadge };
