'use client';

import { useState } from 'react';
import { useRouter } from 'next/navigation';
import Link from 'next/link';
import Image from 'next/image';
import { useQueryClient } from '@tanstack/react-query';
import { motion, AnimatePresence } from 'framer-motion';
import { Loader2, AlertCircle, Mail, Lock, Eye, EyeOff } from 'lucide-react';
import Cookies from 'js-cookie';
import api from '@/lib/axios';
import { jwtDecode } from 'jwt-decode';
import Logo from '@/app/components/Logo';
import ThemeToggle from '@/app/components/ThemeToggle';

export default function LoginPage() {
    const router = useRouter();
    const queryClient = useQueryClient();
    const [email, setEmail] = useState('');
    const [password, setPassword] = useState('');
    const [loading, setLoading] = useState(false);
    const [error, setError] = useState('');
    const [showPassword, setShowPassword] = useState(false);

    const handleLogin = async (e: React.FormEvent) => {
        e.preventDefault();
        setLoading(true);
        setError('');

        try {
            const response = await api.post('/auth/login', {
                email,
                password,
            });

            const { access_token } = response.data;

            if (!access_token) {
                setError('Server returned no token. Please contact support.');
                return;
            }

            Cookies.set('token', access_token, { expires: 7 });
            await queryClient.clear();

            const decoded: any = jwtDecode(access_token);
            const role = decoded.role;

            if (role === 'admin') {
                router.push('/admin');
            } else if (role === 'store') {
                router.push('/store');
            } else {
                setError('Access denied: Only admin and store owners can access the dashboard.');
                Cookies.remove('token');
            }
        } catch (err: any) {
            console.error('Login error:', err);
            const detail = err?.response?.data?.detail;
            if (typeof detail === 'string') {
                setError(detail);
            } else if (err?.response?.status === 401) {
                setError('Invalid email or password.');
            } else if (err?.response?.status === 403) {
                setError('Account is deactivated. Contact admin.');
            } else if (err?.code === 'ERR_NETWORK') {
                setError('Cannot connect to server. Is the backend running?');
            } else {
                setError('Login failed. Please try again.');
            }
        } finally {
            setLoading(false);
        }
    };

    return (
        <div className="min-h-screen flex bg-bg-deep text-text-primary">
            {/* ── Left: Brand Visuals (Hidden on Mobile) ── */}
            <div className="hidden lg:flex w-1/2 relative bg-bg-surface overflow-hidden items-center justify-center p-12">
                <div className="absolute inset-0 bg-gradient-to-br from-brand-indigo/30 to-bg-deep/50 z-10" />
                <div className="absolute top-0 left-0 w-full h-full bg-[url('/grid-pattern.svg')] opacity-10" />

                {/* Floating Composition */}
                <div className="relative z-20 w-full max-w-lg perspective-1000 text-center">
                    <motion.div
                        initial={{ opacity: 0, scale: 0.9 }}
                        animate={{ opacity: 1, scale: 1 }}
                        transition={{ duration: 0.8 }}
                        className="relative z-10"
                    >
                        <h1 className="text-5xl font-bold mb-6 leading-tight">
                            Manage your store. <br /> Control everything.
                        </h1>
                        <p className="text-text-secondary text-lg max-w-md mx-auto">
                            Real-time analytics, inventory management, and automated checkout oversight in one powerful dashboard.
                        </p>
                    </motion.div>
                </div>
            </div>

            {/* ── Right: Form ── */}
            <div className="w-full lg:w-1/2 flex flex-col justify-center p-6 sm:p-12 relative">
                <div className="absolute top-6 right-6">
                    <ThemeToggle />
                </div>

                <div className="max-w-md w-full mx-auto">
                    <div className="mb-10 text-center lg:text-left">
                        <Logo className="mb-8 justify-center lg:justify-start scale-125 lg:scale-100 origin-left" />
                        <h2 className="text-3xl font-bold tracking-tight mb-2">Welcome back</h2>
                        <p className="text-text-secondary">Please enter your details to sign in.</p>
                    </div>

                    <form onSubmit={handleLogin} className="space-y-6">
                        <AnimatePresence>
                            {error && (
                                <motion.div
                                    initial={{ opacity: 0, height: 0 }}
                                    animate={{ opacity: 1, height: 'auto' }}
                                    exit={{ opacity: 0, height: 0 }}
                                    className="p-4 rounded-xl bg-danger/10 border border-danger/20 text-danger text-sm font-medium flex items-center gap-2 overflow-hidden"
                                >
                                    <AlertCircle className="w-4 h-4 shrink-0" />
                                    {error}
                                </motion.div>
                            )}
                        </AnimatePresence>

                        <div className="space-y-4">
                            <div className="space-y-1.5">
                                <label className="text-xs font-semibold text-text-secondary uppercase tracking-wider ml-1">Work Email</label>
                                <div className="relative group">
                                    <Mail className="absolute left-3 top-3.5 w-5 h-5 text-text-muted group-focus-within:text-brand-indigo transition-colors" />
                                    <input
                                        type="email"
                                        value={email}
                                        onChange={(e) => setEmail(e.target.value)}
                                        className="w-full pl-10 pr-4 py-3 rounded-xl bg-bg-surface border border-border-subtle focus:border-brand-indigo focus:ring-1 focus:ring-brand-indigo outline-none transition-all placeholder:text-text-muted/50 text-text-primary"
                                        placeholder="name@company.com"
                                        required
                                    />
                                </div>
                            </div>

                            <div className="space-y-1.5">
                                <div className="flex justify-between items-center ml-1">
                                    <label className="text-xs font-semibold text-text-secondary uppercase tracking-wider">Password</label>
                                    <a href="#" className="text-xs text-brand-indigo hover:text-brand-indigo-light font-medium">Forgot password?</a>
                                </div>
                                <div className="relative group">
                                    <Lock className="absolute left-3 top-3.5 w-5 h-5 text-text-muted group-focus-within:text-brand-indigo transition-colors" />
                                    <input
                                        type={showPassword ? "text" : "password"}
                                        value={password}
                                        onChange={(e) => setPassword(e.target.value)}
                                        className="w-full pl-10 pr-12 py-3 rounded-xl bg-bg-surface border border-border-subtle focus:border-brand-indigo focus:ring-1 focus:ring-brand-indigo outline-none transition-all placeholder:text-text-muted/50 text-text-primary"
                                        placeholder="••••••••"
                                        required
                                    />
                                    <button
                                        type="button"
                                        onClick={() => setShowPassword(!showPassword)}
                                        className="absolute right-3 top-3.5 text-text-muted hover:text-text-primary transition-colors focus:outline-none"
                                    >
                                        {showPassword ? <EyeOff className="w-5 h-5" /> : <Eye className="w-5 h-5" />}
                                    </button>
                                </div>
                            </div>
                        </div>

                        <button
                            type="submit"
                            disabled={loading}
                            className="w-full py-3.5 rounded-xl bg-gradient-to-r from-brand-indigo to-brand-cyan hover:from-brand-indigo-light hover:to-brand-cyan-light text-white font-bold shadow-lg shadow-brand-indigo/25 hover:shadow-brand-indigo/40 transition-all flex items-center justify-center gap-2 disabled:opacity-50 disabled:cursor-not-allowed hover:scale-[1.01] active:scale-[0.99]"
                        >
                            {loading ? <Loader2 className="w-5 h-5 animate-spin" /> : 'Sign In'}
                        </button>
                    </form>

                    <p className="mt-8 text-center text-sm text-text-secondary">
                        Don't have an account?{' '}
                        <Link href="/register" className="text-brand-cyan font-semibold hover:underline">
                            Create Store Account
                        </Link>
                    </p>
                </div>
            </div>
        </div>
    );
}
