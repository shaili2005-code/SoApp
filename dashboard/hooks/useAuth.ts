import { useQuery } from '@tanstack/react-query';
import api from '@/lib/axios';
import { useRouter } from 'next/navigation';
import Cookies from 'js-cookie';

export interface User {
    id: string;
    email: string;
    full_name?: string;
    role: 'customer' | 'store' | 'admin';
    is_active: boolean;
}

export function useAuth(requiredRole?: 'store' | 'admin') {
    const router = useRouter();

    const { data: user, isLoading, error } = useQuery<User>({
        queryKey: ['user'],
        queryFn: async () => {
            const response = await api.get('/auth/me');
            return response.data;
        },
        retry: false,
    });

    // Handle redirection based on role or error
    if (!isLoading) {
        if (error || !user) {
            // Only redirect if we are not already on login page
            // But hooks run on every render.
            // We should let the component handle redirection or do it here carefully.
            // For a guard, we want to return loading state until we are sure.
        }

        // Check role if required
        if (user && requiredRole && user.role !== requiredRole) {
            // Redirect to appropriate dashboard or access denied
            // But maybe the user is 'admin' trying to access 'store'? 
            // Admin might have access to store views? No, strict role separation for now.
            // Or maybe show "Access Denied" component.
        }
    }

    return { user, isLoading, error };
}
