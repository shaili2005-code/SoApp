'use client';

import { Shield } from 'lucide-react';

export default function AdminSecurityPage() {
    return (
        <div className="flex items-center justify-center min-h-[60vh]">
            <div className="text-center max-w-md">
                <div className="w-20 h-20 rounded-2xl bg-brand-indigo/15 border border-brand-indigo/20 flex items-center justify-center mx-auto mb-6">
                    <Shield className="w-10 h-10 text-brand-indigo" />
                </div>
                <h2 className="text-2xl font-bold text-text-primary mb-3 tracking-tight">Security Center</h2>
                <p className="text-text-secondary text-sm leading-relaxed mb-6">
                    Audit logs, suspicious activity monitoring, IP whitelisting, and role-based access control management are coming soon.
                </p>
                <div className="inline-flex items-center gap-2 px-4 py-2 rounded-full bg-brand-cyan/10 text-brand-cyan text-xs font-semibold border border-brand-cyan/20">
                    <span className="w-2 h-2 rounded-full bg-brand-cyan animate-pulse" />
                    In Development
                </div>
            </div>
        </div>
    );
}
