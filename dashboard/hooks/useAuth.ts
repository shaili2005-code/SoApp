'use client';

import { useQuery, useQueryClient } from '@tanstack/react-query';
import api from '@/lib/axios';
import { useRouter } from 'next/navigation';
import { useEffect } from 'react';
import Cookies from 'js-cookie';
import type { User } from '@/types';

export function useAuth(requiredRole?: 'store' | 'admin') {
    const router = useRouter();
    const queryClient = useQueryClient();

    const { data: user, isLoading, error, refetch } = useQuery<User>({
        queryKey: ['user'],
        queryFn: async () => {
            const response = await api.get('/auth/me');
            return response.data;
        },
        retry: false,
        staleTime: 5 * 60 * 1000,
        gcTime: 10 * 60 * 1000,
    });

    useEffect(() => {
        if (isLoading) return;
        if (error || !user) {
            Cookies.remove('token');
            router.replace('/login');
            return;
        }
        if (requiredRole && user.role !== requiredRole) {
            if (user.role === 'admin') router.replace('/admin');
            else if (user.role === 'store') router.replace('/store');
            else {
                Cookies.remove('token');
                router.replace('/login');
            }
        }
    }, [isLoading, error, user, requiredRole, router]);

    const logout = () => {
        Cookies.remove('token');
        queryClient.clear();
        router.replace('/login');
    };

    return {
        user: user ?? null,
        isLoading,
        error,
        isAuthenticated: !!user && !error,
        logout,
        refetch,
    };
}
