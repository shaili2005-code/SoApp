'use client';

import { useState } from 'react';
import { Search, Filter, CheckCircle, Clock, AlertCircle, MessageSquare, Send, MoreVertical, Archive } from 'lucide-react';
import StatusBadge from '@/app/components/StatusBadge';
import { motion, AnimatePresence } from 'framer-motion';

// Mock Data
const mockTickets = [
    {
        id: 'TCK-9921',
        subject: 'Payment failed but amount deducted',
        user: 'Rahul Sharma',
        status: 'open',
        priority: 'high',
        category: 'Payment',
        date: '2 hrs ago',
        messages: [
            { id: 1, sender: 'Rahul Sharma', text: 'I tried to pay for order #9921 but it failed. Money is gone from bank.', time: '10:30 AM' },
        ]
    },
    {
        id: 'TCK-8821',
        subject: 'Wrong item received in order',
        user: 'Priya Singh',
        status: 'in_progress',
        priority: 'medium',
        category: 'Order',
        date: '5 hrs ago',
        messages: [
            { id: 1, sender: 'Priya Singh', text: 'I ordered Green Tea but got Black Tea.', time: '08:15 AM' },
            { id: 2, sender: 'Admin', text: 'Sorry about that! We are checking with the store.', time: '09:00 AM' },
        ]
    },
    {
        id: 'TCK-1102',
        subject: 'App crashes on login',
        user: 'Amit Verma',
        status: 'open',
        priority: 'critical',
        category: 'Technical',
        date: '1 day ago',
        messages: [
            { id: 1, sender: 'Amit Verma', text: 'Every time I open the app it crashes.', time: 'Yesterday' },
        ]
    },
    {
        id: 'TCK-5541',
        subject: 'Refund status inquiry',
        user: 'Sneha Gupta',
        status: 'resolved',
        priority: 'low',
        category: 'Payment',
        date: '2 days ago',
        messages: []
    },
];

