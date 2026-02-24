'use client';

import DashboardLayout from '@/app/components/DashboardLayout';

export default function AdminLayout({ children }: { children: React.ReactNode }) {
    return (
        <DashboardLayout role="admin" title="Admin Panel">
            {children}
        </DashboardLayout>
    );
}
