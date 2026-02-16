/**
 * SWR-based hooks for dashboard data fetching.
 * Auto-refreshes every 60 seconds, caches across navigation.
 */

import useSWR from 'swr';
import { getAdminStats, getStoreStats, type AdminStats, type StoreStats } from '@/lib/api';

const SWR_CONFIG = {
    refreshInterval: 60_000,          // Auto-refresh every 60s
    revalidateOnFocus: true,          // Re-fetch when user returns to tab
    dedupingInterval: 10_000,         // Deduplicate requests within 10s
    errorRetryCount: 3,
    errorRetryInterval: 5_000,
};

export function useAdminDashboard() {
    const { data, error, isLoading, mutate } = useSWR<AdminStats>(
        'admin-dashboard-stats',
        () => getAdminStats(),
        SWR_CONFIG,
    );

    return {
        data: data ?? null,
        isLoading,
        error: error ? (error?.response?.data?.detail || 'Failed to load admin dashboard') : null,
        mutate,
    };
}

export function useStoreDashboard() {
    const { data, error, isLoading, mutate } = useSWR<StoreStats>(
        'store-dashboard-stats',
        () => getStoreStats(),
        SWR_CONFIG,
    );

    return {
        data: data ?? null,
        isLoading,
        error: error ? (error?.response?.data?.detail || 'Failed to load store dashboard') : null,
        mutate,
    };
}
