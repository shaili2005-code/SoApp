'use client';

import Link from 'next/link';
import { usePathname } from 'next/navigation';
import { motion } from 'framer-motion';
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
    MessageSquare,
    ChevronsLeft,
    ChevronsRight,
    User,
} from 'lucide-react';
import Logo from './Logo';
import { useAuth } from '@/hooks/useAuth';
import { cn } from '@/lib/utils';

interface NavItem {
    label: string;
    href: string;
    icon: React.ElementType;
}

const adminNav: NavItem[] = [
    { label: 'Overview',  href: '/admin',           icon: LayoutDashboard },
    { label: 'Stores',    href: '/admin/stores',     icon: Store },
    { label: 'Products',  href: '/admin/products',   icon: Package },
    { label: 'Orders',    href: '/admin/orders',     icon: ShoppingCart },
    { label: 'Users',     href: '/admin/users',      icon: Users },
    { label: 'RFID',      href: '/admin/rfid',       icon: Nfc },
    { label: 'Support',   href: '/admin/support',    icon: MessageSquare },
];

const adminBottomNav: NavItem[] = [
    { label: 'Analytics', href: '/admin/analytics',  icon: BarChart2 },
    { label: 'Profile',   href: '/admin/profile',    icon: User },
    { label: 'Settings',  href: '/admin/settings',   icon: Settings },
];

const storeNav: NavItem[] = [
    { label: 'Overview',  href: '/store',            icon: LayoutDashboard },
    { label: 'Products',  href: '/store/products',   icon: Package },
    { label: 'Orders',    href: '/store/orders',     icon: ShoppingCart },
    { label: 'RFID',      href: '/store/rfid',       icon: Nfc },
];

const storeBottomNav: NavItem[] = [
    { label: 'Analytics', href: '/store/analytics',  icon: BarChart2 },
    { label: 'Profile',   href: '/store/profile',    icon: User },
    { label: 'Settings',  href: '/store/settings',   icon: Settings },
];

