import axios from 'axios';
import Cookies from 'js-cookie';

const api = axios.create({
    baseURL: 'http://127.0.0.1:8000/api/v1', // Hardcoded for immediate fix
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

// Response interceptor to handle 401/403 errors globally
api.interceptors.response.use(
    (response) => response,
    (error) => {
        if (error.response && (error.response.status === 401 || error.response.status === 403)) {
            // If unauthorized, redirect to login unless already there
            if (typeof window !== 'undefined' && !window.location.pathname.includes('/login')) {
                Cookies.remove('token');
                window.location.href = '/login';
            }
        }
        return Promise.reject(error);
    }
);

export default api;
