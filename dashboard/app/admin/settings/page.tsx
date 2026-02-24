'use client';

import { useState, useEffect } from 'react';
import { Save, AlertTriangle, Globe, Loader2 } from 'lucide-react';
import { motion } from 'framer-motion';
import api from '@/lib/axios';
import { toast } from 'react-hot-toast';

export default function AdminSettingsPage() {
    const [settings, setSettings] = useState({
        maintenance_mode: false,
        global_tax_rate: 18,
        allow_new_store_signups: true,
        debug_mode: false,
    });

    const [isLoading, setIsLoading] = useState(true);
    const [isSaving, setIsSaving] = useState(false);
    const [loadError, setLoadError] = useState('');

    useEffect(() => {
        fetchSettings();
    }, []);

    const fetchSettings = async () => {
        setIsLoading(true);
        setLoadError('');
        try {
            let res = await api.get('/admin/settings/');

            // If empty (first run), try initializing defaults
            if (res.data && Object.keys(res.data).length === 0) {
                try {
                    await api.post('/admin/settings/init-defaults');
                    res = await api.get('/admin/settings/');
                } catch {
                    // init-defaults may not exist, use client defaults
                }
            }

            const data = res.data;
            if (data && Object.keys(data).length > 0) {
                setSettings({
                    maintenance_mode: data.maintenance_mode === 'true' || data.maintenance_mode === true,
                    global_tax_rate: Number(data.global_tax_rate || 18),
                    allow_new_store_signups: data.allow_new_store_signups === 'true' || data.allow_new_store_signups === true,
                    debug_mode: data.debug_mode === 'true' || data.debug_mode === true,
                });
            }
        } catch (err: unknown) {
            const msg = err instanceof Error ? err.message : 'Failed to load settings';
            setLoadError(msg);
            toast.error('Failed to load system settings');
        } finally {
            setIsLoading(false);
        }
    };

    const handleSave = async () => {
        setIsSaving(true);
        try {
            await api.put('/admin/settings/', {
                settings: {
                    maintenance_mode: String(settings.maintenance_mode),
                    global_tax_rate: String(settings.global_tax_rate),
                    allow_new_store_signups: String(settings.allow_new_store_signups),
                    debug_mode: String(settings.debug_mode),
                }
            });
            toast.success('System configuration saved');
        } catch (err: unknown) {
            const msg = err instanceof Error ? err.message : 'Failed to save settings';
            toast.error(msg);
        } finally {
            setIsSaving(false);
        }
    };

    if (isLoading) {
        return (
            <div className="flex items-center justify-center min-h-[60vh]">
                <Loader2 className="w-8 h-8 animate-spin text-brand-indigo" />
            </div>
        );
    }

    if (loadError) {
        return (
            <div className="flex items-center justify-center min-h-[50vh]">
                <div className="text-center p-8 bg-bg-surface border border-danger/20 rounded-2xl max-w-md">
                    <AlertTriangle className="w-12 h-12 text-danger mx-auto mb-4" />
                    <h3 className="text-lg font-bold text-text-primary mb-2">Failed to load settings</h3>
                    <p className="text-text-secondary text-sm mb-6">{loadError}</p>
                    <button onClick={fetchSettings} className="px-6 py-2.5 rounded-xl bg-brand-indigo text-white font-semibold">
                        Retry
                    </button>
                </div>
            </div>
        );
    }

    return (
        <div className="space-y-6 max-w-4xl mx-auto pb-12">
            <div>
                <h2 className="text-2xl font-bold text-text-primary tracking-tight">System Settings</h2>
                <p className="text-text-secondary text-sm">Global configuration for the SoApp ecosystem.</p>
            </div>

            {/* General Settings */}
            <motion.div
                initial={{ opacity: 0, y: 10 }}
                animate={{ opacity: 1, y: 0 }}
                className="bg-bg-surface border border-border-subtle rounded-[var(--radius-xl)] shadow-sm overflow-hidden"
            >
                <div className="p-6 border-b border-border-subtle">
                    <div className="flex items-center gap-3">
                        <Globe className="text-brand-cyan" size={20} />
                        <h3 className="text-lg font-bold text-text-primary">General Configuration</h3>
                    </div>
                </div>
                <div className="p-6 space-y-6">
                    <div className="flex items-center justify-between">
                        <div>
                            <label className="text-sm font-medium text-text-primary block">Global Tax Rate (%)</label>
                            <p className="text-xs text-text-secondary mt-1">Applied to all transactions unless overridden.</p>
                        </div>
                        <input
                            type="number"
                            value={settings.global_tax_rate}
                            onChange={(e) => setSettings({ ...settings, global_tax_rate: Number(e.target.value) })}
                            className="w-24 px-3 py-2 bg-bg-deep border border-border-subtle rounded-lg text-sm focus:outline-none focus:ring-2 focus:ring-brand-indigo/20 text-right text-text-primary"
                            min={0}
                            max={100}
                        />
                    </div>

                    <div className="flex items-center justify-between">
                        <div>
                            <label className="text-sm font-medium text-text-primary block">Allow New Store Signups</label>
                            <p className="text-xs text-text-secondary mt-1">If disabled, new store registration will be blocked.</p>
                        </div>
                        <label className="relative inline-flex items-center cursor-pointer">
                            <input type="checkbox" checked={settings.allow_new_store_signups} onChange={(e) => setSettings({ ...settings, allow_new_store_signups: e.target.checked })} className="sr-only peer" />
                            <div className="w-11 h-6 bg-border-subtle peer-focus:outline-none peer-focus:ring-4 peer-focus:ring-brand-indigo/20 rounded-full peer peer-checked:after:translate-x-full peer-checked:after:border-white after:content-[''] after:absolute after:top-[2px] after:left-[2px] after:bg-white after:border-gray-300 after:border after:rounded-full after:h-5 after:w-5 after:transition-all peer-checked:bg-success"></div>
                        </label>
                    </div>
                </div>
            </motion.div>

            {/* Danger Zone */}
            <motion.div
                initial={{ opacity: 0, y: 10 }}
                animate={{ opacity: 1, y: 0 }}
                transition={{ delay: 0.1 }}
                className="bg-bg-surface border border-danger/20 rounded-[var(--radius-xl)] shadow-sm overflow-hidden"
            >
                <div className="p-6 border-b border-danger/10 bg-danger/5">
                    <div className="flex items-center gap-3">
                        <AlertTriangle className="text-danger" size={20} />
                        <h3 className="text-lg font-bold text-text-primary">Danger Zone</h3>
                    </div>
                </div>
                <div className="p-6 space-y-6">
                    <div className="flex items-center justify-between">
                        <div>
                            <label className="text-sm font-medium text-text-primary block">Maintenance Mode</label>
                            <p className="text-xs text-text-secondary mt-1">Shuts down all public access. Only admins can login.</p>
                        </div>
                        <label className="relative inline-flex items-center cursor-pointer">
                            <input type="checkbox" checked={settings.maintenance_mode} onChange={(e) => setSettings({ ...settings, maintenance_mode: e.target.checked })} className="sr-only peer" />
                            <div className="w-11 h-6 bg-border-subtle peer-focus:outline-none peer-focus:ring-4 peer-focus:ring-danger/20 rounded-full peer peer-checked:after:translate-x-full peer-checked:after:border-white after:content-[''] after:absolute after:top-[2px] after:left-[2px] after:bg-white after:border-gray-300 after:border after:rounded-full after:h-5 after:w-5 after:transition-all peer-checked:bg-danger"></div>
                        </label>
                    </div>

                    <div className="flex items-center justify-between">
                        <div>
                            <label className="text-sm font-medium text-text-primary block">System Debug Mode</label>
                            <p className="text-xs text-text-secondary mt-1">Enables verbose logging. Performance impact warning.</p>
                        </div>
                        <label className="relative inline-flex items-center cursor-pointer">
                            <input type="checkbox" checked={settings.debug_mode} onChange={(e) => setSettings({ ...settings, debug_mode: e.target.checked })} className="sr-only peer" />
                            <div className="w-11 h-6 bg-border-subtle peer-focus:outline-none peer-focus:ring-4 peer-focus:ring-warning/20 rounded-full peer peer-checked:after:translate-x-full peer-checked:after:border-white after:content-[''] after:absolute after:top-[2px] after:left-[2px] after:bg-white after:border-gray-300 after:border after:rounded-full after:h-5 after:w-5 after:transition-all peer-checked:bg-warning"></div>
                        </label>
                    </div>
                </div>
            </motion.div>

            {/* Save Button */}
            <div className="flex justify-end pt-4">
                <button
                    onClick={handleSave}
                    disabled={isSaving}
                    className="flex items-center gap-2 px-8 py-3 bg-brand-indigo text-white rounded-xl font-bold shadow-lg shadow-brand-indigo/25 hover:bg-brand-indigo/80 active:scale-95 transition-all disabled:opacity-70 disabled:active:scale-100"
                >
                    {isSaving ? <Loader2 size={18} className="animate-spin" /> : <Save size={18} />}
                    {isSaving ? 'Saving...' : 'Save Configuration'}
                </button>
            </div>
        </div>
    );
}
