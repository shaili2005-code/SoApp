'use client';

import { useState } from 'react';
import { useRouter } from 'next/navigation';
import Cookies from 'js-cookie';
import api from '@/lib/axios';
import { Loader2, Lock, Mail } from 'lucide-react';

export default function LoginPage() {
    const router = useRouter();
    const [email, setEmail] = useState('');
    const [password, setPassword] = useState('');
    const [isLoading, setIsLoading] = useState(false);
    const [error, setError] = useState('');

    const handleLogin = async (e: React.FormEvent) => {
        e.preventDefault();
        setIsLoading(true);
        setError('');

        try {
            console.log("Attempting login with:", email);

            // 1. Login to get token
            const response = await api.post('/auth/login', {
                email,
                password,
            });

            console.log("Login Response:", response);

            if (response.status !== 200) {
                throw new Error('Login failed with status: ' + response.status);
            }

            const { access_token } = response.data;

            if (!access_token) {
                console.error("No access_token in response:", response.data);
                throw new Error("Invalid server response: Missing token");
            }

            // Store token
            Cookies.set('token', access_token, { expires: 7, secure: window.location.protocol === 'https:' });

            // 2. Fetch user details
            console.log("Fetching user details...");
            const userResponse = await api.get('/auth/me', {
                headers: { Authorization: `Bearer ${access_token}` }
            });
            console.log("User Details:", userResponse.data);

            const user = userResponse.data;

            // 3. Redirect based on role
            console.log("Redirecting for role:", user.role);
            if (user.role === 'admin') {
                router.push('/admin');
            } else if (user.role === 'store') {
                router.push('/store');
            } else {
                setError('Access denied. Customers must use the mobile app.');
                Cookies.remove('token');
            }

        } catch (err: any) {
            console.error('Login Error Full Object:', err);

            // Extract the most useful error message
            let errorMessage = 'Login failed. Please check your credentials.';

            if (err.response) {
                // The request was made and the server responded with a status code
                // that falls out of the range of 2xx
                console.error("Server Error Data:", err.response.data);
                console.error("Server Error Status:", err.response.status);
                errorMessage = err.response.data?.detail || errorMessage;
            } else if (err.request) {
                // The request was made but no response was received
                console.error("No response received:", err.request);
                errorMessage = "No response from server. Check your connection.";
            } else {
                // Something happened in setting up the request that triggered an Error
                console.error("Request Setup Error:", err.message);
                errorMessage = err.message;
            }

            setError(errorMessage);
        } finally {
            setIsLoading(false);
        }
    };

    return (
        <div className="flex items-center justify-center min-h-screen bg-gray-50">
            <div className="w-full max-w-md p-8 space-y-6 bg-white rounded-xl shadow-lg border border-gray-100">
                <div className="text-center">
                    <h1 className="text-3xl font-bold text-gray-900 tracking-tight">SoApp Dashboard</h1>
                    <p className="mt-2 text-gray-500">Sign in to manage your store or system directly</p>
                </div>

                {error && (
                    <div className="p-4 text-sm text-red-700 bg-red-50 rounded-lg border border-red-100 flex items-center gap-2">
                        <Lock className="w-4 h-4" />
                        {error}
                    </div>
                )}

                <form onSubmit={handleLogin} className="space-y-5">
                    <div className="space-y-1">
                        <label className="text-sm font-medium text-gray-700">Email Address</label>
                        <div className="relative">
                            <Mail className="absolute left-3 top-3 h-5 w-5 text-gray-400" />
                            <input
                                type="email"
                                required
                                value={email}
                                onChange={(e) => setEmail(e.target.value)}
                                className="w-full pl-10 pr-4 py-2.5 border border-gray-300 rounded-lg focus:ring-2 focus:ring-indigo-500 focus:border-indigo-500 outline-none transition-all placeholder-gray-400"
                                placeholder="you@example.com"
                            />
                        </div>
                    </div>

                    <div className="space-y-1">
                        <label className="text-sm font-medium text-gray-700">Password</label>
                        <div className="relative">
                            <Lock className="absolute left-3 top-3 h-5 w-5 text-gray-400" />
                            <input
                                type="password"
                                required
                                value={password}
                                onChange={(e) => setPassword(e.target.value)}
                                className="w-full pl-10 pr-4 py-2.5 border border-gray-300 rounded-lg focus:ring-2 focus:ring-indigo-500 focus:border-indigo-500 outline-none transition-all placeholder-gray-400"
                                placeholder="••••••••"
                            />
                        </div>
                    </div>

                    <button
                        type="submit"
                        disabled={isLoading}
                        className="w-full flex items-center justify-center py-2.5 px-4 bg-indigo-600 hover:bg-indigo-700 text-white font-medium rounded-lg transition-colors focus:ring-2 focus:ring-offset-2 focus:ring-indigo-500 disabled:opacity-70 disabled:cursor-not-allowed"
                    >
                        {isLoading ? (
                            <>
                                <Loader2 className="mr-2 h-4 w-4 animate-spin" />
                                Signing in...
                            </>
                        ) : (
                            'Sign In'
                        )}
                    </button>
                </form>

                <div className="text-center text-xs text-gray-400 mt-4">
                    &copy; 2025 SoApp Inc.
                </div>
            </div>
        </div>
    );
}
