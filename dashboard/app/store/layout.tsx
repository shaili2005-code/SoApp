'use client';

import { useEffect, useState } from 'react';
import { useRouter } from 'next/navigation';
import Cookies from 'js-cookie';
import { jwtDecode } from 'jwt-decode';
import DashboardLayout from '@/app/components/DashboardLayout';
import { getStoreProfile, type StoreProfile } from '@/lib/api';
import { Store, Clock, AlertCircle, CheckCircle2, LogOut, Loader2 } from 'lucide-react';
import Link from 'next/link';
import { motion } from 'framer-motion';

interface JwtPayload {
    sub: string;
    role?: string;
    email?: string;
    exp: number;
}

export default function StoreLayout({ children }: { children: React.ReactNode }) {
    const router = useRouter();
    const [authorized, setAuthorized] = useState(false);
    const [storeProfile, setStoreProfile] = useState<StoreProfile | null>(null);
    const [loading, setLoading] = useState(true);
    const [fetchError, setFetchError] = useState<string | null>(null);

    useEffect(() => {
        const checkAuth = async () => {
            const token = Cookies.get('token');
            if (!token) {
                router.replace('/login');
                return;
            }

            try {
                const decoded = jwtDecode<JwtPayload>(token);
                if (decoded.role !== 'store') {
                    router.replace('/login');
                    return;
                }
                if (decoded.exp * 1000 < Date.now()) {
                    Cookies.remove('token');
                    router.replace('/login');
                    return;
                }

                // Token is valid, now check store status
                try {
                    const profile = await getStoreProfile();
                    setStoreProfile(profile);
                    setAuthorized(true);
                } catch (err: any) {
                    console.error('Failed to fetch store profile', err);
                    setFetchError(err.message || 'Failed to load store profile');
                }
            } catch {
                Cookies.remove('token');
                router.replace('/login');
            } finally {
                setLoading(false);
            }
        };

        checkAuth();
    }, [router]);

    if (loading) {
        return (
            <div className="min-h-screen bg-bg-deep flex items-center justify-center">
                <div className="w-8 h-8 border-2 border-brand-cyan border-t-transparent rounded-full animate-spin" />
            </div>
        );
    }

    if (fetchError) {
        return (
            <div className="min-h-screen bg-bg-deep flex items-center justify-center p-4">
                <div className="bg-bg-surface border border-danger/30 rounded-2xl p-8 max-w-md text-center">
                    <AlertCircle className="w-12 h-12 text-danger mx-auto mb-4" />
                    <h2 className="text-xl font-bold text-text-primary mb-2">Something went wrong</h2>
                    <p className="text-text-secondary mb-6">{fetchError}</p>
                    <button
                        onClick={() => window.location.reload()}
                        className="px-6 py-2 rounded-xl bg-bg-surface-hover border border-border-subtle hover:bg-white/5 transition-colors text-text-primary"
                    >
                        Try Again
                    </button>
                    <button
                        onClick={() => { Cookies.remove('token'); router.replace('/login'); }}
                        className="block w-full mt-4 text-sm text-text-muted hover:text-text-primary"
                    >
                        Sign Out
                    </button>
                </div>
            </div>
        );
    }

    if (!authorized || !storeProfile) {
        // Fallback for auth failure that didn't redirect yet (rare)
        return null;
    }

    // ─── Status Checks ───

    if (storeProfile.status === 'pending') {
        return (
            <div className="min-h-screen bg-bg-deep flex items-center justify-center p-4">
                <motion.div
                    initial={{ opacity: 0, scale: 0.95 }}
                    animate={{ opacity: 1, scale: 1 }}
                    className="max-w-md w-full bg-bg-surface border border-border-highlight rounded-3xl p-8 shadow-2xl text-center relative overflow-hidden"
                >
                    <div className="absolute top-0 left-0 w-full h-1 bg-gradient-to-r from-brand-indigo via-brand-cyan to-brand-indigo" />

                    <div className="w-20 h-20 rounded-full bg-brand-indigo/10 flex items-center justify-center mx-auto mb-6 ring-1 ring-brand-indigo/20">
                        <Clock className="w-10 h-10 text-brand-indigo" />
                    </div>

                    <h1 className="text-2xl font-bold text-text-primary mb-2">Verification in Progress</h1>
                    <p className="text-text-secondary text-sm leading-relaxed mb-8">
                        Thank you for registering <strong>{storeProfile.name}</strong>. Your dashboard is currently being prepared while our compliance team verifies your business details.
                    </p>

                    <div className="bg-bg-deep/50 rounded-xl p-4 mb-8 border border-border-subtle text-left">
                        <div className="flex items-center gap-3 mb-3">
                            <CheckCircle2 className="w-5 h-5 text-success" />
                            <div>
                                <p className="text-sm font-semibold text-text-primary">Account Registration</p>
                                <p className="text-xs text-text-muted">Completed</p>
                            </div>
                        </div>
                        <div className="flex items-center gap-3 mb-3">
                            <div className="w-5 h-5 rounded-full border-2 border-brand-cyan/30 border-t-brand-cyan animate-spin" />
                            <div>
                                <p className="text-sm font-semibold text-text-primary">Business Verification</p>
                                <p className="text-xs text-brand-cyan">In Progress</p>
                            </div>
                        </div>
                        <div className="flex items-center gap-3">
                            <div className="w-5 h-5 rounded-full border-2 border-border-subtle" />
                            <div>
                                <p className="text-sm font-semibold text-text-muted">Dashboard Activation</p>
                                <p className="text-xs text-text-muted">Pending</p>
                            </div>
                        </div>
                    </div>

                    <div className="flex flex-col gap-3">
                        <button
                            onClick={() => window.location.reload()}
                            className="w-full py-3 rounded-xl bg-bg-surface-hover hover:bg-white/5 border border-border-subtle text-text-primary font-semibold transition-all text-sm"
                        >
                            Check Status
                        </button>
                        <button
                            onClick={() => { Cookies.remove('token'); router.replace('/login'); }}
                            className="w-full py-3 rounded-xl text-text-muted hover:text-text-primary transition-all text-sm flex items-center justify-center gap-2"
                        >
                            <LogOut size={16} /> Sign Out
                        </button>
                    </div>
                </motion.div>
            </div>
        );
    }

    if (storeProfile.status === 'rejected') {
        return (
            <div className="min-h-screen bg-bg-deep flex items-center justify-center p-4">
                <div className="max-w-md w-full bg-bg-surface border border-danger/30 rounded-3xl p-8 shadow-2xl text-center">
                    <div className="w-20 h-20 rounded-full bg-danger/10 flex items-center justify-center mx-auto mb-6 ring-1 ring-danger/20">
                        <AlertCircle className="w-10 h-10 text-danger" />
                    </div>
                    <h1 className="text-2xl font-bold text-text-primary mb-2">Application Update</h1>
                    <p className="text-text-secondary text-sm leading-relaxed mb-6">
                        We were unable to verify your store details for <strong>{storeProfile.name}</strong> at this time.
                    </p>
                    <p className="text-xs text-text-muted mb-8 bg-bg-deep/50 p-4 rounded-xl border border-border-subtle">
                        Common reasons include: incomplete address, mismatched business documents, or unable to verify owner identity.
                    </p>

                    <div className="flex flex-col gap-3">
                        <a
                            href="mailto:support@soapp.com"
                            className="w-full py-3 rounded-xl bg-bg-surface-hover border border-border-subtle text-text-primary font-semibold hover:bg-white/5 transition-all text-sm block"
                        >
                            Contact Support
                        </a>
                        <button
                            onClick={() => { Cookies.remove('token'); router.replace('/login'); }}
                            className="w-full py-3 rounded-xl bg-danger text-white font-bold shadow-lg shadow-danger/20 hover:scale-[1.02] transition-all"
                        >
                            Sign Out
                        </button>
                    </div>
                </div>
            </div>
        );
    }

    return (
        <DashboardLayout role="store" title="Store Dashboard">
            {children}
        </DashboardLayout>
    );
}