export default function AdminSupportPage() {
    const [selectedTicket, setSelectedTicket] = useState<typeof mockTickets[0] | null>(mockTickets[0]);
    const [replyText, setReplyText] = useState('');

    return (
        <div className="flex h-[calc(100vh-120px)] gap-6 max-w-7xl mx-auto">
            {/* LEFT COLUMN: Ticket List */}
            <div className="w-1/3 flex flex-col bg-bg-surface border border-border-subtle rounded-[var(--radius-xl)] overflow-hidden shadow-sm">
                {/* Header */}
                <div className="p-4 border-b border-border-subtle bg-bg-surface">
                    <h2 className="text-lg font-bold text-text-primary mb-3">Support Tickets</h2>
                    <div className="relative">
                        <Search className="absolute left-3 top-1/2 -translate-y-1/2 text-text-muted w-4 h-4" />
                        <input
                            type="text"
                            placeholder="Search tickets..."
                            className="w-full pl-9 pr-4 py-2 bg-bg-deep border border-border-subtle rounded-lg text-sm focus:outline-none focus:ring-2 focus:ring-brand-indigo/20 transition-all"
                        />
                    </div>
                </div>

                {/* List */}
                <div className="flex-1 overflow-y-auto p-2 space-y-1">
                    {mockTickets.map((ticket) => (
                        <div
                            key={ticket.id}
                            onClick={() => setSelectedTicket(ticket)}
                            className={`p-3 rounded-lg cursor-pointer transition-all border ${selectedTicket?.id === ticket.id
                                    ? 'bg-brand-indigo/5 border-brand-indigo/20 shadow-sm'
                                    : 'bg-transparent border-transparent hover:bg-bg-surface-hover'
                                }`}
                        >
                            <div className="flex justify-between items-start mb-1">
                                <span className={`text-xs font-mono font-medium ${selectedTicket?.id === ticket.id ? 'text-brand-indigo' : 'text-text-muted'}`}>
                                    {ticket.id}
                                </span>
                                <span className="text-[10px] text-text-secondary">{ticket.date}</span>
                            </div>
                            <h3 className={`text-sm font-medium mb-1 line-clamp-1 ${selectedTicket?.id === ticket.id ? 'text-text-primary' : 'text-text-secondary'}`}>
                                {ticket.subject}
                            </h3>
                            <div className="flex items-center justify-between mt-2">
                                <div className="flex items-center gap-2">
                                    <div className="w-5 h-5 rounded-full bg-gradient-to-br from-gray-500 to-gray-600 flex items-center justify-center text-[8px] text-white">
                                        {ticket.user.charAt(0)}
                                    </div>
                                    <span className="text-xs text-text-muted">{ticket.user}</span>
                                </div>
                                <div className={`w-2 h-2 rounded-full ${ticket.priority === 'critical' ? 'bg-danger animate-pulse' :
                                        ticket.priority === 'high' ? 'bg-warning' :
                                            'bg-success'
                                    }`} title={`Priority: ${ticket.priority}`} />
                            </div>
                        </div>
                    ))}
                </div>
            </div>

            {/* RIGHT COLUMN: Detail Panel */}
            <div className="flex-1 flex flex-col bg-bg-surface border border-border-subtle rounded-[var(--radius-xl)] overflow-hidden shadow-sm">
                {selectedTicket ? (
                    <>
                        {/* Header */}
                        <div className="p-6 border-b border-border-subtle flex justify-between items-start bg-bg-surface">
                            <div>
                                <div className="flex items-center gap-3 mb-2">
                                    <h2 className="text-xl font-bold text-text-primary">{selectedTicket.subject}</h2>
                                    <StatusBadge variant={selectedTicket.status === 'open' ? 'warning' : selectedTicket.status === 'in_progress' ? 'info' : 'active'}>
                                        {selectedTicket.status.replace('_', ' ')}
                                    </StatusBadge>
                                </div>
                                <div className="flex items-center gap-4 text-sm text-text-secondary">
                                    <span className="flex items-center gap-1"><span className="text-text-muted">From:</span> {selectedTicket.user}</span>
                                    <span className="flex items-center gap-1"><span className="text-text-muted">Category:</span> {selectedTicket.category}</span>
                                </div>
                            </div>
                            <button className="p-2 hover:bg-bg-surface-hover rounded-lg text-text-muted transition-colors">
                                <MoreVertical size={18} />
                            </button>
                        </div>

                        {/* Messages Area */}
                        <div className="flex-1 overflow-y-auto p-6 space-y-6 bg-bg-deep/30">
                            {selectedTicket.messages.length === 0 ? (
                                <div className="flex flex-col items-center justify-center h-full text-text-muted opacity-50">
                                    <MessageSquare size={48} className="mb-4" />
                                    <p>No messages yet.</p>
                                </div>
                            ) : (
                                selectedTicket.messages.map((msg) => (
                                    <div key={msg.id} className={`flex flex-col ${msg.sender === 'Admin' ? 'items-end' : 'items-start'}`}>
                                        <div className={`max-w-[80%] p-4 rounded-2xl ${msg.sender === 'Admin'
                                                ? 'bg-brand-indigo text-white rounded-tr-none'
                                                : 'bg-bg-surface border border-border-subtle rounded-tl-none'
                                            }`}>
                                            <p className="text-sm leading-relaxed">{msg.text}</p>
                                        </div>
                                        <span className="text-[10px] text-text-muted mt-1 px-1">
                                            {msg.sender} • {msg.time}
                                        </span>
                                    </div>
                                ))
                            )}
                        </div>

                        {/* Reply Box */}
                        <div className="p-4 border-t border-border-subtle bg-bg-surface">
                            <div className="relative">
                                <textarea
                                    value={replyText}
                                    onChange={(e) => setReplyText(e.target.value)}
                                    placeholder="Type your reply..."
                                    className="w-full pl-4 pr-12 py-3 bg-bg-deep border border-border-subtle rounded-xl focus:outline-none focus:ring-2 focus:ring-brand-indigo/20 min-h-[50px] resize-none"
                                />
                                <button
                                    disabled={!replyText.trim()}
                                    className="absolute right-2 bottom-2 p-2 bg-brand-indigo text-white rounded-lg hover:bg-brand-indigo-light disabled:opacity-50 disabled:hover:bg-brand-indigo transition-all shadow-md shadow-brand-indigo/20"
                                >
                                    <Send size={16} />
                                </button>
                            </div>
                            <div className="flex items-center gap-4 mt-3">
                                <button className="text-xs font-medium text-text-secondary hover:text-text-primary transition-colors">
                                    + Add Internal Note
                                </button>
                                <div className="ml-auto flex items-center gap-2">
                                    <span className="text-xs text-text-muted">Status:</span>
                                    <select className="bg-bg-surface-hover border border-border-subtle rounded-lg text-xs px-2 py-1 focus:outline-none">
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
                        <p>Select a ticket to view details</p>
                    </div>
                )}
            </div>
        </div>
    );
}
