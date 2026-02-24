'use client';

import Image from 'next/image';
import Link from 'next/link';
import { cn } from '@/lib/utils';

interface LogoProps {
    className?: string;
    collapsed?: boolean;
    linkTo?: string;
    size?: 'sm' | 'md' | 'lg' | 'xl';
    asLink?: boolean;
}

export default function Logo({ className, collapsed = false, linkTo = '/', size = 'md', asLink = true }: LogoProps) {
    const sizes = {
        sm: { img: 28, text: 'text-lg', gap: 'gap-2' },
        md: { img: 36, text: 'text-xl', gap: 'gap-2.5' },
        lg: { img: 44, text: 'text-2xl', gap: 'gap-3' },
        xl: { img: 52, text: 'text-3xl', gap: 'gap-3' },
    };

    const s = sizes[size];

    const content = (
        <>
            <Image
                src="/logo.png"
                alt="SoApp"
                width={s.img}
                height={s.img}
                className="shrink-0 select-none drop-shadow-md"
                priority
            />
            {!collapsed && (
                <span className={cn(
                    s.text,
                    'font-black tracking-tight select-none',
                    'bg-gradient-to-r from-[#6366F1] via-[#22D3EE] to-[#6366F1] bg-clip-text text-transparent'
                )}>
                    SoApp
                </span>
            )}
        </>
    );

    if (!asLink) {
        return (
            <div className={cn('flex items-center', s.gap, 'group', className)}>
                {content}
            </div>
        );
    }

    return (
        <Link href={linkTo} className={cn('flex items-center', s.gap, 'group', className)}>
            {content}
        </Link>
    );
}
