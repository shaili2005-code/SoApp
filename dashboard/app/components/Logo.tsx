'use client';

import Image from 'next/image';
import Link from 'next/link';
import { cn } from '@/lib/utils';

interface LogoProps {
    className?: string;
    collapsed?: boolean;
    linkTo?: string;
    size?: 'sm' | 'md' | 'lg' | 'xl' | '2xl';
    asLink?: boolean;
}

export default function Logo({ className, collapsed = false, linkTo = '/', size = 'md', asLink = true }: LogoProps) {
    // Logo.png is a wide text logo (1024x567), render at proper aspect ratio
    const sizes = {
        sm: { width: 80, height: 44 },
        md: { width: 100, height: 55 },
        lg: { width: 120, height: 66 },
        xl: { width: 140, height: 77 },
        '2xl': { width: 170, height: 94 },
    };

    const s = sizes[size];

    const content = (
        <Image
            src="/logo.png"
            alt="SoApp"
            width={s.width}
            height={s.height}
            className="shrink-0 select-none object-contain brightness-110 contrast-110 drop-shadow-[0_0_8px_rgba(14,165,233,0.4)]"
            priority
        />
    );

    if (!asLink) {
        return (
            <div className={cn('flex items-center group', className)}>
                {content}
            </div>
        );
    }

    return (
        <Link href={linkTo} className={cn('flex items-center group', className)}>
            {content}
        </Link>
    );
}

