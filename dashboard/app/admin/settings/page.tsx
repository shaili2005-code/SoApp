'use client';

import { useState, useEffect } from 'react';
import { Save, AlertTriangle, Shield, Globe, Database, Server, Loader2 } from 'lucide-react';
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

    useEffect(() => {
        fetchSettings();
    }, []);

    const fetchSettings = async () => {
        try {
            // First try to fetch
            let res = await api.get('/admin/settings/');

            // If empty (first run), try initializing defaults
            if (Object.keys(res.data).length === 0) {
                await api.post('/admin/settings/init-defaults');
                res = await api.get('/admin/settings/');
            }

            const data = res.data;
            setSettings({
                maintenance_mode: data.maintenance_mode === 'true',
                global_tax_rate: Number(data.global_tax_rate || 18),
                allow_new_store_signups: data.allow_new_store_signups === 'true',
                debug_mode: data.debug_mode === 'true',
            });
        } catch (error) {
            console.error('Failed to load settings', error);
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
        } catch (error) {
            console.error('Save error', error);
            toast.error('Failed to save settings');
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

    return (
        <div className="space-y-6 max-w-4xl mx-auto pb-12">
            {/* Header */}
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
                    {/* Tax Rate */}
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
                        />
                    </div>

                    {/* New Signups */}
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
                    {/* Maintenance Mode */}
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

                    {/* Debug Mode */}
                    <div className="flex items-center justify-between">
                        <div>
                            <label className="text-sm font-medium text-text-primary block">System Debug Mode</label>
                            <p className="text-xs text-text-secondary mt-1">Enables verbose logging. Performance usage warning.</p>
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
                    className="flex items-center gap-2 px-8 py-3 bg-brand-indigo text-white rounded-xl font-bold shadow-lg shadow-brand-indigo/25 hover:bg-brand-indigo-light active:scale-95 transition-all disabled:opacity-70 disabled:active:scale-100"
                >
                    {isSaving ? <Loader2 size={18} className="animate-spin" /> : <Save size={18} />}
                    {isSaving ? 'Saving...' : 'Save Configuration'}
                </button>
            </div>

            {/* Server Info Footer */}
            <div className="flex items-center justify-center gap-8 mt-12 pt-8 border-t border-border-subtle text-text-muted text-xs font-mono">
                <div className="flex items-center gap-2">
                    <Server size={12} />
                    v1.2.0 (Stable)
                </div>
                <div className="flex items-center gap-2">
                    <Database size={12} />
                    PostgreSQL 14
                </div>
                <div className="flex items-center gap-2">
                    <Shield size={12} />
                    TLS 1.3
                </div>
            </div>
        </div>
    );
}
