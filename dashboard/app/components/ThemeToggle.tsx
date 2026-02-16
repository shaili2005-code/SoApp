'use client';

import { useTheme } from './ThemeProvider';
import { Sun, Moon } from 'lucide-react';
import { motion, AnimatePresence } from 'framer-motion';

export default function ThemeToggle({ className = '' }: { className?: string }) {
    const { theme, toggleTheme } = useTheme();

    return (
        <motion.button
            onClick={toggleTheme}
            whileHover={{ scale: 1.05 }}
            whileTap={{ scale: 0.95 }}
            className={`relative w-10 h-10 rounded-full border border-border-default bg-bg-surface hover:bg-bg-surface-hover hover:border-brand-cyan/30 flex items-center justify-center overflow-hidden transition-colors shadow-sm ${className}`}
            aria-label={`Switch to ${theme === 'dark' ? 'light' : 'dark'} mode`}
        >
            <AnimatePresence mode="wait" initial={false}>
                <motion.div
                    key={theme}
                    initial={{ y: -20, opacity: 0, rotate: -90 }}
                    animate={{ y: 0, opacity: 1, rotate: 0 }}
                    exit={{ y: 20, opacity: 0, rotate: 90 }}
                    transition={{ duration: 0.2, ease: "easeInOut" }}
                >
                    {theme === 'dark' ? (
                        <Sun size={18} className="text-brand-cyan" />
                    ) : (
                        <Moon size={18} className="text-brand-indigo" />
                    )}
                </motion.div>
            </AnimatePresence>

            {/* Subtle Glow Effect on Hover via CSS/framer can be added here if needed */}
        </motion.button>
    );
}
