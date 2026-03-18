'use client';

import { useState } from 'react';
import { useRouter } from 'next/navigation';
import Link from 'next/link';
import Image from 'next/image';
import { useQueryClient } from '@tanstack/react-query';
import { motion, AnimatePresence } from 'framer-motion';
import { Loader2, ArrowLeft, Store, User, Mail, Lock, Phone, AlertCircle, Eye, EyeOff } from 'lucide-react';
import Cookies from 'js-cookie';
import api from '@/lib/axios';
import Logo from '@/app/components/Logo';
import ThemeToggle from '@/app/components/ThemeToggle';

export default function RegisterPage() {
    const router = useRouter();
    const queryClient = useQueryClient();
    const [formData, setFormData] = useState({
        email: '',
        password: '',
        full_name: '',
        store_name: '',
        store_city: '',
        store_state: '',
        store_address: '',
        phone: ''
    });
    const [loading, setLoading] = useState(false);
    const [error, setError] = useState('');
    const [showPassword, setShowPassword] = useState(false);

    const handleSubmit = async (e: React.FormEvent) => {
        e.preventDefault();
        setLoading(true);
        setError('');

        try {
            // Sanitize payload: convert empty strings to undefined/null to avoid unique constraint violations
            const payload = {
                ...formData,
                phone: formData.phone || undefined,
                role: 'store',
                store_category: 'retail'
            };

            const response = await api.post('/auth/register', payload);

            if (response.data.access_token) {
                Cookies.set('token', response.data.access_token, { expires: 7 });
                await queryClient.clear();
                router.push('/store');
            } else {
                router.push('/login?registered=true');
            }
        } catch (err: any) {
            console.error(err);
            const detail = err?.response?.data?.detail;
            if (Array.isArray(detail)) {
                // Handle FastAPI validation error array
                setError(detail[0]?.msg || 'Validation error. Please check your inputs.');
            } else if (typeof detail === 'string') {
                // Handle manual HTTPException string messages
                setError(detail);
            } else {
                setError('Registration failed. Please try again.');
            }
        } finally {
            setLoading(false);
        }
    };

    return (
        <div className="min-h-screen flex bg-bg-deep text-text-primary">
            {/* ── Left: Brand Visuals (Hidden on Mobile) ── */}
            <div className="hidden lg:flex w-1/2 relative bg-bg-surface overflow-hidden items-center justify-center p-12">
                <div className="absolute inset-0 bg-gradient-to-br from-brand-indigo/20 to-bg-deep/50 z-10" />
                <div className="absolute top-0 left-0 w-full h-full bg-[url('/grid-pattern.svg')] opacity-10" />

                {/* Floating Elements Composition */}
                <div className="relative z-20 w-full max-w-lg perspective-1000">
                    <motion.div
                        initial={{ opacity: 0, y: 20 }}
                        animate={{ opacity: 1, y: 0 }}
                        transition={{ duration: 0.8, ease: "easeOut" }}
                        className="bg-bg-deep/80 backdrop-blur-xl border border-border-highlight rounded-3xl p-6 shadow-2xl relative overflow-hidden h-[400px] w-full"
                    >
                        <div className="absolute inset-0 z-0">
                            <Image
                                src="/customer_journey_exit.png"
                                alt="Store Interior"
                                fill
                                className="object-cover opacity-80"
                            />
                            <div className="absolute inset-0 bg-gradient-to-t from-bg-deep via-transparent to-transparent opacity-90" />
                        </div>

                        <div className="relative z-10 flex flex-col h-full justify-between">
                            {/* Window chrome */}
                            <div className="flex items-center gap-3 border-b border-white/10 pb-4">
                                <div className="w-3 h-3 rounded-full bg-danger/80" />
                                <div className="w-3 h-3 rounded-full bg-warning/80" />
                                <div className="w-3 h-3 rounded-full bg-success/80" />
                            </div>

                            {/* Floating Quote/Badge */}
                            <div className="bg-bg-surface/90 backdrop-blur-md p-4 rounded-2xl border border-white/10 shadow-lg self-start max-w-xs transform translate-y-4">
                                <div className="flex items-center gap-2 mb-2">
                                    <div className="w-2 h-2 rounded-full bg-success animate-pulse" />
                                    <span className="text-xs font-bold text-success uppercase">Live Store</span>
                                </div>
                                <p className="text-sm font-medium text-text-primary">"Setup took less than 2 hours. We were selling same-day."</p>
                            </div>
                        </div>
                    </motion.div>

                    {/* Floating Badge */}
                    <motion.div
                        initial={{ opacity: 0, x: 20 }}
                        animate={{ opacity: 1, x: 0 }}
                        transition={{ delay: 0.4, duration: 0.8 }}
                        className="absolute -bottom-6 -right-6 bg-brand-cyan text-white px-6 py-3 rounded-full shadow-lg shadow-brand-cyan/30 flex items-center gap-2 font-bold"
                    >
                        <Store className="w-5 h-5" />
                        <span>Start Selling Today</span>
                    </motion.div>
                </div>

                <div className="absolute bottom-12 left-12 z-20">
                    <p className="text-2xl font-bold tracking-tight mb-2">"The future of retail is invisible."</p>
                    <p className="text-text-secondary">Join 500+ stores using SoApp.</p>
                </div>
            </div>

            {/* ── Right: Form ── */}
            <div className="w-full lg:w-1/2 flex flex-col justify-center p-6 md:p-12 lg:p-24 relative">
                <div className="absolute top-6 right-6">
                    <ThemeToggle />
                </div>

                <div className="max-w-md w-full mx-auto">
                    <Link href="/" className="inline-flex items-center text-text-secondary hover:text-text-primary mb-8 transition-colors text-sm font-medium">
                        <ArrowLeft className="w-4 h-4 mr-2" /> Back to Home
                    </Link>

                    <div className="mb-10">
                        <Logo className="mb-6" />
                        <h1 className="text-3xl font-bold tracking-tight mb-2">Create Store Account</h1>
                        <p className="text-text-secondary">Get started with your first cashierless store.</p>
                    </div>

                    <form onSubmit={handleSubmit} className="space-y-5">
                        {error && (
                            <div className="p-4 rounded-xl bg-danger/10 border border-danger/20 text-danger text-sm font-medium flex items-center gap-2">
                                <AlertCircle size={16} /> {error}
                            </div>
                        )}

                        <div className="space-y-4">
                            <div className="grid grid-cols-2 gap-4">
                                <div className="space-y-1.5">
                                    <label className="text-xs font-semibold text-text-secondary uppercase tracking-wider ml-1">Store Name</label>
                                    <div className="relative group">
                                        <Store className="absolute left-3 top-3 w-5 h-5 text-text-muted group-focus-within:text-brand-indigo transition-colors" />
                                        <input
                                            type="text"
                                            required
                                            className="w-full pl-10 pr-4 py-3 rounded-xl bg-bg-surface border border-border-subtle focus:border-brand-indigo focus:ring-1 focus:ring-brand-indigo outline-none transition-all placeholder:text-text-muted/50"
                                            placeholder="Shubham General Store"
                                            onChange={e => setFormData({ ...formData, store_name: e.target.value })}
                                        />
                                    </div>
                                </div>
                                <div className="space-y-1.5">
                                    <label className="text-xs font-semibold text-text-secondary uppercase tracking-wider ml-1">Owner Name</label>
                                    <div className="relative group">
                                        <User className="absolute left-3 top-3 w-5 h-5 text-text-muted group-focus-within:text-brand-indigo transition-colors" />
                                        <input
                                            type="text"
                                            required
                                            className="w-full pl-10 pr-4 py-3 rounded-xl bg-bg-surface border border-border-subtle focus:border-brand-indigo focus:ring-1 focus:ring-brand-indigo outline-none transition-all placeholder:text-text-muted/50"
                                            placeholder="Rahul Sharma"
                                            onChange={e => setFormData({ ...formData, full_name: e.target.value })}
                                        />
                                    </div>
                                </div>
                            </div>

                            <div className="space-y-1.5">
                                <label className="text-xs font-semibold text-text-secondary uppercase tracking-wider ml-1">Work Email</label>
                                <div className="relative group">
                                    <Mail className="absolute left-3 top-3 w-5 h-5 text-text-muted group-focus-within:text-brand-indigo transition-colors" />
                                    <input
                                        type="email"
                                        required
                                        className="w-full pl-10 pr-4 py-3 rounded-xl bg-bg-surface border border-border-subtle focus:border-brand-indigo focus:ring-1 focus:ring-brand-indigo outline-none transition-all placeholder:text-text-muted/50"
                                        placeholder="rahul@business.com"
                                        onChange={e => setFormData({ ...formData, email: e.target.value })}
                                    />
                                </div>
                            </div>

                            <div className="space-y-1.5">
                                <label className="text-xs font-semibold text-text-secondary uppercase tracking-wider ml-1">Phone Number</label>
                                <div className="relative group">
                                    <Phone className="absolute left-3 top-3 w-5 h-5 text-text-muted group-focus-within:text-brand-indigo transition-colors" />
                                    <input
                                        type="tel"
                                        className="w-full pl-10 pr-4 py-3 rounded-xl bg-bg-surface border border-border-subtle focus:border-brand-indigo focus:ring-1 focus:ring-brand-indigo outline-none transition-all placeholder:text-text-muted/50"
                                        placeholder="+91 98765 43210"
                                        onChange={e => setFormData({ ...formData, phone: e.target.value })}
                                    />
                                </div>
                            </div>

                            <div className="space-y-1.5">
                                <label className="text-xs font-semibold text-text-secondary uppercase tracking-wider ml-1">Store Address</label>
                                <div className="relative group">
                                    <div className="absolute left-3 top-3 w-5 h-5 text-text-muted flex items-center justify-center">
                                        <span className="text-xs font-bold">📍</span>
                                    </div>
                                    <input
                                        type="text"
                                        required
                                        className="w-full pl-10 pr-4 py-3 rounded-xl bg-bg-surface border border-border-subtle focus:border-brand-indigo focus:ring-1 focus:ring-brand-indigo outline-none transition-all placeholder:text-text-muted/50"
                                        placeholder="Shop No. 12, MG Road, Indiranagar"
                                        onChange={e => setFormData({ ...formData, store_address: e.target.value })}
                                    />
                                </div>
                            </div>

                            <div className="grid grid-cols-2 gap-4">
                                <div className="space-y-1.5">
                                    <label className="text-xs font-semibold text-text-secondary uppercase tracking-wider ml-1">Store State</label>
                                    <div className="relative group">
                                        <div className="absolute left-3 top-3 w-5 h-5 text-text-muted flex items-center justify-center">
                                            <span className="text-xs font-bold">🗺️</span>
                                        </div>
                                        <select
                                            required
                                            className="w-full pl-10 pr-4 py-3 rounded-xl bg-bg-surface border border-border-subtle focus:border-brand-indigo focus:ring-1 focus:ring-brand-indigo outline-none transition-all appearance-none text-text-primary"
                                            onChange={e => setFormData({ ...formData, store_state: e.target.value })}
                                            defaultValue=""
                                        >
                                            <option value="" disabled>Select State</option>
                                            <option value="Karnataka">Karnataka</option>
                                            <option value="Maharashtra">Maharashtra</option>
                                            <option value="Delhi">Delhi</option>
                                            <option value="Telangana">Telangana</option>
                                            <option value="Tamil Nadu">Tamil Nadu</option>
                                            <option value="Gujarat">Gujarat</option>
                                            <option value="Uttar Pradesh">Uttar Pradesh</option>
                                            <option value="Rajasthan">Rajasthan</option>
                                            <option value="West Bengal">West Bengal</option>
                                            <option value="Other">Other</option>
                                        </select>
                                        <div className="absolute right-4 top-1/2 -translate-y-1/2 pointer-events-none">
                                            <svg className="w-4 h-4 text-text-muted" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M19 9l-7 7-7-7" /></svg>
                                        </div>
                                    </div>
                                </div>
                                <div className="space-y-1.5">
                                    <label className="text-xs font-semibold text-text-secondary uppercase tracking-wider ml-1">Store City</label>
                                    <div className="relative group">
                                        <div className="absolute left-3 top-3 w-5 h-5 text-text-muted flex items-center justify-center">
                                            <span className="text-xs font-bold">🏙️</span>
                                        </div>
                                        <select
                                            required
                                            className="w-full pl-10 pr-4 py-3 rounded-xl bg-bg-surface border border-border-subtle focus:border-brand-indigo focus:ring-1 focus:ring-brand-indigo outline-none transition-all appearance-none text-text-primary"
                                            onChange={e => setFormData({ ...formData, store_city: e.target.value })}
                                            defaultValue=""
                                        >
                                            <option value="" disabled>Select City</option>
                                            <option value="Bangalore">Bangalore</option>
                                            <option value="Mumbai">Mumbai</option>
                                            <option value="Delhi">Delhi</option>
                                            <option value="Hyderabad">Hyderabad</option>
                                            <option value="Chennai">Chennai</option>
                                            <option value="Pune">Pune</option>
                                            <option value="Kolkata">Kolkata</option>
                                            <option value="Ahmedabad">Ahmedabad</option>
                                            <option value="Jaipur">Jaipur</option>
                                            <option value="Other">Other</option>
                                        </select>
                                        <div className="absolute right-4 top-1/2 -translate-y-1/2 pointer-events-none">
                                            <svg className="w-4 h-4 text-text-muted" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M19 9l-7 7-7-7" /></svg>
                                        </div>
                                    </div>
                                </div>
                            </div>

                            <div className="space-y-1.5">
                                <label className="text-xs font-semibold text-text-secondary uppercase tracking-wider ml-1">Password</label>
                                <div className="relative group">
                                    <Lock className="absolute left-3 top-3 w-5 h-5 text-text-muted group-focus-within:text-brand-indigo transition-colors" />
                                    <input
                                        type={showPassword ? "text" : "password"}
                                        required
                                        className="w-full pl-10 pr-12 py-3 rounded-xl bg-bg-surface border border-border-subtle focus:border-brand-indigo focus:ring-1 focus:ring-brand-indigo outline-none transition-all placeholder:text-text-muted/50"
                                        placeholder="••••••••"
                                        onChange={e => setFormData({ ...formData, password: e.target.value })}
                                    />
                                    <button
                                        type="button"
                                        onClick={() => setShowPassword(!showPassword)}
                                        className="absolute right-3 top-3 text-text-muted hover:text-text-primary transition-colors focus:outline-none"
                                    >
                                        {showPassword ? <EyeOff className="w-5 h-5" /> : <Eye className="w-5 h-5" />}
                                    </button>
                                </div>
                            </div>
                        </div>

                        <button
                            type="submit"
                            disabled={loading}
                            className="w-full mt-6 py-3.5 rounded-xl bg-gradient-to-r from-brand-indigo to-brand-cyan text-white font-bold shadow-lg shadow-brand-indigo/25 hover:shadow-brand-indigo/40 hover:scale-[1.02] active:scale-[0.98] transition-all flex items-center justify-center gap-2"
                        >
                            {loading ? <Loader2 className="w-5 h-5 animate-spin" /> : 'Create Account'}
                        </button>
                    </form>

                    <p className="mt-8 text-center text-sm text-text-secondary">
                        Already have an account?{' '}
                        <Link href="/login" className="text-brand-cyan font-semibold hover:underline">
                            Log in
                        </Link>
                    </p>
                </div>
            </div>
        </div>
    );
}
