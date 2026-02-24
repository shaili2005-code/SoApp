import axios from 'axios';
import Cookies from 'js-cookie';

const api = axios.create({
    baseURL: 'http://127.0.0.1:8000/api/v1',
    withCredentials: false,
    headers: {
        'Content-Type': 'application/json',
    },
});

// Request interceptor to add token to headers
api.interceptors.request.use(
    (config) => {
        const token = Cookies.get('token');
        if (token) {
            config.headers.Authorization = `Bearer ${token}`;
        }
        return config;
    },
    (error) => Promise.reject(error)
);

// Response interceptor — only redirect on 401 for NON-auth endpoints
api.interceptors.response.use(
    (response) => response,
    (error) => {
        if (typeof window === 'undefined') return Promise.reject(error);

        const status = error.response?.status;
        const requestUrl = error.config?.url || '';
        const isAuthEndpoint = requestUrl.includes('/auth/login') || 
                                requestUrl.includes('/auth/register') || 
                                requestUrl.includes('/auth/refresh');
        const isOnLoginPage = window.location.pathname.includes('/login');

        // Only redirect to login on 401 if:
        // 1. It's NOT an auth endpoint (login/register shouldn't redirect)
        // 2. We're NOT already on the login page
        if (status === 401 && !isAuthEndpoint && !isOnLoginPage) {
            Cookies.remove('token');
            window.location.href = '/login';
        }

        return Promise.reject(error);
    }
);

export default api;
