"use client"

import React, { useEffect, useRef } from 'react';

class Particle {
    x: number;
    y: number;
    size: number;
    speedX: number;
    speedY: number;
    life: number;
    initialSize: number;

    constructor(x: number, y: number) {
        this.x = x;
        this.y = y;
        this.size = Math.random() * 5 + 2;
        this.speedX = Math.random() * 2 - 1;
        this.speedY = -Math.random() * 3 - 1;
        this.life = 100;
        this.initialSize = this.size;
    }

    update() {
        this.x += this.speedX;
        this.y += this.speedY;
        this.life -= 1;
        this.size = Math.max(0, this.initialSize * (this.life / 100));
    }
}

// Extracting the core canvas logic to a full-bleed component
const SmokeCardCore = () => {
    const canvasRef = useRef<HTMLCanvasElement>(null);
    const particlesRef = useRef<Particle[]>([]);
    const mousePosRef = useRef({ x: 0, y: 0 });
    const animationFrameRef = useRef<number>();

    useEffect(() => {
        const canvas = canvasRef.current;
        if (!canvas) return;

        const ctx = canvas.getContext('2d');
        if (!ctx) return;

        const animate = () => {
            ctx.clearRect(0, 0, canvas.width, canvas.height);

            particlesRef.current = particlesRef.current
                .filter(particle => particle.life > 0 && particle.size > 0)
                .map(particle => {
                    particle.update();
                    if (particle.size > 0) {
                        const opacity = particle.life / 100;
                        ctx.fillStyle = `rgba(180, 180, 180, ${opacity * 0.8})`; // slightly brighter smoke
                        ctx.beginPath();
                        ctx.arc(particle.x, particle.y, particle.size * 2, 0, Math.PI * 2); // slightly larger particles
                        ctx.fill();
                    }
                    return particle;
                });

            if (mousePosRef.current.x !== 0 && mousePosRef.current.y !== 0) {
                for (let i = 0; i < 3; i++) { // more particles
                    particlesRef.current.push(
                        new Particle(
                            mousePosRef.current.x + (Math.random() * 20 - 10),
                            mousePosRef.current.y + (Math.random() * 20 - 10)
                        )
                    );
                }
            }

            animationFrameRef.current = requestAnimationFrame(animate);
        };

        const updateCanvasSize = () => {
            const rect = canvas.getBoundingClientRect();
            canvas.width = rect.width;
            canvas.height = rect.height;
        };

        updateCanvasSize();
        window.addEventListener('resize', updateCanvasSize);
        animate();

        return () => {
            window.removeEventListener('resize', updateCanvasSize);
            if (animationFrameRef.current) {
                cancelAnimationFrame(animationFrameRef.current);
            }
        };
    }, []);

    const handleMouseMove = (e: React.MouseEvent<HTMLCanvasElement>) => {
        const rect = canvasRef.current?.getBoundingClientRect();
        if (!rect) return;
        mousePosRef.current = {
            x: e.clientX - rect.left,
            y: e.clientY - rect.top
        };
    };

    const handleMouseLeave = () => {
        mousePosRef.current = { x: 0, y: 0 };
    };

    return (
        <canvas
            ref={canvasRef}
            onMouseMove={handleMouseMove}
            onMouseLeave={handleMouseLeave}
            className="w-full h-full cursor-default"
        />
    );
};

export function SmokeCardDemo() {
    return (
        <section className="relative w-full h-[600px] md:h-[800px] overflow-hidden border-t border-border-subtle group">
            {/* Background Image */}
            <div
                className="absolute inset-0 bg-cover bg-center bg-no-repeat opacity-60 mix-blend-luminosity grayscale group-hover:grayscale-0 transition-all duration-1000"
                style={{ backgroundImage: 'url(/hero_lifestyle_2.png)' }}
            />

            {/* Gradient Overlay for blending */}
            <div className="absolute inset-0 bg-gradient-to-t from-bg-deep via-bg-deep/40 to-transparent z-10" />
            <div className="absolute inset-0 bg-gradient-to-r from-bg-deep/80 via-transparent to-bg-deep/80 z-10" />

            {/* Smoke Canvas directly mounted as full bleed */}
            <div className="absolute inset-0 z-20 mix-blend-screen opacity-50">
                <SmokeCardCore />
            </div>

            {/* Optional Overlay Content (Central CTA/Message) */}
            <div className="absolute inset-0 z-30 flex flex-col items-center justify-center p-6 text-center pointer-events-none">
                <h2 className="text-5xl md:text-8xl font-bold tracking-tighter text-white drop-shadow-2xl mix-blend-overlay opacity-80 uppercase">
                    Invisible Checkout.
                </h2>
                <p className="mt-6 text-white/50 text-xl md:text-3xl font-light tracking-wide mix-blend-overlay">
                    Feel the magic.
                </p>
            </div>
        </section>
    );
}
