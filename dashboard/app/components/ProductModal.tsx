'use client';

import { Fragment, useState, useEffect } from 'react';
import { Dialog, Transition } from '@headlessui/react';
import { X, Loader2, Save, ScanLine, Tag } from 'lucide-react';
import api from '@/lib/axios';
import { toast } from 'react-hot-toast';

interface ProductModalProps {
    isOpen: boolean;
    onClose: () => void;
    onSuccess: () => void;
    product?: any | null; // If null, it's create mode
}

export default function ProductModal({ isOpen, onClose, onSuccess, product }: ProductModalProps) {
    const isEdit = !!product;
    const [isLoading, setIsLoading] = useState(false);

    // Form State
    const [formData, setFormData] = useState({
        name: '',
        sku: '',
        category: 'General',
        price: '',
        stock_quantity: '',
        description: '',
        barcode: '',
        is_active: true
    });

    // Reset or Populate form
    useEffect(() => {
        if (isOpen) {
            if (product) {
                setFormData({
                    name: product.name,
                    sku: product.sku,
                    category: product.category,
                    price: product.price.toString(),
                    stock_quantity: product.stock_quantity.toString(),
                    description: product.description || '',
                    barcode: product.barcode || '',
                    is_active: product.is_active
                });
            } else {
                setFormData({
                    name: '',
                    sku: '',
                    category: 'General',
                    price: '',
                    stock_quantity: '',
                    description: '',
                    barcode: '',
                    is_active: true
                });
            }
        }
    }, [isOpen, product]);

    const handleSubmit = async (e: React.FormEvent) => {
        e.preventDefault();
        setIsLoading(true);

        try {
            const payload = {
                ...formData,
                price: parseFloat(formData.price),
                stock_quantity: parseInt(formData.stock_quantity),
            };

            if (isEdit) {
                await api.put(`/store/products/${product.id}`, payload);
                toast.success('Product updated successfully');
            } else {
                await api.post('/store/products/', payload);
                toast.success('Product created successfully');
            }
            onSuccess();
            onClose();
        } catch (error: any) {
            console.error('Submit error:', error);
            const msg = error?.response?.data?.detail || 'Something went wrong';
            toast.error(msg);
        } finally {
            setIsLoading(false);
        }
    };

    return (
        <Transition show={isOpen} as={Fragment}>
            <Dialog onClose={onClose} className="relative z-50">
                {/* Backdrop */}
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
                        <Dialog.Panel className="w-full max-w-2xl bg-bg-surface border border-border-highlight rounded-[var(--radius-xl)] shadow-2xl overflow-hidden flex flex-col max-h-[90vh]">

                            {/* Header */}
                            <div className="px-6 py-4 border-b border-border-subtle flex items-center justify-between bg-bg-surface-hover/30">
                                <Dialog.Title className="text-lg font-bold text-text-primary flex items-center gap-2">
                                    {isEdit ? <EditIcon size={20} /> : <Tag size={20} />}
                                    {isEdit ? 'Edit Product' : 'Add New Product'}
                                </Dialog.Title>
                                <button onClick={onClose} className="text-text-muted hover:text-text-primary p-1 rounded-md hover:bg-white/10 transition-colors">
                                    <X size={20} />
                                </button>
                            </div>

                            {/* Form */}
                            <form onSubmit={handleSubmit} className="flex-1 overflow-y-auto p-6 space-y-6">

                                {/* Basic Info */}
                                <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
                                    <div className="space-y-1.5 md:col-span-2">
                                        <label className="text-xs font-semibold text-text-secondary uppercase">Product Name</label>
                                        <input
                                            required
                                            type="text"
                                            value={formData.name}
                                            onChange={e => setFormData({ ...formData, name: e.target.value })}
                                            className="w-full px-3 py-2 bg-bg-deep border border-border-subtle rounded-xl text-text-primary focus:ring-2 focus:ring-brand-indigo/50 focus:border-brand-indigo outline-none transition-all placeholder:text-text-muted/50"
                                            placeholder="e.g. Organic Avocados"
                                        />
                                    </div>

                                    <div className="space-y-1.5">
                                        <label className="text-xs font-semibold text-text-secondary uppercase">SKU</label>
                                        <input
                                            required
                                            type="text"
                                            value={formData.sku}
                                            onChange={e => setFormData({ ...formData, sku: e.target.value })}
                                            className="w-full px-3 py-2 bg-bg-deep border border-border-subtle rounded-xl text-text-primary focus:ring-2 focus:ring-brand-indigo/50 outline-none transition-all font-mono text-sm"
                                            placeholder="PROD-001"
                                        />
                                    </div>

                                    <div className="space-y-1.5">
                                        <label className="text-xs font-semibold text-text-secondary uppercase">Category</label>
                                        <select
                                            value={formData.category}
                                            onChange={e => setFormData({ ...formData, category: e.target.value })}
                                            className="w-full px-3 py-2 bg-bg-deep border border-border-subtle rounded-xl text-text-primary focus:ring-2 focus:ring-brand-indigo/50 outline-none transition-all"
                                        >
                                            {["General", "Groceries", "Electronics", "Clothing", "Home", "Beauty"].map(c => (
                                                <option key={c} value={c}>{c}</option>
                                            ))}
                                        </select>
                                    </div>
                                </div>

                                {/* Pricing & Stock */}
                                <div className="grid grid-cols-1 md:grid-cols-3 gap-4 p-4 bg-bg-deep/50 rounded-xl border border-border-subtle">
                                    <div className="space-y-1.5">
                                        <label className="text-xs font-semibold text-text-secondary uppercase">Price (₹)</label>
                                        <div className="relative">
                                            <span className="absolute left-3 top-1/2 -translate-y-1/2 text-text-muted text-sm">₹</span>
                                            <input
                                                required
                                                type="number"
                                                min="0"
                                                step="0.01"
                                                value={formData.price}
                                                onChange={e => setFormData({ ...formData, price: e.target.value })}
                                                className="w-full pl-7 pr-3 py-2 bg-bg-surface border border-border-subtle rounded-xl text-text-primary focus:ring-2 focus:ring-brand-cyan/50 outline-none transition-all font-mono"
                                                placeholder="0.00"
                                            />
                                        </div>
                                    </div>

                                    <div className="space-y-1.5">
                                        <label className="text-xs font-semibold text-text-secondary uppercase">Stock</label>
                                        <input
                                            required
                                            type="number"
                                            min="0"
                                            value={formData.stock_quantity}
                                            onChange={e => setFormData({ ...formData, stock_quantity: e.target.value })}
                                            className="w-full px-3 py-2 bg-bg-surface border border-border-subtle rounded-xl text-text-primary focus:ring-2 focus:ring-brand-cyan/50 outline-none transition-all font-mono"
                                            placeholder="0"
                                        />
                                    </div>

                                    <div className="space-y-1.5">
                                        <label className="text-xs font-semibold text-text-secondary uppercase">Barcode (Opt)</label>
                                        <div className="relative">
                                            <ScanLine className="absolute left-3 top-1/2 -translate-y-1/2 text-text-muted w-4 h-4" />
                                            <input
                                                type="text"
                                                value={formData.barcode}
                                                onChange={e => setFormData({ ...formData, barcode: e.target.value })}
                                                className="w-full pl-9 pr-3 py-2 bg-bg-surface border border-border-subtle rounded-xl text-text-primary focus:ring-2 focus:ring-brand-cyan/50 outline-none transition-all font-mono text-sm"
                                                placeholder="Scanned Code"
                                            />
                                        </div>
                                    </div>
                                </div>

                                {/* Description */}
                                <div className="space-y-1.5">
                                    <label className="text-xs font-semibold text-text-secondary uppercase">Description</label>
                                    <textarea
                                        rows={3}
                                        value={formData.description}
                                        onChange={e => setFormData({ ...formData, description: e.target.value })}
                                        className="w-full px-3 py-2 bg-bg-deep border border-border-subtle rounded-xl text-text-primary focus:ring-2 focus:ring-brand-indigo/50 outline-none transition-all placeholder:text-text-muted/50 resize-none"
                                        placeholder="Product details..."
                                    />
                                </div>

                                {/* Status */}
                                <label className="flex items-center gap-3 p-3 rounded-xl border border-border-subtle bg-bg-deep/30 cursor-pointer hover:bg-bg-deep/50 transition-colors">
                                    <input
                                        type="checkbox"
                                        checked={formData.is_active}
                                        onChange={e => setFormData({ ...formData, is_active: e.target.checked })}
                                        className="w-5 h-5 rounded-md border-border-subtle text-brand-indigo focus:ring-brand-indigo bg-bg-surface"
                                    />
                                    <div>
                                        <span className="text-sm font-semibold text-text-primary block">Active Product</span>
                                        <span className="text-xs text-text-muted">Visible to customers in the app</span>
                                    </div>
                                </label>

                            </form>

                            {/* Footer */}
                            <div className="p-6 border-t border-border-subtle bg-bg-surface-hover/30 flex justify-end gap-3">
                                <button
                                    type="button"
                                    onClick={onClose}
                                    className="px-5 py-2.5 rounded-xl border border-border-subtle text-text-secondary font-medium hover:bg-white/5 transition-all text-sm"
                                >
                                    Cancel
                                </button>
                                <button
                                    onClick={handleSubmit}
                                    disabled={isLoading}
                                    className="px-6 py-2.5 rounded-xl bg-brand-indigo text-white font-semibold hover:bg-brand-indigo-light shadow-lg shadow-brand-indigo/20 transition-all flex items-center gap-2 text-sm disabled:opacity-70 disabled:cursor-not-allowed"
                                >
                                    {isLoading ? <Loader2 className="w-4 h-4 animate-spin" /> : <Save className="w-4 h-4" />}
                                    {isEdit ? 'Save Changes' : 'Create Product'}
                                </button>
                            </div>

                        </Dialog.Panel>
                    </Transition.Child>
                </div>
            </Dialog>
        </Transition>
    );
}

function EditIcon({ size }: { size: number }) {
    return (
        <svg
            xmlns="http://www.w3.org/2000/svg"
            width={size}
            height={size}
            viewBox="0 0 24 24"
            fill="none"
            stroke="currentColor"
            strokeWidth="2"
            strokeLinecap="round"
            strokeLinejoin="round"
        >
            <path d="M17 3a2.828 2.828 0 1 1 4 4L7.5 20.5 2 22l1.5-5.5L17 3z" />
        </svg>
    );
}
