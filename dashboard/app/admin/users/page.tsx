'use client';

import { useState, useEffect, useCallback } from 'react';
import { Search, MoreHorizontal, Shield, Loader2, AlertTriangle } from 'lucide-react';
import api from '@/lib/axios';
import StatusBadge from '@/app/components/StatusBadge';

interface UserData {
    id: string;
    email: string;
    full_name: string;
    role: 'customer' | 'store' | 'admin';
    created_at: string;
    is_active: boolean;
}

const roleLabels: Record<string, string> = {
    customer: 'Customer',
    store: 'Store Owner',
    admin: 'Admin',
};

export default function UsersList() {
    const [users, setUsers] = useState<UserData[]>([]);
    const [isLoading, setIsLoading] = useState(true);
    const [roleFilter, setRoleFilter] = useState<string>('all');
    const [searchQuery, setSearchQuery] = useState('');
    const [error, setError] = useState('');

    const fetchUsers = useCallback(async () => {
        setIsLoading(true);
        setError('');
        try {
            const response = await api.get('/admin/users');
            if (response.data?.success) {
                setUsers(response.data.users ?? []);
            } else if (Array.isArray(response.data)) {
                setUsers(response.data);
            } else if (response.data?.users) {
                setUsers(response.data.users);
            } else {
                setUsers([]);
            }
        } catch (err: unknown) {
            const msg = err instanceof Error ? err.message : 'Failed to load users';
            setError(msg);
        } finally {
            setIsLoading(false);
        }
    }, []);

    useEffect(() => {
        fetchUsers();
    }, [fetchUsers]);

    // Filter out admin from display list (single-admin system — admin manages others, not themselves here)
    const filteredUsers = users.filter(user => {
        // Never show admin users in the management list.
        // SoApp uses a single system admin — admin is not manageable via UI.
        if (user.role === 'admin') return false;

        const matchesRole = roleFilter === 'all' || user.role === roleFilter;
        const q = searchQuery.toLowerCase();
        const matchesSearch = !searchQuery ||
            user.email.toLowerCase().includes(q) ||
            (user.full_name && user.full_name.toLowerCase().includes(q));
        return matchesRole && matchesSearch;
    });

    if (error && !users.length) {
        return (
            <div className="flex items-center justify-center min-h-[50vh]">
                <div className="text-center p-8 bg-bg-surface border border-danger/20 rounded-2xl max-w-md">
                    <AlertTriangle className="w-12 h-12 text-danger mx-auto mb-4" />
                    <h3 className="text-lg font-bold text-text-primary mb-2">Failed to load users</h3>
                    <p className="text-text-secondary text-sm mb-6">{error}</p>
                    <button
                        onClick={fetchUsers}
                        className="px-6 py-2.5 rounded-xl bg-brand-indigo text-white font-semibold hover:bg-brand-indigo/80 transition-colors"
                    >
                        Retry
                    </button>
                </div>
            </div>
        );
    }

    return (
        <div className="space-y-6">
            <div className="flex justify-between items-center">
                <h2 className="text-2xl font-bold text-text-primary tracking-tight">User Management</h2>
                <div className="flex gap-3">
                    <div className="relative">
                        <Search className="absolute left-3 top-1/2 -translate-y-1/2 text-text-muted w-4 h-4" />
                        <input
                            type="text"
                            placeholder="Search users..."
                            className="pl-10 pr-4 py-2.5 border border-border-subtle rounded-xl text-sm bg-bg-surface text-text-primary w-64 focus:outline-none focus:border-brand-cyan/50 focus:ring-2 focus:ring-brand-cyan/10 placeholder:text-text-muted/50 transition-all"
                            value={searchQuery}
                            onChange={(e) => setSearchQuery(e.target.value)}
                        />
                    </div>
                    <select
                        className="px-4 py-2.5 border border-border-subtle rounded-xl bg-bg-surface text-text-primary text-sm focus:outline-none focus:border-brand-cyan/50 focus:ring-2 focus:ring-brand-cyan/10 transition-all"
                        value={roleFilter}
                        onChange={(e) => setRoleFilter(e.target.value)}
                    >
                        <option value="all">All Roles</option>
                        <option value="customer">Customers</option>
                        <option value="store">Store Owners</option>
                    </select>
                </div>
            </div>

            <div className="bg-bg-surface rounded-[var(--radius-card)] border border-border-default overflow-hidden shadow-lg">
                <table className="w-full text-sm">
                    <thead>
                        <tr className="border-b border-border-default">
                            <th className="px-6 py-4 text-left text-xs font-semibold uppercase tracking-wider text-text-muted">User</th>
                            <th className="px-6 py-4 text-left text-xs font-semibold uppercase tracking-wider text-text-muted">Role</th>
                            <th className="px-6 py-4 text-left text-xs font-semibold uppercase tracking-wider text-text-muted">Status</th>
                            <th className="px-6 py-4 text-left text-xs font-semibold uppercase tracking-wider text-text-muted">Joined</th>
                            <th className="px-6 py-4 text-right text-xs font-semibold uppercase tracking-wider text-text-muted">Actions</th>
                        </tr>
                    </thead>
                    <tbody>
                        {isLoading ? (
                            <tr>
                                <td colSpan={5} className="px-6 py-16 text-center">
                                    <Loader2 className="w-6 h-6 animate-spin text-brand-cyan mx-auto mb-2" />
                                    <span className="text-text-muted text-sm">Loading users…</span>
                                </td>
                            </tr>
                        ) : filteredUsers.length === 0 ? (
                            <tr>
                                <td colSpan={5} className="px-6 py-16 text-center text-text-muted text-sm">
                                    {searchQuery || roleFilter !== 'all' ? 'No users match your filters.' : 'No users found.'}
                                </td>
                            </tr>
                        ) : (
                            filteredUsers.map((user) => (
                                <tr key={user.id} className="border-b border-border-default/50 table-row-hover transition-colors">
                                    <td className="px-6 py-4 text-text-primary">
                                        <div className="flex items-center gap-3">
                                            <div className="w-9 h-9 rounded-full bg-gradient-to-br from-brand-indigo to-brand-cyan flex items-center justify-center text-white text-xs font-bold shrink-0 shadow-md">
                                                {(user.full_name || user.email).split(' ').map(n => n[0]).join('').slice(0, 2).toUpperCase()}
                                            </div>
                                            <div>
                                                <div className="font-semibold text-text-primary">{user.full_name || 'No Name'}</div>
                                                <div className="text-xs text-text-muted">{user.email}</div>
                                            </div>
                                        </div>
                                    </td>
                                    <td className="px-6 py-4">
                                        <span className={`inline-flex items-center gap-1 px-2.5 py-1 rounded-full text-xs font-semibold border ${
                                            user.role === 'store'
                                                ? 'bg-brand-cyan/15 text-brand-cyan border-brand-cyan/20'
                                                : 'bg-text-muted/10 text-text-muted border-text-muted/20'
                                        }`}>
                                            {user.role === 'store' && <Shield className="w-3 h-3" />}
                                            {roleLabels[user.role] || user.role}
                                        </span>
                                    </td>
                                    <td className="px-6 py-4">
                                        <StatusBadge variant={user.is_active ? 'active' : 'inactive'}>
                                            {user.is_active ? 'Active' : 'Inactive'}
                                        </StatusBadge>
                                    </td>
                                    <td className="px-6 py-4 text-text-muted text-sm">
                                        {user.created_at
                                            ? new Date(user.created_at).toLocaleDateString('en-US', { month: 'short', day: 'numeric', year: 'numeric' })
                                            : '—'}
                                    </td>
                                    <td className="px-6 py-4 text-right">
                                        <button className="p-2 rounded-lg text-text-muted hover:text-text-primary hover:bg-white/5 transition-colors">
                                            <MoreHorizontal className="w-4 h-4" />
                                        </button>
                                    </td>
                                </tr>
                            ))
                        )}
                    </tbody>
                </table>
            </div>
        </div>
    );
}
