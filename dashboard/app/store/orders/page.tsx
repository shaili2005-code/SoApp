'use client';

import { useState, useEffect, useCallback } from 'react';
import {
    Search,
    Filter,
    Eye,
    CheckCircle,
    XCircle,
    Clock,
    ShoppingBag,
    Calendar,
    ArrowUpRight,
    Loader2
} from 'lucide-react';
import { format } from 'date-fns';
import api from '@/lib/axios';
import StatusBadge from '@/app/components/StatusBadge';
import { Dialog, Transition } from '@headlessui/react';
import { Fragment } from 'react';

interface OrderItem {
    id: string;
    product_name: string;
    quantity: number;
    unit_price: number;
    subtotal: number;
    product_sku: string;
}

interface Order {
    id: string;
    order_number: string;
    customer_id: string;
    total_amount: number;
    item_count: number;
    status: string;
    created_at: string;
    payment_method: string;
    items?: OrderItem[]; // Loaded on demand
}

export default function StoreOrdersPage() {
    const [orders, setOrders] = useState<Order[]>([]);
    const [isLoading, setIsLoading] = useState(true);
    const [searchTerm, setSearchTerm] = useState('');
    const [statusFilter, setStatusFilter] = useState('all');

    // Modal State
    const [selectedOrder, setSelectedOrder] = useState<Order | null>(null);
    const [isDetailsOpen, setIsDetailsOpen] = useState(false);
    const [isLoadingDetails, setIsLoadingDetails] = useState(false);

    const fetchOrders = useCallback(async () => {
        setIsLoading(true);
        try {
            const params: any = { limit: 50 };
            if (statusFilter !== 'all') params.status_filter = statusFilter;

            const res = await api.get('/store/orders/', { params });
            if (res.data) {
                setOrders(res.data.orders);
            }
        } catch (error) {
            console.error('Failed to fetch orders:', error);
        } finally {
            setIsLoading(false);
        }
    }, [statusFilter]);

    useEffect(() => {
        fetchOrders();
    }, [fetchOrders]);

    const handleViewDetails = async (order: Order) => {
        setSelectedOrder(order);
        setIsDetailsOpen(true);
        setIsLoadingDetails(true);

        try {
            const res = await api.get(`/store/orders/${order.id}`);
            if (res.data) {
                setSelectedOrder(res.data);
            }
        } catch (error) {
            console.error('Failed to load order details', error);
        } finally {
            setIsLoadingDetails(false);
        }
    };

    const filteredOrders = orders.filter(o =>
        o.order_number.toLowerCase().includes(searchTerm.toLowerCase()) ||
        o.id.toLowerCase().includes(searchTerm.toLowerCase())
    );

    return (
        <div className="space-y-6">
            {/* Header */}
            <div className="flex flex-col sm:flex-row gap-4 justify-between items-start sm:items-center">
                <div>
                    <h2 className="text-2xl font-bold text-text-primary tracking-tight">Sales History</h2>
                    <p className="text-text-muted text-sm mt-1">
                        View and track all cashierless transactions.
                    </p>
                </div>

                <div className="flex gap-3 w-full sm:w-auto">
                    <div className="relative flex-1 sm:w-64">
                        <Search className="absolute left-3 top-1/2 -translate-y-1/2 text-text-muted w-4 h-4" />
                        <input
                            type="text"
                            placeholder="Search Order #..."
                            className="w-full pl-10 pr-4 py-2.5 rounded-xl border border-border-subtle bg-bg-surface text-text-primary text-sm focus:outline-none focus:border-brand-cyan/50 focus:ring-2 focus:ring-brand-cyan/10 transition-all"
                            value={searchTerm}
                            onChange={(e) => setSearchTerm(e.target.value)}
                        />
                    </div>
                </div>
            </div>

            {/* Filters */}
            <div className="flex gap-2 pb-2 overflow-x-auto">
                {['all', 'completed', 'pending', 'cancelled'].map((status) => (
                    <button
                        key={status}
                        onClick={() => setStatusFilter(status)}
                        className={`px-4 py-2 rounded-full text-xs font-semibold capitalize whitespace-nowrap transition-colors ${statusFilter === status
                                ? 'bg-brand-indigo text-white shadow-lg shadow-brand-indigo/20'
                                : 'bg-bg-surface border border-border-subtle text-text-secondary hover:bg-bg-surface-hover'
                            }`}
                    >
                        {status}
                    </button>
                ))}
            </div>

            {/* Transaction List */}
            <div className="bg-bg-surface rounded-[var(--radius-card)] border border-border-default overflow-hidden shadow-lg">
                <div className="overflow-x-auto">
                    <table className="w-full text-sm">
                        <thead>
                            <tr className="border-b border-border-default bg-bg-surface-hover/30">
                                <th className="px-6 py-4 text-left text-xs font-semibold uppercase tracking-wider text-text-muted">Order #</th>
                                <th className="px-6 py-4 text-left text-xs font-semibold uppercase tracking-wider text-text-muted">Date</th>
                                <th className="px-6 py-4 text-left text-xs font-semibold uppercase tracking-wider text-text-muted">Status</th>
                                <th className="px-6 py-4 text-left text-xs font-semibold uppercase tracking-wider text-text-muted">Items</th>
                                <th className="px-6 py-4 text-left text-xs font-semibold uppercase tracking-wider text-text-muted">Total</th>
                                <th className="px-6 py-4 text-right text-xs font-semibold uppercase tracking-wider text-text-muted">Actions</th>
                            </tr>
                        </thead>
                        <tbody className="divide-y divide-border-default/50">
                            {isLoading ? (
                                <tr>
                                    <td colSpan={6} className="px-6 py-16 text-center">
                                        <Loader2 className="w-6 h-6 animate-spin text-brand-cyan mx-auto mb-2" />
                                        <span className="text-text-muted text-sm">Loading transactions...</span>
                                    </td>
                                </tr>
                            ) : filteredOrders.length === 0 ? (
                                <tr>
                                    <td colSpan={6} className="px-6 py-16 text-center">
                                        <ShoppingBag className="w-10 h-10 text-text-muted/30 mx-auto mb-3" />
                                        <p className="text-text-muted text-sm">No transactions found.</p>
                                    </td>
                                </tr>
                            ) : (
                                filteredOrders.map((order) => (
                                    <tr key={order.id} className="group hover:bg-bg-surface-hover/50 transition-colors">
                                        <td className="px-6 py-4">
                                            <span className="font-mono font-medium text-text-primary group-hover:text-brand-indigo transition-colors">
                                                {order.order_number}
                                            </span>
                                        </td>
                                        <td className="px-6 py-4 text-text-secondary flex items-center gap-2">
                                            <Calendar className="w-3.5 h-3.5 text-text-muted" />
                                            {order.created_at ? format(new Date(order.created_at), 'MMM d, h:mm a') : '-'}
                                        </td>
                                        <td className="px-6 py-4">
                                            <StatusBadge variant={order.status as any}>
                                                {order.status}
                                            </StatusBadge>
                                        </td>
                                        <td className="px-6 py-4 text-text-secondary">
                                            {order.item_count} items
                                        </td>
                                        <td className="px-6 py-4 font-bold text-text-primary tracking-wide">
                                            ₹{order.total_amount.toFixed(2)}
                                        </td>
                                        <td className="px-6 py-4 text-right">
                                            <button
                                                onClick={() => handleViewDetails(order)}
                                                className="px-3 py-1.5 rounded-lg text-xs font-medium bg-bg-deep border border-border-subtle hover:bg-white/5 hover:border-brand-indigo/30 hover:text-brand-indigo transition-all flex items-center gap-2 ml-auto"
                                            >
                                                <Eye className="w-3.5 h-3.5" />
                                                View Receipt
                                            </button>
                                        </td>
                                    </tr>
                                ))
                            )}
                        </tbody>
                    </table>
                </div>
            </div>

            {/* Receipt Modal */}
            <Transition show={isDetailsOpen} as={Fragment}>
                <Dialog onClose={() => setIsDetailsOpen(false)} className="relative z-50">
                    <Transition.Child
                        as={Fragment}
                        enter="ease-out duration-300"
                        enterFrom="opacity-0"
                        enterTo="opacity-100"
                        leave="ease-in duration-200"
                        leaveFrom="opacity-100"
                        leaveTo="opacity-0"
                    >
                        <div className="fixed inset-0 bg-black/60 backdrop-blur-sm" />
                    </Transition.Child>

                    <div className="fixed inset-0 flex items-center justify-center p-4">
                        <Transition.Child
                            as={Fragment}
                            enter="ease-out duration-300"
                            enterFrom="opacity-0 scale-95"
                            enterTo="opacity-100 scale-100"
                            leave="ease-in duration-200"
                            leaveFrom="opacity-100 scale-100"
                            leaveTo="opacity-0 scale-95"
                        >
                            <Dialog.Panel className="w-full max-w-lg bg-bg-surface border border-border-highlight rounded-[var(--radius-xl)] shadow-2xl overflow-hidden flex flex-col max-h-[85vh]">
                                {selectedOrder && (
                                    <>
                                        <div className="p-6 border-b border-border-subtle bg-bg-surface-hover/30 flex justify-between items-start">
                                            <div>
                                                <Dialog.Title className="text-lg font-bold text-text-primary">
                                                    Receipt #{selectedOrder.order_number}
                                                </Dialog.Title>
                                                <p className="text-xs text-text-muted mt-1 flex items-center gap-2">
                                                    <Clock size={12} />
                                                    {selectedOrder.created_at ? format(new Date(selectedOrder.created_at), 'PPP p') : ''}
                                                </p>
                                            </div>
                                            <StatusBadge variant={selectedOrder.status as any}>{selectedOrder.status}</StatusBadge>
                                        </div>

                                        <div className="p-6 overflow-y-auto space-y-6 flex-1">
                                            {isLoadingDetails ? (
                                                <div className="flex justify-center py-8">
                                                    <Loader2 className="w-6 h-6 animate-spin text-brand-cyan" />
                                                </div>
                                            ) : (
                                                <>
                                                    {/* Items List */}
                                                    <div>
                                                        <h4 className="text-xs font-bold text-text-muted uppercase tracking-wider mb-3">Items Purchased</h4>
                                                        <div className="space-y-3">
                                                            {selectedOrder.items?.map((item) => (
                                                                <div key={item.id} className="flex justify-between items-start py-2 border-b border-border-default/50 last:border-0">
                                                                    <div>
                                                                        <p className="font-medium text-text-primary">{item.product_name}</p>
                                                                        <p className="text-xs text-text-muted font-mono">{item.product_sku}</p>
                                                                    </div>
                                                                    <div className="text-right">
                                                                        <p className="font-medium text-text-primary">₹{item.subtotal.toFixed(2)}</p>
                                                                        <p className="text-xs text-text-secondary">{item.quantity} x ₹{item.unit_price}</p>
                                                                    </div>
                                                                </div>
                                                            ))}
                                                        </div>
                                                    </div>

                                                    {/* Summary */}
                                                    <div className="bg-bg-deep rounded-xl p-4 space-y-2 border border-border-subtle">
                                                        <div className="flex justify-between text-sm text-text-secondary">
                                                            <span>Subtotal</span>
                                                            <span>₹{(selectedOrder.total_amount).toFixed(2)}</span>
                                                        </div>
                                                        <div className="flex justify-between text-sm text-text-secondary">
                                                            <span>Tax</span>
                                                            <span>₹0.00</span>
                                                        </div>
                                                        <div className="border-t border-border-subtle pt-2 mt-2 flex justify-between font-bold text-lg text-text-primary">
                                                            <span>Total</span>
                                                            <span>₹{selectedOrder.total_amount.toFixed(2)}</span>
                                                        </div>
                                                    </div>

                                                    {/* Payment Info */}
                                                    <div className="flex items-center gap-2 text-xs text-text-muted justify-center">
                                                        <CheckCircle size={14} className="text-success" />
                                                        Paid via {selectedOrder.payment_method.replace('_', ' ')}
                                                    </div>
                                                </>
                                            )}
                                        </div>

                                        <div className="p-4 border-t border-border-subtle bg-bg-surface-hover/30 text-center">
                                            <button
                                                onClick={() => setIsDetailsOpen(false)}
                                                className="text-sm font-medium text-text-secondary hover:text-text-primary transition-colors"
                                            >
                                                Close Receipt
                                            </button>
                                        </div>
                                    </>
                                )}
                            </Dialog.Panel>
                        </Transition.Child>
                    </div>
                </Dialog>
            </Transition>
        </div>
    );
}