export default function Sidebar({ role = 'admin', collapsed = false, setCollapsed }: {
    role?: 'admin' | 'store',
    collapsed?: boolean,
    setCollapsed?: (v: boolean) => void
}) {
    const pathname = usePathname();
    const { user, logout } = useAuth(role);

    const mainItems = role === 'admin' ? adminNav : storeNav;
    const bottomItems = role === 'admin' ? adminBottomNav : storeBottomNav;

    const isActive = (href: string) => {
        if (href === `/${role}`) return pathname === href;
        return pathname.startsWith(href);
    };

    const userName = user?.full_name || user?.email?.split('@')[0] || (role === 'admin' ? 'Admin' : 'Store');
    const userEmail = user?.email || '';
    const initials = userName.split(' ').map(n => n[0]).join('').slice(0, 2).toUpperCase();

    const renderNavItem = (item: NavItem) => {
        const active = isActive(item.href);
        return (
            <Link
                key={item.href}
                href={item.href}
                className={cn(
                    'relative flex items-center gap-3 rounded-xl transition-all duration-200 group',
                    collapsed ? 'justify-center p-3' : 'px-4 py-2.5',
                    active
                        ? 'text-white'
                        : 'text-text-muted hover:text-text-primary hover:bg-bg-surface-hover'
                )}
                title={collapsed ? item.label : undefined}
            >
                {/* Active background with indigo gradient */}
                {active && (
                    <motion.div
                        layoutId="sidebar-active-bg"
                        className="absolute inset-0 rounded-xl"
                        style={{
                            background: 'linear-gradient(135deg, #6366F1, #4F46E5)',
                            boxShadow: '0 4px 15px -3px rgba(99, 102, 241, 0.4)',
                        }}
                        transition={{ type: 'spring', stiffness: 350, damping: 30 }}
                    />
                )}

                <item.icon
                    size={20}
                    className={cn('shrink-0 relative z-10', active ? 'text-white' : '')}
                />

                {!collapsed && (
                    <span className={cn(
                        'font-medium relative z-10 text-sm',
                        active ? 'text-white font-semibold' : ''
                    )}>
                        {item.label}
                    </span>
                )}

                {/* Tooltip on collapsed */}
                {collapsed && (
                    <div className="absolute left-full ml-3 px-2.5 py-1.5 bg-bg-deep border border-border-default rounded-lg text-xs text-text-primary font-medium opacity-0 group-hover:opacity-100 transition-opacity pointer-events-none whitespace-nowrap z-50 shadow-xl">
                        {item.label}
                    </div>
                )}
            </Link>
        );
    };

    return (
        <aside className={cn(
            "fixed inset-y-0 left-0 bg-bg-base border-r border-border-subtle z-50 flex-col transition-all duration-300 hidden md:flex",
            collapsed ? "w-[80px]" : "w-64"
        )}>
            {/* Logo */}
            <div className={cn(
                'h-20 flex items-center justify-between border-b border-border-subtle shrink-0',
                collapsed ? 'px-3' : 'px-5'
            )}>
                <Logo
                    collapsed={collapsed}
                    linkTo={`/${role}`}
                    size={collapsed ? 'sm' : 'md'}
                />
                {setCollapsed && !collapsed && (
                    <button
                        onClick={() => setCollapsed(!collapsed)}
                        className="p-1.5 rounded-lg text-text-muted hover:text-text-primary hover:bg-bg-surface-hover transition-colors"
                    >
                        <ChevronsLeft size={16} />
                    </button>
                )}
            </div>

            {/* Main Navigation */}
            <nav className="flex-1 overflow-y-auto py-4 px-3">
                {!collapsed && (
                    <h3 className="px-4 text-[10px] font-bold text-text-muted uppercase tracking-widest mb-3">
                        Operations
                    </h3>
                )}
                <div className="space-y-1">
                    {mainItems.map(renderNavItem)}
                </div>
            </nav>

            {/* Bottom Navigation */}
            <div className="px-3 py-3 space-y-1 border-t border-border-subtle">
                {!collapsed && (
                    <h3 className="px-4 text-[10px] font-bold text-text-muted uppercase tracking-widest mb-2">
                        System
                    </h3>
                )}
                {bottomItems.map(renderNavItem)}
            </div>

            {/* User Footer */}
            <div className="p-3 border-t border-border-subtle shrink-0">
                {!collapsed ? (
                    <>
                        <div className="flex items-center gap-3 px-3 py-3 rounded-xl bg-bg-deep border border-border-subtle mb-2">
                            <div className="w-9 h-9 rounded-full flex items-center justify-center text-white font-bold text-xs shrink-0 shadow-md"
                                style={{ background: 'linear-gradient(135deg, #6366F1, #22D3EE)' }}>
                                {initials}
                            </div>
                            <div className="flex-1 overflow-hidden">
                                <h4 className="text-sm font-bold text-text-primary truncate">{userName}</h4>
                                <p className="text-[11px] text-text-muted truncate">{userEmail}</p>
                            </div>
                        </div>
                        <button
                            onClick={logout}
                            className="flex items-center gap-3 w-full px-4 py-2 text-text-muted hover:text-danger hover:bg-danger/10 rounded-xl transition-all font-medium text-sm"
                        >
                            <LogOut size={18} />
                            <span>Sign Out</span>
                        </button>
                    </>
                ) : (
                    <div className="flex flex-col items-center gap-2">
                        {setCollapsed && (
                            <button
                                onClick={() => setCollapsed(false)}
                                className="p-2.5 text-text-muted hover:text-text-primary hover:bg-bg-surface-hover rounded-xl transition-all"
                                title="Expand"
                            >
                                <ChevronsRight size={16} />
                            </button>
                        )}
                        <div className="w-9 h-9 rounded-full flex items-center justify-center text-white font-bold text-xs"
                            style={{ background: 'linear-gradient(135deg, #6366F1, #22D3EE)' }}>
                            {initials}
                        </div>
                        <button
                            onClick={logout}
                            className="p-2 text-text-muted hover:text-danger hover:bg-danger/10 rounded-xl transition-all"
                            title="Sign Out"
                        >
                            <LogOut size={16} />
                        </button>
                    </div>
                )}
            </div>
        </aside>
    );
}
