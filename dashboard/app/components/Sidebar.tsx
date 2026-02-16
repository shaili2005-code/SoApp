'use client';

import Link from 'next/link';
import { usePathname } from 'next/navigation';
import {
    LayoutDashboard,
    Store,
    Package,
    ShoppingCart,
    Users,
    Nfc,
    BarChart2,
    Settings,
    LogOut,
    MessageSquare
} from 'lucide-react';
import { useAuth } from '@/app/context/AuthContext';
import { useRouter } from 'next/navigation';
import { motion } from 'framer-motion';

export default function Sidebar() {
    const pathname = usePathname();
    const { logout } = useAuth();
    const router = useRouter();

    const handleLogout = () => {
        logout();
        router.push('/login');
    };

    const isActive = (path: string) => {
        return pathname === path ? 'bg-brand-indigo text-white shadow-lg shadow-brand-indigo/20' : 'text-text-secondary hover:text-text-primary hover:bg-bg-surface-hover';
    };

    return (
        <aside className="w-64 fixed inset-y-0 left-0 bg-bg-surface border-r border-border-subtle z-50 flex flex-col">
            {/* Logo Area */}
            <div className="h-16 flex items-center px-6 border-b border-border-subtle">
                <div className="flex items-center gap-2">
                    <div className="w-8 h-8 bg-brand-indigo rounded-lg flex items-center justify-center">
                        <span className="text-white font-bold text-xl">S</span>
                    </div>
                    <span className="text-xl font-bold bg-clip-text text-transparent bg-gradient-to-r from-text-primary to-text-secondary">
                        SoApp
                    </span>
                </div>
            </div>

            {/* Navigation */}
            <nav className="flex-1 overflow-y-auto py-6 px-3 space-y-8">

                {/* Operations Section */}
                <div>
                    <h3 className="px-4 text-xs font-bold text-text-muted uppercase tracking-wider mb-3">Operations</h3>
                    <div className="space-y-1">
                        <Link href="/admin" className={`flex items-center gap-3 px-4 py-2.5 rounded-xl transition-all ${isActive('/admin')}`}>
                            <LayoutDashboard size={20} />
                            <span className="font-medium">Overview</span>
                        </Link>
                        <Link href="/admin/stores" className={`flex items-center gap-3 px-4 py-2.5 rounded-xl transition-all ${isActive('/admin/stores')}`}>
                            <Store size={20} />
                            <span className="font-medium">Stores</span>
                        </Link>
                        <Link href="/admin/products" className={`flex items-center gap-3 px-4 py-2.5 rounded-xl transition-all ${isActive('/admin/products')}`}>
                            <Package size={20} />
                            <span className="font-medium">Products</span>
                        </Link>
                        <Link href="/admin/orders" className={`flex items-center gap-3 px-4 py-2.5 rounded-xl transition-all ${isActive('/admin/orders')}`}>
                            <ShoppingCart size={20} />
                            <span className="font-medium">Orders</span>
                        </Link>
                        <Link href="/admin/users" className={`flex items-center gap-3 px-4 py-2.5 rounded-xl transition-all ${isActive('/admin/users')}`}>
                            <Users size={20} />
                            <span className="font-medium">Users</span>
                        </Link>
                        <Link href="/admin/rfid" className={`flex items-center gap-3 px-4 py-2.5 rounded-xl transition-all ${isActive('/admin/rfid')}`}>
                            <Nfc size={20} />
                            <span className="font-medium">RFID</span>
                        </Link>
                        <Link href="/admin/support" className={`flex items-center gap-3 px-4 py-2.5 rounded-xl transition-all ${isActive('/admin/support')}`}>
                            <MessageSquare size={20} />
                            <span className="font-medium">Support</span>
                        </Link>
                    </div>
                </div>

                {/* Divider */}
                <div className="h-px bg-border-subtle mx-4" />

                {/* System Section */}
                <div>
                    <h3 className="px-4 text-xs font-bold text-text-muted uppercase tracking-wider mb-3">System</h3>
                    <div className="space-y-1">
                        <Link href="/admin/analytics" className={`flex items-center gap-3 px-4 py-2.5 rounded-xl transition-all ${isActive('/admin/analytics')}`}>
                            <BarChart2 size={20} />
                            <span className="font-medium">Analytics</span>
                        </Link>
                        <Link href="/admin/settings" className={`flex items-center gap-3 px-4 py-2.5 rounded-xl transition-all ${isActive('/admin/settings')}`}>
                            <Settings size={20} />
                            <span className="font-medium">Settings</span>
                        </Link>
                    </div>
                </div>
            </nav>

            {/* Footer / User Profile */}
            <div className="p-4 border-t border-border-subtle">
                <div className="flex items-center gap-3 px-4 py-3 rounded-xl bg-bg-deep border border-border-subtle mb-3">
                    <div className="w-8 h-8 rounded-full bg-brand-indigo flex items-center justify-center text-white font-bold text-xs">
                        A
                    </div>
                    <div className="flex-1 overflow-hidden">
                        <h4 className="text-sm font-bold text-text-primary truncate">Super Admin</h4>
                        <p className="text-xs text-text-muted truncate">admin@soapp.com</p>
                    </div>
                </div>
                <button
                    onClick={handleLogout}
                    className="flex items-center gap-3 w-full px-4 py-2 text-text-muted hover:text-danger hover:bg-danger/10 rounded-xl transition-all font-medium text-sm"
                >
                    <LogOut size={18} />
                    <span>Sign Out</span>
                </button>
            </div>
        </aside>
    );
}
