'use client';

import { useState, useEffect } from 'react';
import { User, Mail, Shield, Calendar, Save, Loader2, AlertTriangle, Lock, Eye, EyeOff, CheckCircle } from 'lucide-react';
import { motion, AnimatePresence } from 'framer-motion';
import api from '@/lib/axios';
import { useAuth } from '@/hooks/useAuth';
import { toast } from 'react-hot-toast';

export default function AdminProfilePage() {
    const { user, isLoading: authLoading, refetch } = useAuth('admin');

    // Profile form state
    const [fullName, setFullName] = useState('');
    const [email, setEmail] = useState('');
    const [role, setRole] = useState('');
    const [createdAt, setCreatedAt] = useState('');
    const [isSaving, setIsSaving] = useState(false);
    const [saveSuccess, setSaveSuccess] = useState(false);

    // Password change state
    const [showPasswordSection, setShowPasswordSection] = useState(false);
    const [currentPassword, setCurrentPassword] = useState('');
    const [newPassword, setNewPassword] = useState('');
    const [confirmPassword, setConfirmPassword] = useState('');
    const [showCurrentPassword, setShowCurrentPassword] = useState(false);
    const [showNewPassword, setShowNewPassword] = useState(false);
    const [isChangingPassword, setIsChangingPassword] = useState(false);
    const [passwordError, setPasswordError] = useState('');

    // Error state
    const [error, setError] = useState('');

    useEffect(() => {
        if (user) {
            setFullName(user.full_name || '');
            setEmail(user.email || '');
            setRole(user.role || '');
            setCreatedAt(user.created_at || '');
        }
    }, [user]);

    const handleSaveProfile = async () => {
        if (!fullName.trim()) {
            toast.error('Name cannot be empty');
            return;
        }

        setIsSaving(true);
        setError('');
        setSaveSuccess(false);
        try {
            await api.patch('/auth/me', {
                full_name: fullName.trim(),
            });
            toast.success('Profile updated successfully');
            setSaveSuccess(true);
            refetch();
            setTimeout(() => setSaveSuccess(false), 3000);
        } catch (err: unknown) {
            const msg = err instanceof Error ? err.message : 'Failed to update profile';
            setError(msg);
            toast.error(msg);
        } finally {
            setIsSaving(false);
        }
    };

    const handleChangePassword = async () => {
        setPasswordError('');

        if (!currentPassword) {
            setPasswordError('Current password is required');
            return;
        }
        if (newPassword.length < 8) {
            setPasswordError('New password must be at least 8 characters');
            return;
        }
        if (newPassword !== confirmPassword) {
            setPasswordError('New passwords do not match');
            return;
        }
        if (currentPassword === newPassword) {
            setPasswordError('New password must be different from current password');
            return;
        }

        setIsChangingPassword(true);
        try {
            await api.post('/auth/change-password', {
                current_password: currentPassword,
                new_password: newPassword,
            });
            toast.success('Password changed successfully');
            setCurrentPassword('');
            setNewPassword('');
            setConfirmPassword('');
            setShowPasswordSection(false);
        } catch (err: unknown) {
            if (err && typeof err === 'object' && 'response' in err) {
                const axiosErr = err as { response?: { data?: { detail?: string } } };
                setPasswordError(axiosErr.response?.data?.detail || 'Failed to change password');
            } else {
                setPasswordError('Failed to change password');
            }
        } finally {
            setIsChangingPassword(false);
        }
    };

    const initials = fullName
        ? fullName.split(' ').map(n => n[0]).join('').slice(0, 2).toUpperCase()
        : 'A';

    if (authLoading) {
        return (
            <div className="flex items-center justify-center min-h-[60vh]">
                <Loader2 className="w-8 h-8 animate-spin text-brand-indigo" />
            </div>
        );
    }

    return (
        <div className="space-y-8 max-w-3xl mx-auto pb-12">
            {/* Page Header */}
            <div>
                <h2 className="text-2xl font-bold text-text-primary tracking-tight">My Profile</h2>
                <p className="text-text-secondary text-sm">Manage your account details and security.</p>
            </div>

            {/* Profile Card */}
            <motion.div
                initial={{ opacity: 0, y: 10 }}
                animate={{ opacity: 1, y: 0 }}
                className="bg-bg-surface border border-border-subtle rounded-[var(--radius-xl)] shadow-sm overflow-hidden"
            >
                {/* Avatar & Role Header */}
                <div className="p-8 border-b border-border-subtle bg-gradient-to-r from-brand-indigo/5 to-brand-cyan/5">
                    <div className="flex items-center gap-6">
                        <div className="w-20 h-20 rounded-2xl bg-gradient-to-br from-brand-indigo to-brand-cyan flex items-center justify-center text-white text-2xl font-bold shadow-xl shadow-brand-indigo/20">
                            {initials}
                        </div>
                        <div>
                            <h3 className="text-xl font-bold text-text-primary">{fullName || 'Admin User'}</h3>
                            <p className="text-sm text-text-secondary">{email}</p>
                            <div className="flex items-center gap-2 mt-2">
                                <span className="inline-flex items-center gap-1.5 px-3 py-1 rounded-full text-xs font-bold bg-brand-indigo/15 text-brand-indigo border border-brand-indigo/20">
                                    <Shield className="w-3 h-3" />
                                    System Admin
                                </span>
                                {createdAt && (
                                    <span className="inline-flex items-center gap-1.5 px-3 py-1 rounded-full text-xs text-text-muted bg-bg-deep border border-border-subtle">
                                        <Calendar className="w-3 h-3" />
                                        Joined {new Date(createdAt).toLocaleDateString('en-US', { month: 'short', year: 'numeric' })}
                                    </span>
                                )}
                            </div>
                        </div>
                    </div>
                </div>

                {/* Editable Fields */}
                <div className="p-8 space-y-6">
                    {/* Full Name */}
                    <div className="space-y-2">
                        <label className="text-xs font-semibold text-text-secondary uppercase tracking-wider flex items-center gap-1.5">
                            <User className="w-3.5 h-3.5" /> Full Name
                        </label>
                        <input
                            type="text"
                            value={fullName}
                            onChange={(e) => setFullName(e.target.value)}
                            className="w-full px-4 py-3 rounded-xl bg-bg-deep border border-border-subtle focus:border-brand-indigo focus:ring-2 focus:ring-brand-indigo/10 outline-none transition-all text-text-primary placeholder:text-text-muted/50"
                            placeholder="Your full name"
                        />
                    </div>

                    {/* Email (read-only) */}
                    <div className="space-y-2">
                        <label className="text-xs font-semibold text-text-secondary uppercase tracking-wider flex items-center gap-1.5">
                            <Mail className="w-3.5 h-3.5" /> Email Address
                        </label>
                        <div className="relative">
                            <input
                                type="email"
                                value={email}
                                disabled
                                className="w-full px-4 py-3 rounded-xl bg-bg-deep/50 border border-border-subtle text-text-muted cursor-not-allowed"
                            />
                            <span className="absolute right-3 top-1/2 -translate-y-1/2 text-[10px] text-text-muted bg-bg-surface px-2 py-0.5 rounded-full border border-border-subtle">
                                Read-only
                            </span>
                        </div>
                        <p className="text-[11px] text-text-muted ml-1">Admin email cannot be changed from the dashboard. Update via database directly.</p>
                    </div>

                    {/* Role (read-only) */}
                    <div className="space-y-2">
                        <label className="text-xs font-semibold text-text-secondary uppercase tracking-wider flex items-center gap-1.5">
                            <Shield className="w-3.5 h-3.5" /> Role
                        </label>
                        <input
                            type="text"
                            value="System Administrator"
                            disabled
                            className="w-full px-4 py-3 rounded-xl bg-bg-deep/50 border border-border-subtle text-text-muted cursor-not-allowed"
                        />
                    </div>

                    {/* Error */}
                    {error && (
                        <div className="p-3 rounded-xl bg-danger/10 border border-danger/20 text-danger text-sm flex items-center gap-2">
                            <AlertTriangle className="w-4 h-4 shrink-0" /> {error}
                        </div>
                    )}

                    {/* Save Button */}
                    <div className="flex items-center justify-between pt-2">
                        <AnimatePresence>
                            {saveSuccess && (
                                <motion.span
                                    initial={{ opacity: 0, x: -10 }}
                                    animate={{ opacity: 1, x: 0 }}
                                    exit={{ opacity: 0 }}
                                    className="flex items-center gap-1.5 text-success text-sm font-medium"
                                >
                                    <CheckCircle className="w-4 h-4" /> Saved
                                </motion.span>
                            )}
                        </AnimatePresence>
                        <button
                            onClick={handleSaveProfile}
                            disabled={isSaving || fullName === (user?.full_name || '')}
                            className="ml-auto flex items-center gap-2 px-6 py-2.5 bg-brand-indigo text-white rounded-xl font-bold shadow-lg shadow-brand-indigo/20 hover:bg-brand-indigo/80 active:scale-95 transition-all disabled:opacity-50 disabled:active:scale-100"
                        >
                            {isSaving ? <Loader2 size={16} className="animate-spin" /> : <Save size={16} />}
                            {isSaving ? 'Saving...' : 'Save Changes'}
                        </button>
                    </div>
                </div>
            </motion.div>

            {/* Password Section */}
            <motion.div
                initial={{ opacity: 0, y: 10 }}
                animate={{ opacity: 1, y: 0 }}
                transition={{ delay: 0.1 }}
                className="bg-bg-surface border border-border-subtle rounded-[var(--radius-xl)] shadow-sm overflow-hidden"
            >
                <div className="p-6 border-b border-border-subtle flex items-center justify-between">
                    <div className="flex items-center gap-3">
                        <Lock className="text-text-muted" size={20} />
                        <div>
                            <h3 className="text-lg font-bold text-text-primary">Password & Security</h3>
                            <p className="text-xs text-text-secondary">Change your account password.</p>
                        </div>
                    </div>
                    <button
                        onClick={() => {
                            setShowPasswordSection(!showPasswordSection);
                            setPasswordError('');
                            setCurrentPassword('');
                            setNewPassword('');
                            setConfirmPassword('');
                        }}
                        className="px-4 py-2 rounded-xl text-sm font-semibold text-brand-indigo hover:bg-brand-indigo/10 transition-colors border border-brand-indigo/20"
                    >
                        {showPasswordSection ? 'Cancel' : 'Change Password'}
                    </button>
                </div>

                <AnimatePresence>
                    {showPasswordSection && (
                        <motion.div
                            initial={{ height: 0, opacity: 0 }}
                            animate={{ height: 'auto', opacity: 1 }}
                            exit={{ height: 0, opacity: 0 }}
                            transition={{ duration: 0.3 }}
                            className="overflow-hidden"
                        >
                            <div className="p-8 space-y-5">
                                {/* Current Password */}
                                <div className="space-y-2">
                                    <label className="text-xs font-semibold text-text-secondary uppercase tracking-wider">Current Password</label>
                                    <div className="relative">
                                        <input
                                            type={showCurrentPassword ? 'text' : 'password'}
                                            value={currentPassword}
                                            onChange={(e) => setCurrentPassword(e.target.value)}
                                            className="w-full px-4 py-3 pr-12 rounded-xl bg-bg-deep border border-border-subtle focus:border-brand-indigo focus:ring-2 focus:ring-brand-indigo/10 outline-none transition-all text-text-primary"
                                            placeholder="Enter current password"
                                        />
                                        <button
                                            type="button"
                                            onClick={() => setShowCurrentPassword(!showCurrentPassword)}
                                            className="absolute right-3 top-1/2 -translate-y-1/2 text-text-muted hover:text-text-primary transition-colors"
                                        >
                                            {showCurrentPassword ? <EyeOff size={18} /> : <Eye size={18} />}
                                        </button>
                                    </div>
                                </div>

                                {/* New Password */}
                                <div className="space-y-2">
                                    <label className="text-xs font-semibold text-text-secondary uppercase tracking-wider">New Password</label>
                                    <div className="relative">
                                        <input
                                            type={showNewPassword ? 'text' : 'password'}
                                            value={newPassword}
                                            onChange={(e) => setNewPassword(e.target.value)}
                                            className="w-full px-4 py-3 pr-12 rounded-xl bg-bg-deep border border-border-subtle focus:border-brand-indigo focus:ring-2 focus:ring-brand-indigo/10 outline-none transition-all text-text-primary"
                                            placeholder="Min. 8 characters"
                                        />
                                        <button
                                            type="button"
                                            onClick={() => setShowNewPassword(!showNewPassword)}
                                            className="absolute right-3 top-1/2 -translate-y-1/2 text-text-muted hover:text-text-primary transition-colors"
                                        >
                                            {showNewPassword ? <EyeOff size={18} /> : <Eye size={18} />}
                                        </button>
                                    </div>
                                </div>

                                {/* Confirm Password */}
                                <div className="space-y-2">
                                    <label className="text-xs font-semibold text-text-secondary uppercase tracking-wider">Confirm New Password</label>
                                    <input
                                        type="password"
                                        value={confirmPassword}
                                        onChange={(e) => setConfirmPassword(e.target.value)}
                                        className="w-full px-4 py-3 rounded-xl bg-bg-deep border border-border-subtle focus:border-brand-indigo focus:ring-2 focus:ring-brand-indigo/10 outline-none transition-all text-text-primary"
                                        placeholder="Re-enter new password"
                                    />
                                </div>

                                {/* Password Error */}
                                {passwordError && (
                                    <div className="p-3 rounded-xl bg-danger/10 border border-danger/20 text-danger text-sm flex items-center gap-2">
                                        <AlertTriangle className="w-4 h-4 shrink-0" /> {passwordError}
                                    </div>
                                )}

                                {/* Submit */}
                                <button
                                    onClick={handleChangePassword}
                                    disabled={isChangingPassword}
                                    className="flex items-center gap-2 px-6 py-2.5 bg-brand-indigo text-white rounded-xl font-bold shadow-lg shadow-brand-indigo/20 hover:bg-brand-indigo/80 active:scale-95 transition-all disabled:opacity-50"
                                >
                                    {isChangingPassword ? <Loader2 size={16} className="animate-spin" /> : <Lock size={16} />}
                                    {isChangingPassword ? 'Updating...' : 'Update Password'}
                                </button>
                            </div>
                        </motion.div>
                    )}
                </AnimatePresence>
            </motion.div>
        </div>
    );
}
