import { cn } from '@/lib/utils';

export default function Logo({ className, iconOnly = false }: { className?: string, iconOnly?: boolean }) {
    return (
        <div className={cn("flex items-center gap-2 font-bold tracking-tight select-none", className)}>
            <div className="relative w-8 h-8 flex items-center justify-center">
                <svg
                    viewBox="0 0 32 32"
                    fill="none"
                    xmlns="http://www.w3.org/2000/svg"
                    className="w-full h-full drop-shadow-[0_0_15px_rgba(14,165,233,0.3)]"
                >
                    <defs>
                        <linearGradient id="gradient-logo" x1="4" y1="2" x2="28" y2="30" gradientUnits="userSpaceOnUse">
                            <stop stopColor="#0EA5E9" /> {/* Sky-500 */}
                            <stop offset="1" stopColor="#10B981" /> {/* Emerald-500 */}
                        </linearGradient>
                    </defs>

                    {/* Main A Shape */}
                    <path
                        d="M16 2L6 28H12L14 22H18L20 28H26L16 2Z"
                        fill="white"
                        className="dark:fill-white fill-slate-900"
                    />

                    {/* Lightning Bolt Cutout/Overlay */}
                    <path
                        d="M19 11L13 18H16L14.5 24L20.5 16H17.5L19 11Z"
                        fill="url(#gradient-logo)"
                        stroke="var(--color-bg-deep)"
                        strokeWidth="1.5"
                        strokeLinejoin="round"
                    />
                </svg>
            </div>
            {!iconOnly && (
                <span className="text-xl text-text-primary font-extrabold tracking-tighter">
                    So<span className="text-transparent bg-clip-text bg-gradient-to-r from-sky-400 to-emerald-400">App</span>
                </span>
            )}
        </div>
    );
}
