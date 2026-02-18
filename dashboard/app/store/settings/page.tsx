'use client';

import { useState, useEffect } from 'react';
import {
    Save,
    Store,
    MapPin,
    Clock,
    Phone,
    Mail,
    Globe,
    Loader2,
    CheckCircle
} from 'lucide-react';
import api from '@/lib/axios';
import { Toaster, toast } from 'react-hot-toast';

interface StoreProfile {
    id: string;
    name: string;
    email: string;
    phone: string;
    address: string;
    city: string;
    state: string;
    zip_code: string;
    description: string;
    hours: Record<string, string>;
    is_active: boolean;
}

const DAYS = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];

export default function StoreSettingsPage() {
    const [profile, setProfile] = useState<StoreProfile | null>(null);
    const [isLoading, setIsLoading] = useState(true);
    const [isSaving, setIsSaving] = useState(false);

    useEffect(() => {
        fetchProfile();
    }, []);

    const fetchProfile = async () => {
        try {
            const res = await api.get('/store/profile');
            if (res.data) {
                // Ensure hours object exists
                const data = res.data;
                if (!data.hours || Object.keys(data.hours).length === 0) {
                    data.hours = DAYS.reduce((acc, day) => ({ ...acc, [day]: '09:00 - 18:00' }), {});
                }
                setProfile(data);
            }
        } catch (error) {
            console.error('Failed to load profile', error);
            toast.error('Failed to load store profile');
        } finally {
            setIsLoading(false);
        }
    };

    const handleSave = async (e: React.FormEvent) => {
        e.preventDefault();
        if (!profile) return;

        setIsSaving(true);
        try {
            await api.put('/store/profile', {
                name: profile.name,
                description: profile.description,
                phone: profile.phone,
                address: profile.address,
                city: profile.city,
                state: profile.state,
                zip_code: profile.zip_code,
                hours: profile.hours,
                is_active: profile.is_active
            });
            toast.success('Store settings updated successfully');
        } catch (error: any) {
            console.error('Save error', error);
            toast.error(error?.response?.data?.detail || 'Failed to update settings');
        } finally {
            setIsSaving(false);
        }
    };

    const handleHourChange = (day: string, value: string) => {
        if (!profile) return;
        setProfile({
            ...profile,
            hours: {
                ...profile.hours,
                [day]: value
            }
        });
    };

    if (isLoading) {
        return (
            <div className="flex items-center justify-center min-h-[60vh]">
                <Loader2 className="w-8 h-8 animate-spin text-brand-cyan" />
            </div>
        );
    }

    if (!profile) return null;

    return (
        <div className="space-y-6 max-w-4xl mx-auto pb-12">
            <Toaster position="bottom-right" toastOptions={{
                style: { background: '#1e293b', color: '#fff', border: '1px solid #334155' }
            }} />

            {/* Header */}
            <div className="flex items-center justify-between">
                <div>
                    <h2 className="text-2xl font-bold text-text-primary tracking-tight">Store Settings</h2>
                    <p className="text-text-secondary text-sm">Manage your store details and operating hours.</p>
                </div>
                <button
                    onClick={handleSave}
                    disabled={isSaving}
                    className="flex items-center gap-2 px-6 py-2.5 bg-brand-indigo text-white rounded-xl font-semibold shadow-lg shadow-brand-indigo/20 hover:bg-brand-indigo-light transition-all disabled:opacity-70 disabled:cursor-not-allowed"
                >
                    {isSaving ? <Loader2 className="w-4 h-4 animate-spin" /> : <Save className="w-4 h-4" />}
                    Save Changes
                </button>
            </div>

            <form onSubmit={handleSave} className="space-y-6">

                {/* Basic Info Card */}
                <div className="bg-bg-surface border border-border-subtle rounded-[var(--radius-xl)] shadow-sm overflow-hidden">
                    <div className="p-6 border-b border-border-subtle bg-bg-surface-hover/30">
                        <div className="flex items-center gap-3">
                            <Store className="text-brand-cyan" size={20} />
                            <h3 className="text-lg font-bold text-text-primary">General Information</h3>
                        </div>
                    </div>
                    <div className="p-6 space-y-4">
                        <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
                            <div className="space-y-1.5">
                                <label className="text-xs font-semibold text-text-secondary uppercase">Store Name</label>
                                <input
                                    type="text"
                                    value={profile.name}
                                    onChange={e => setProfile({ ...profile, name: e.target.value })}
                                    className="w-full px-4 py-2.5 bg-bg-deep border border-border-subtle rounded-xl text-text-primary focus:ring-2 focus:ring-brand-indigo/50 outline-none transition-all"
                                    required
                                />
                            </div>
                            <div className="space-y-1.5">
                                <label className="text-xs font-semibold text-text-secondary uppercase">Email Address (Read-only)</label>
                                <div className="relative">
                                    <Mail className="absolute left-3 top-1/2 -translate-y-1/2 text-text-muted w-4 h-4" />
                                    <input
                                        type="email"
                                        value={profile.email}
                                        disabled
                                        className="w-full pl-10 pr-4 py-2.5 bg-bg-deep/50 border border-border-subtle rounded-xl text-text-muted cursor-not-allowed"
                                    />
                                </div>
                            </div>
                        </div>

                        <div className="space-y-1.5">
                            <label className="text-xs font-semibold text-text-secondary uppercase">Description</label>
                            <textarea
                                rows={3}
                                value={profile.description || ''}
                                onChange={e => setProfile({ ...profile, description: e.target.value })}
                                className="w-full px-4 py-2.5 bg-bg-deep border border-border-subtle rounded-xl text-text-primary focus:ring-2 focus:ring-brand-indigo/50 outline-none transition-all resize-none"
                                placeholder="Tell customers about your store..."
                            />
                        </div>

                        <div className="flex items-center gap-3 pt-2">
                            <label className="relative inline-flex items-center cursor-pointer">
                                <input
                                    type="checkbox"
                                    checked={profile.is_active}
                                    onChange={e => setProfile({ ...profile, is_active: e.target.checked })}
                                    className="sr-only peer"
                                />
                                <div className="w-11 h-6 bg-bg-deep border border-border-subtle peer-focus:outline-none peer-focus:ring-4 peer-focus:ring-success/20 rounded-full peer peer-checked:after:translate-x-full peer-checked:after:border-white after:content-[''] after:absolute after:top-[2px] after:left-[2px] after:bg-text-muted after:border-gray-300 after:border after:rounded-full after:h-5 after:w-5 after:transition-all peer-checked:bg-success peer-checked:after:bg-white"></div>
                            </label>
                            <span className="text-sm font-medium text-text-primary">Store is {profile.is_active ? 'Active' : 'Hidden'}</span>
                        </div>
                    </div>
                </div>

                {/* Location Card */}
                <div className="bg-bg-surface border border-border-subtle rounded-[var(--radius-xl)] shadow-sm overflow-hidden">
                    <div className="p-6 border-b border-border-subtle bg-bg-surface-hover/30">
                        <div className="flex items-center gap-3">
                            <MapPin className="text-brand-purple" size={20} />
                            <h3 className="text-lg font-bold text-text-primary">Location & Contact</h3>
                        </div>
                    </div>
                    <div className="p-6 space-y-4">
                        <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
                            <div className="space-y-1.5">
                                <label className="text-xs font-semibold text-text-secondary uppercase">Phone Number</label>
                                <div className="relative">
                                    <Phone className="absolute left-3 top-1/2 -translate-y-1/2 text-text-muted w-4 h-4" />
                                    <input
                                        type="tel"
                                        value={profile.phone || ''}
                                        onChange={e => setProfile({ ...profile, phone: e.target.value })}
                                        className="w-full pl-10 pr-4 py-2.5 bg-bg-deep border border-border-subtle rounded-xl text-text-primary focus:ring-2 focus:ring-brand-purple/50 outline-none transition-all"
                                        placeholder="+91 98765 43210"
                                    />
                                </div>
                            </div>
                            <div className="space-y-1.5">
                                <label className="text-xs font-semibold text-text-secondary uppercase">Address</label>
                                <input
                                    type="text"
                                    value={profile.address || ''}
                                    onChange={e => setProfile({ ...profile, address: e.target.value })}
                                    className="w-full px-4 py-2.5 bg-bg-deep border border-border-subtle rounded-xl text-text-primary focus:ring-2 focus:ring-brand-purple/50 outline-none transition-all"
                                    placeholder="Street Address"
                                />
                            </div>
                        </div>

                        <div className="grid grid-cols-2 md:grid-cols-4 gap-4">
                            <div className="space-y-1.5 col-span-2 md:col-span-2">
                                <label className="text-xs font-semibold text-text-secondary uppercase">City</label>
                                <input
                                    type="text"
                                    value={profile.city || ''}
                                    onChange={e => setProfile({ ...profile, city: e.target.value })}
                                    className="w-full px-4 py-2.5 bg-bg-deep border border-border-subtle rounded-xl text-text-primary focus:ring-2 focus:ring-brand-purple/50 outline-none transition-all"
                                />
                            </div>
                            <div className="space-y-1.5">
                                <label className="text-xs font-semibold text-text-secondary uppercase">State</label>
                                <input
                                    type="text"
                                    value={profile.state || ''}
                                    onChange={e => setProfile({ ...profile, state: e.target.value })}
                                    className="w-full px-4 py-2.5 bg-bg-deep border border-border-subtle rounded-xl text-text-primary focus:ring-2 focus:ring-brand-purple/50 outline-none transition-all"
                                />
                            </div>
                            <div className="space-y-1.5">
                                <label className="text-xs font-semibold text-text-secondary uppercase">Zip Code</label>
                                <input
                                    type="text"
                                    value={profile.zip_code || ''}
                                    onChange={e => setProfile({ ...profile, zip_code: e.target.value })}
                                    className="w-full px-4 py-2.5 bg-bg-deep border border-border-subtle rounded-xl text-text-primary focus:ring-2 focus:ring-brand-purple/50 outline-none transition-all"
                                />
                            </div>
                        </div>
                    </div>
                </div>

                {/* Operating Hours Card */}
                <div className="bg-bg-surface border border-border-subtle rounded-[var(--radius-xl)] shadow-sm overflow-hidden">
                    <div className="p-6 border-b border-border-subtle bg-bg-surface-hover/30">
                        <div className="flex items-center gap-3">
                            <Clock className="text-brand-orange" size={20} />
                            <h3 className="text-lg font-bold text-text-primary">Operating Hours</h3>
                        </div>
                    </div>
                    <div className="p-6">
                        <div className="grid grid-cols-1 md:grid-cols-2 gap-x-8 gap-y-4">
                            {DAYS.map((day) => (
                                <div key={day} className="flex items-center justify-between p-3 rounded-lg hover:bg-bg-surface-hover/50 transition-colors border border-transparent hover:border-border-subtle">
                                    <span className="font-medium text-text-secondary w-28">{day}</span>
                                    <input
                                        type="text"
                                        value={profile.hours?.[day] || ''}
                                        onChange={e => handleHourChange(day, e.target.value)}
                                        className="flex-1 px-3 py-1.5 text-sm bg-bg-deep border border-border-subtle rounded-lg text-text-primary focus:ring-2 focus:ring-brand-orange/50 outline-none transition-all text-center"
                                        placeholder="09:00 - 18:00"
                                    />
                                </div>
                            ))}
                        </div>
                    </div>
                </div>

            </form>
        </div>
    );
}
