'use client';

import { useAuth } from '@/hooks/useAuth';
import { useRouter } from 'next/navigation';
import { useEffect } from 'react';
import { Loader2, Store as StoreIcon } from 'lucide-react';
import Cookies from 'js-cookie';

export default function StoreLayout({
    children,
}: {
    children: React.ReactNode;
}) {
    const router = useRouter();
    const { user, isLoading, error } = useAuth('store');

    useEffect(() => {
        if (!isLoading) {
            if (error || !user) {
                router.push('/login');
            } else if (user.role !== 'store') {
                // Enforce strict role check
                router.push('/login?error=access_denied');
            }
        }
    }, [user, isLoading, error, router]);

    if (isLoading) {
        return (
            <div className="flex h-screen items-center justify-center bg-gray-50">
                <Loader2 className="h-8 w-8 animate-spin text-indigo-600" />
            </div>
        );
    }

    if (!user || user.role !== 'store') {
        return null; // Don't render content while redirecting
    }

    return (
        <div className="min-h-screen bg-gray-50 flex flex-col">
            <header className="bg-white border-b border-gray-200 px-6 py-4 flex items-center justify-between">
                <div className="flex items-center gap-2">
                    <div className="p-2 bg-indigo-100 rounded-lg">
                        <StoreIcon className="w-6 h-6 text-indigo-600" />
                    </div>
                    <h1 className="text-xl font-bold text-gray-900">Store Dashboard</h1>
                </div>
                <div className="flex items-center gap-4">
                    <span className="text-sm font-medium text-gray-600">{user.email}</span>
                    <button
                        onClick={() => {
                            Cookies.remove('token');
                            router.push('/login');
                        }}
                        className="text-sm text-red-600 hover:text-red-700 font-medium"
                    >
                        Sign Out
                    </button>
                </div>
            </header>
            <main className="flex-1 p-6">
                {children}
            </main>
        </div>
    );
}
