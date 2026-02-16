'use client';

interface MiniChartProps {
    data: number[];
    color?: string;
    height?: number;
    width?: number;
}

export default function MiniChart({ data, color = '#38BDF8', height = 40, width = 100 }: MiniChartProps) {
    const max = Math.max(...data);
    const min = Math.min(...data);
    const range = max - min || 1;
    const stepX = width / (data.length - 1);

    // Generate path for the line
    const points = data.map((val, i) => {
        const x = i * stepX;
        const y = height - ((val - min) / range) * height; // Invert Y because SVG origin is top-left
        return `${x},${y}`;
    }).join(' ');

    // Generate path for the filled area (close the loop)
    const areaPath = `${points} ${width},${height} 0,${height}`;

    return (
        <svg width="100%" height={height} viewBox={`0 0 ${width} ${height}`} className="overflow-hidden">
            <defs>
                <linearGradient id={`gradient-${color}`} x1="0" x2="0" y1="0" y2="1">
                    <stop offset="0%" stopColor={color} stopOpacity="0.2" />
                    <stop offset="100%" stopColor={color} stopOpacity="0" />
                </linearGradient>
            </defs>

            {/* Area Fill */}
            <path
                d={`M ${areaPath} Z`}
                fill={`url(#gradient-${color})`}
                stroke="none"
            />

            {/* Line Stroke */}
            <path
                d={`M ${points}`}
                fill="none"
                stroke={color}
                strokeWidth="2"
                strokeLinecap="round"
                strokeLinejoin="round"
            />
        </svg>
    );
}
