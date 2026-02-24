/**
 * SWR-based hooks for dashboard data fetching.
 * Auto-refreshes every 60 seconds, caches across navigation.
 */

import useSWR from 'swr';
import { getAdminStats, getStoreStats, type AdminStats, type StoreStats } from '@/lib/api';
import { AxiosError } from 'axios';

const SWR_CONFIG = {
    refreshInterval: 60_000,          // Auto-refresh every 60s
    revalidateOnFocus: true,          // Re-fetch when user returns to tab
    revalidateOnReconnect: true,      // Re-fetch when reconnecting
    dedupingInterval: 15_000,         // Deduplicate requests within 15s
    errorRetryCount: 3,
    errorRetryInterval: 5_000,
    keepPreviousData: true,           // Show stale data while revalidating
    revalidateIfStale: true,
    revalidateOnMount: true,
};

function extractErrorMessage(error: unknown): string | null {
    if (!error) return null;
    if (error instanceof AxiosError) {
        return error.response?.data?.detail || error.message || 'Request failed';
    }
    if (error instanceof Error) {
        return error.message;
    }
    return 'An unknown error occurred';
}

export function useAdminDashboard() {
    const { data, error, isLoading, isValidating, mutate } = useSWR<AdminStats>(
        'admin-dashboard-stats',
        () => getAdminStats(),
        SWR_CONFIG,
    );

    return {
        data: data ?? null,
        isLoading,
        isValidating,
        error: extractErrorMessage(error),
        mutate,
    };
}

export function useStoreDashboard() {
    const { data, error, isLoading, isValidating, mutate } = useSWR<StoreStats>(
        'store-dashboard-stats',
        () => getStoreStats(),
        SWR_CONFIG,
    );

    return {
        data: data ?? null,
        isLoading,
        isValidating,
        error: extractErrorMessage(error),
        mutate,
    };
}
