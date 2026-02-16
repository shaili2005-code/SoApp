'use client';

import { useState, useEffect } from 'react';
import { useRouter } from 'next/navigation';
import { motion, AnimatePresence } from 'framer-motion';
import {
    Bell,
    Search,
    ChevronDown,
    LogOut,
    User,
    Settings,
} from 'lucide-react';
import Cookies from 'js-cookie';
import { jwtDecode } from 'jwt-decode';
import Sidebar from './Sidebar';
import ThemeToggle from './ThemeToggle';
import { cn } from '@/lib/utils';
import Link from 'next/link';

interface JwtPayload {
    sub: string;
    role?: string;
    email?: string;
    full_name?: string;
    exp: number;
}

interface DashboardLayoutProps {
    children: React.ReactNode;
    role: 'admin' | 'store';
    title?: string;
    subtitle?: string;
}

export default function DashboardLayout({ children, role, title, subtitle }: DashboardLayoutProps) {
    const router = useRouter();
    const [profileOpen, setProfileOpen] = useState(false);
    const [userEmail, setUserEmail] = useState('');
    const [userName, setUserName] = useState('');
    const [sidebarCollapsed, setSidebarCollapsed] = useState(false);

    useEffect(() => {
        try {
            const token = Cookies.get('token');
            if (token) {
                const decoded = jwtDecode<JwtPayload>(token);
                setUserEmail(decoded.email || decoded.sub || '');
                setUserName(decoded.full_name || (decoded.email ? decoded.email.split('@')[0] : ''));
            }
        } catch {
            // Silently fail — layout should still render
        }
    }, []);

    const handleSignOut = () => {
        Cookies.remove('token');
        router.replace('/login');
    };

    const initials = userName
        ? userName
            .split(' ')
            .map((n) => n[0])
            .join('')
            .slice(0, 2)
            .toUpperCase()
        : role === 'admin'
            ? 'A'
            : 'S';

    return (
        <div className="min-h-screen bg-bg-deep text-text-primary selection:bg-brand-cyan/20">
            <Sidebar role={role} collapsed={sidebarCollapsed} setCollapsed={setSidebarCollapsed} />

            {/* Main content area */}
            <div className={cn(
                "transition-all duration-400 ease-[cubic-bezier(0.19,1,0.22,1)]",
                sidebarCollapsed ? "md:ml-[80px]" : "md:ml-[280px]"
            )}>

                {/* ---- Top Header Bar ---- */}
                <header className="h-20 sticky top-0 z-20 flex items-center justify-between px-8 bg-bg-base/70 backdrop-blur-xl border-b border-border-subtle">
                    <div className="flex flex-col">
                        {title && (
                            <h1 className="text-xl font-bold tracking-tight text-text-primary">{title}</h1>
                        )}
                        {subtitle && (
                            <p className="text-xs text-text-muted font-medium">{subtitle}</p>
                        )}
                    </div>

                    <div className="flex items-center gap-4">
                        {/* Search Bar */}
                        <div className="hidden md:flex items-center gap-2 px-3 py-2 rounded-xl bg-bg-surface/50 border border-border-subtle hover:border-border-highlight transition-colors w-64 focus-within:border-brand-cyan/50 focus-within:ring-2 focus-within:ring-brand-cyan/10">
                            <Search size={16} className="text-text-muted" />
                            <input
                                type="text"
                                placeholder="Search..."
                                className="bg-transparent border-none outline-none text-sm text-text-primary w-full placeholder:text-text-muted/70"
                            />
                        </div>

                        {/* Theme Toggle */}
                        <ThemeToggle />

                        {/* Notifications */}
                        <button className="relative p-2.5 rounded-xl hover:bg-white/5 text-text-muted hover:text-text-primary transition-colors border border-transparent hover:border-border-subtle">
                            <Bell size={18} />
                        </button>

                        <div className="w-px h-8 bg-border-subtle mx-1" />

                        {/* Profile Dropdown */}
                        <div className="relative">
                            <button
                                onClick={() => setProfileOpen(!profileOpen)}
                                className="flex items-center gap-3 pl-2 pr-1 py-1 rounded-xl hover:bg-white/5 transition-colors group"
                            >
                                <div className="w-9 h-9 rounded-full bg-gradient-to-br from-brand-indigo to-brand-cyan flex items-center justify-center text-white text-sm font-bold shadow-lg shadow-brand-indigo/20">
                                    {initials}
                                </div>
                                <ChevronDown
                                    size={14}
                                    className={cn(
                                        'text-text-muted transition-transform duration-300 group-hover:text-text-primary',
                                        profileOpen && 'rotate-180'
                                    )}
                                />
                            </button>

                            <AnimatePresence>
                                {profileOpen && (
                                    <>
                                        <div
                                            className="fixed inset-0 z-40"
                                            onClick={() => setProfileOpen(false)}
                                        />
                                        <motion.div
                                            initial={{ opacity: 0, y: 8, scale: 0.96 }}
                                            animate={{ opacity: 1, y: 0, scale: 1 }}
                                            exit={{ opacity: 0, y: 8, scale: 0.96 }}
                                            transition={{ duration: 0.2, ease: [0.19, 1, 0.22, 1] }}
                                            className="absolute right-0 top-full mt-2 w-56 bg-bg-surface border border-border-highlight rounded-2xl shadow-2xl shadow-black/50 overflow-hidden z-50 ring-1 ring-white/5"
                                        >
                                            <div className="p-4 border-b border-border-subtle bg-bg-surface-hover/50">
                                                <p className="text-sm font-semibold text-text-primary">
                                                    {userName || (role === 'admin' ? 'Admin User' : 'Store Owner')}
                                                </p>
                                                <p className="text-xs text-text-muted truncate">{userEmail || 'No email'}</p>
                                            </div>
                                            <div className="p-1.5 space-y-0.5">
                                                <Link href={role === 'admin' ? '/app/admin/settings' : '/app/store/settings'} className="flex items-center gap-3 px-3 py-2.5 rounded-xl text-sm text-text-secondary hover:bg-white/5 hover:text-text-primary transition-colors">
                                                    <User size={16} /> Profile
                                                </Link>
                                                <Link href={role === 'admin' ? '/app/admin/settings' : '/app/store/settings'} className="flex items-center gap-3 px-3 py-2.5 rounded-xl text-sm text-text-secondary hover:bg-white/5 hover:text-text-primary transition-colors">
                                                    <Settings size={16} /> Settings
                                                </Link>
                                                <div className="h-px bg-border-subtle my-1 mx-2" />
                                                <button
                                                    onClick={handleSignOut}
                                                    className="w-full flex items-center gap-3 px-3 py-2.5 rounded-xl text-sm text-danger hover:bg-danger/10 transition-colors"
                                                >
                                                    <LogOut size={16} /> Sign Out
                                                </button>
                                            </div>
                                        </motion.div>
                                    </>
                                )}
                            </AnimatePresence>
                        </div>
                    </div>
                </header>

                {/* ---- Page Content ---- */}
                <main className="p-8 max-w-[1600px] mx-auto fade-in">
                    <motion.div
                        initial={{ opacity: 0, y: 20 }}
                        animate={{ opacity: 1, y: 0 }}
                        transition={{ duration: 0.6, ease: [0.19, 1, 0.22, 1] }}
                    >
                        {children}
                    </motion.div>
                </main>
            </div>
        </div>
    );
}
