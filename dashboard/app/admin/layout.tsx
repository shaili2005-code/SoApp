'use client';

import { useEffect, useState } from 'react';
import { useRouter } from 'next/navigation';
import Cookies from 'js-cookie';
import { jwtDecode } from 'jwt-decode';
import DashboardLayout from '@/app/components/DashboardLayout';

interface JwtPayload {
    sub: string;
    role?: string;
    email?: string;
    exp: number;
}

export default function AdminLayout({ children }: { children: React.ReactNode }) {
    const router = useRouter();
    const [authorized, setAuthorized] = useState(false);

    useEffect(() => {
        const token = Cookies.get('token');
        if (!token) {
            router.replace('/login');
            return;
        }
        try {
            const decoded = jwtDecode<JwtPayload>(token);
            if (decoded.role !== 'admin') {
                router.replace('/login');
                return;
            }
            // Check expiry
            if (decoded.exp * 1000 < Date.now()) {
                Cookies.remove('token');
                router.replace('/login');
                return;
            }
            setAuthorized(true);
        } catch {
            Cookies.remove('token');
            router.replace('/login');
        }
    }, [router]);

    if (!authorized) {
        return (
            <div className="min-h-screen bg-bg-deep flex items-center justify-center">
                <div className="w-8 h-8 border-2 border-brand-cyan border-t-transparent rounded-full animate-spin" />
            </div>
        );
    }

    return (
        <DashboardLayout role="admin" title="Admin Panel">
            {children}
        </DashboardLayout>
    );
}
