'use client';

import { useState, useEffect, useCallback } from 'react';
import { Search, MessageSquare, Send, MoreVertical, Loader2, AlertTriangle, RefreshCw } from 'lucide-react';
import StatusBadge from '@/app/components/StatusBadge';
import { motion } from 'framer-motion';
import api from '@/lib/axios';
import { toast } from 'react-hot-toast';

interface TicketMessage {
    id: string;
    ticket_id: string;
    sender_id: string;
    message: string;
    created_at: string;
}

interface SupportTicket {
    id: string;
    subject: string;
    user_id: string;
    user_name?: string;
    user_email?: string;
    status: 'open' | 'in_progress' | 'resolved' | 'closed';
    priority: 'low' | 'medium' | 'high' | 'critical';
    category?: string;
    created_at: string;
    updated_at?: string;
    admin_notes?: string;
    messages?: TicketMessage[];
}

function timeAgo(dateStr: string): string {
    const diff = Date.now() - new Date(dateStr).getTime();
    const mins = Math.floor(diff / 60000);
    if (mins < 60) return `${mins}m ago`;
    const hrs = Math.floor(mins / 60);
    if (hrs < 24) return `${hrs}h ago`;
    const days = Math.floor(hrs / 24);
    return `${days}d ago`;
}

export default function AdminSupportPage() {
    const [tickets, setTickets] = useState<SupportTicket[]>([]);
    const [selectedTicket, setSelectedTicket] = useState<SupportTicket | null>(null);
    const [isLoading, setIsLoading] = useState(true);
    const [error, setError] = useState('');
    const [replyText, setReplyText] = useState('');
    const [isSending, setIsSending] = useState(false);
    const [isUpdatingStatus, setIsUpdatingStatus] = useState(false);
    const [searchQuery, setSearchQuery] = useState('');
    const [statusFilter, setStatusFilter] = useState<string>('');

    const fetchTickets = useCallback(async () => {
        setIsLoading(true);
        setError('');
        try {
            const params: Record<string, string> = {};
            if (statusFilter) params.status = statusFilter;
            const res = await api.get('/admin/support/', { params });
            const data: SupportTicket[] = Array.isArray(res.data) ? res.data : [];
            setTickets(data);

            // If selected ticket was refreshed, update it
            if (selectedTicket) {
                const updated = data.find(t => t.id === selectedTicket.id);
                if (updated) setSelectedTicket(updated);
            }
        } catch (err: unknown) {
            const msg = err instanceof Error ? err.message : 'Failed to load tickets';
            setError(msg);
        } finally {
            setIsLoading(false);
        }
    }, [statusFilter, selectedTicket]);

    useEffect(() => {
        fetchTickets();
        // eslint-disable-next-line react-hooks/exhaustive-deps
    }, [statusFilter]);

    const handleSelectTicket = async (ticket: SupportTicket) => {
        // Fetch full detail with messages
        try {
            const res = await api.get(`/admin/support/${ticket.id}`);
            setSelectedTicket(res.data);
        } catch {
            // Fallback to list data
            setSelectedTicket(ticket);
        }
    };

    const handleSendReply = async () => {
        if (!selectedTicket || !replyText.trim()) return;
        setIsSending(true);
        try {
            await api.post(`/admin/support/${selectedTicket.id}/reply`, {
                message: replyText.trim(),
            });
            setReplyText('');
            toast.success('Reply sent');
            // Refresh ticket detail
            const res = await api.get(`/admin/support/${selectedTicket.id}`);
            setSelectedTicket(res.data);
            // Also refresh list to update status
            fetchTickets();
        } catch (err: unknown) {
            const msg = err instanceof Error ? err.message : 'Failed to send reply';
            toast.error(msg);
        } finally {
            setIsSending(false);
        }
    };

    const handleStatusChange = async (newStatus: string) => {
        if (!selectedTicket) return;
        setIsUpdatingStatus(true);
        try {
            const res = await api.patch(`/admin/support/${selectedTicket.id}`, {
                status: newStatus,
            });
            setSelectedTicket(res.data);
            toast.success(`Ticket marked as ${newStatus.replace('_', ' ')}`);
            fetchTickets();
        } catch (err: unknown) {
            const msg = err instanceof Error ? err.message : 'Failed to update status';
            toast.error(msg);
        } finally {
            setIsUpdatingStatus(false);
        }
    };

    const filteredTickets = tickets.filter(t => {
        if (!searchQuery) return true;
        const q = searchQuery.toLowerCase();
        return (
            t.subject.toLowerCase().includes(q) ||
            t.id.toLowerCase().includes(q) ||
            (t.user_name && t.user_name.toLowerCase().includes(q)) ||
            (t.user_email && t.user_email.toLowerCase().includes(q))
        );
    });

    if (error && !tickets.length) {
        return (
            <div className="flex items-center justify-center min-h-[50vh]">
                <div className="text-center p-8 bg-bg-surface border border-danger/20 rounded-2xl max-w-md">
                    <AlertTriangle className="w-12 h-12 text-danger mx-auto mb-4" />
                    <h3 className="text-lg font-bold text-text-primary mb-2">Failed to load tickets</h3>
                    <p className="text-text-secondary text-sm mb-6">{error}</p>
                    <button onClick={fetchTickets} className="px-6 py-2.5 rounded-xl bg-brand-indigo text-white font-semibold">
                        Retry
                    </button>
                </div>
            </div>
        );
    }

    return (
        <div className="flex h-[calc(100vh-120px)] gap-6 max-w-7xl mx-auto">
            {/* LEFT COLUMN: Ticket List */}
            <div className="w-1/3 flex flex-col bg-bg-surface border border-border-subtle rounded-[var(--radius-xl)] overflow-hidden shadow-sm">
                <div className="p-4 border-b border-border-subtle bg-bg-surface space-y-3">
                    <div className="flex items-center justify-between">
                        <h2 className="text-lg font-bold text-text-primary">Support Tickets</h2>
                        <button
                            onClick={fetchTickets}
                            className="p-1.5 rounded-lg text-text-muted hover:text-text-primary hover:bg-bg-surface-hover transition-colors"
                            title="Refresh"
                        >
                            <RefreshCw size={14} className={isLoading ? 'animate-spin' : ''} />
                        </button>
                    </div>
                    <div className="relative">
                        <Search className="absolute left-3 top-1/2 -translate-y-1/2 text-text-muted w-4 h-4" />
                        <input
                            type="text"
                            placeholder="Search tickets..."
                            value={searchQuery}
                            onChange={(e) => setSearchQuery(e.target.value)}
                            className="w-full pl-9 pr-4 py-2 bg-bg-deep border border-border-subtle rounded-lg text-sm focus:outline-none focus:ring-2 focus:ring-brand-indigo/20 transition-all"
                        />
                    </div>
                    <select
                        value={statusFilter}
                        onChange={(e) => setStatusFilter(e.target.value)}
                        className="w-full px-3 py-2 bg-bg-deep border border-border-subtle rounded-lg text-sm focus:outline-none focus:ring-2 focus:ring-brand-indigo/20"
                    >
                        <option value="">All Status</option>
                        <option value="open">Open</option>
                        <option value="in_progress">In Progress</option>
                        <option value="resolved">Resolved</option>
                        <option value="closed">Closed</option>
                    </select>
                </div>

                <div className="flex-1 overflow-y-auto p-2 space-y-1">
                    {isLoading ? (
                        <div className="flex flex-col items-center justify-center py-12">
                            <Loader2 className="w-6 h-6 animate-spin text-brand-indigo mb-2" />
                            <span className="text-text-muted text-xs">Loading tickets…</span>
                        </div>
                    ) : filteredTickets.length === 0 ? (
                        <div className="flex flex-col items-center justify-center py-12 text-center px-4">
                            <MessageSquare className="w-10 h-10 text-text-muted/20 mb-3" />
                            <p className="text-text-secondary text-sm font-medium">No tickets found</p>
                            <p className="text-text-muted text-xs mt-1">
                                {searchQuery || statusFilter ? 'Try adjusting your filters.' : 'No support tickets have been submitted yet.'}
                            </p>
                        </div>
                    ) : (
                        filteredTickets.map((ticket) => (
                            <div
                                key={ticket.id}
                                onClick={() => handleSelectTicket(ticket)}
                                className={`p-3 rounded-lg cursor-pointer transition-all border ${
                                    selectedTicket?.id === ticket.id
                                        ? 'bg-brand-indigo/5 border-brand-indigo/20 shadow-sm'
                                        : 'bg-transparent border-transparent hover:bg-bg-surface-hover'
                                }`}
                            >
                                <div className="flex justify-between items-start mb-1">
                                    <span className={`text-xs font-mono font-medium ${
                                        selectedTicket?.id === ticket.id ? 'text-brand-indigo' : 'text-text-muted'
                                    }`}>
                                        #{ticket.id.substring(0, 8)}
                                    </span>
                                    <span className="text-[10px] text-text-secondary">{timeAgo(ticket.created_at)}</span>
                                </div>
                                <h3 className={`text-sm font-medium mb-1 line-clamp-1 ${
                                    selectedTicket?.id === ticket.id ? 'text-text-primary' : 'text-text-secondary'
                                }`}>
                                    {ticket.subject}
                                </h3>
                                <div className="flex items-center justify-between mt-2">
                                    <div className="flex items-center gap-2">
                                        <div className="w-5 h-5 rounded-full bg-gradient-to-br from-gray-500 to-gray-600 flex items-center justify-center text-[8px] text-white">
                                            {(ticket.user_name || ticket.user_email || '?').charAt(0).toUpperCase()}
                                        </div>
                                        <span className="text-xs text-text-muted truncate max-w-[120px]">
                                            {ticket.user_name || ticket.user_email || 'Unknown'}
                                        </span>
                                    </div>
                                    <div className={`w-2 h-2 rounded-full ${
                                        ticket.priority === 'critical' ? 'bg-danger animate-pulse' :
                                        ticket.priority === 'high' ? 'bg-warning' :
                                        ticket.priority === 'medium' ? 'bg-brand-cyan' :
                                        'bg-success'
                                    }`} title={`Priority: ${ticket.priority}`} />
                                </div>
                            </div>
                        ))
                    )}
                </div>
            </div>

            {/* RIGHT COLUMN: Detail Panel */}
            <div className="flex-1 flex flex-col bg-bg-surface border border-border-subtle rounded-[var(--radius-xl)] overflow-hidden shadow-sm">
                {selectedTicket ? (
                    <>
                        <div className="p-6 border-b border-border-subtle flex justify-between items-start bg-bg-surface">
                            <div>
                                <div className="flex items-center gap-3 mb-2">
                                    <h2 className="text-xl font-bold text-text-primary">{selectedTicket.subject}</h2>
                                    <StatusBadge variant={
                                        selectedTicket.status === 'open' ? 'warning' :
                                        selectedTicket.status === 'in_progress' ? 'info' :
                                        selectedTicket.status === 'resolved' ? 'active' :
                                        'inactive'
                                    }>
                                        {selectedTicket.status.replace('_', ' ')}
                                    </StatusBadge>
                                </div>
                                <div className="flex items-center gap-4 text-sm text-text-secondary">
                                    <span><span className="text-text-muted">From:</span> {selectedTicket.user_name || selectedTicket.user_email || 'Unknown'}</span>
                                    {selectedTicket.category && (
                                        <span><span className="text-text-muted">Category:</span> {selectedTicket.category}</span>
                                    )}
                                    <span><span className="text-text-muted">Priority:</span> {selectedTicket.priority}</span>
                                </div>
                            </div>
                        </div>

                        <div className="flex-1 overflow-y-auto p-6 space-y-6 bg-bg-deep/30">
                            {!selectedTicket.messages || selectedTicket.messages.length === 0 ? (
                                <div className="flex flex-col items-center justify-center h-full text-text-muted opacity-50">
                                    <MessageSquare size={48} className="mb-4" />
                                    <p>No messages yet. Send a reply below.</p>
                                </div>
                            ) : (
                                selectedTicket.messages.map((msg) => {
                                    const isAdmin = msg.sender_id !== selectedTicket.user_id;
                                    return (
                                        <div key={msg.id} className={`flex flex-col ${isAdmin ? 'items-end' : 'items-start'}`}>
                                            <div className={`max-w-[80%] p-4 rounded-2xl ${
                                                isAdmin
                                                    ? 'bg-brand-indigo text-white rounded-tr-none'
                                                    : 'bg-bg-surface border border-border-subtle rounded-tl-none'
                                            }`}>
                                                <p className="text-sm leading-relaxed">{msg.message}</p>
                                            </div>
                                            <span className="text-[10px] text-text-muted mt-1 px-1">
                                                {isAdmin ? 'Admin' : (selectedTicket.user_name || 'User')} • {timeAgo(msg.created_at)}
                                            </span>
                                        </div>
                                    );
                                })
                            )}
                        </div>

                        <div className="p-4 border-t border-border-subtle bg-bg-surface">
                            <div className="relative">
                                <textarea
                                    value={replyText}
                                    onChange={(e) => setReplyText(e.target.value)}
                                    placeholder="Type your reply..."
                                    className="w-full pl-4 pr-12 py-3 bg-bg-deep border border-border-subtle rounded-xl focus:outline-none focus:ring-2 focus:ring-brand-indigo/20 min-h-[50px] resize-none text-sm"
                                    onKeyDown={(e) => {
                                        if (e.key === 'Enter' && !e.shiftKey) {
                                            e.preventDefault();
                                            handleSendReply();
                                        }
                                    }}
                                />
                                <button
                                    onClick={handleSendReply}
                                    disabled={!replyText.trim() || isSending}
                                    className="absolute right-2 bottom-2 p-2 bg-brand-indigo text-white rounded-lg hover:bg-brand-indigo/80 disabled:opacity-50 transition-all shadow-md shadow-brand-indigo/20"
                                >
                                    {isSending ? <Loader2 size={16} className="animate-spin" /> : <Send size={16} />}
                                </button>
                            </div>
                            <div className="flex items-center justify-end mt-3">
                                <div className="flex items-center gap-2">
                                    <span className="text-xs text-text-muted">Status:</span>
                                    <select
                                        value={selectedTicket.status}
                                        onChange={(e) => handleStatusChange(e.target.value)}
                                        disabled={isUpdatingStatus}
                                        className="bg-bg-surface-hover border border-border-subtle rounded-lg text-xs px-2 py-1 focus:outline-none disabled:opacity-50"
                                    >
                                        <option value="open">Open</option>
                                        <option value="in_progress">In Progress</option>
                                        <option value="resolved">Resolved</option>
                                        <option value="closed">Closed</option>
                                    </select>
                                </div>
                            </div>
                        </div>
                    </>
                ) : (
                    <div className="flex flex-col items-center justify-center h-full text-text-muted">
                        <MessageSquare size={48} className="mb-4 opacity-20" />
                        <p className="text-sm">Select a ticket to view details</p>
                    </div>
                )}
            </div>
        </div>
    );
}
