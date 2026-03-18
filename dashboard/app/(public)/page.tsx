'use client';

import { motion, useScroll, useTransform, AnimatePresence } from 'framer-motion';
import Image from 'next/image';
import Link from 'next/link';
import { useState, useEffect } from 'react';
import {
  Zap,
  ShieldCheck,
  ArrowRight,
  Nfc,
  QrCode,
  ShoppingCart,
  DoorOpen,
  Play,
  Smartphone,
  LayoutDashboard,
  Check,
  ChevronRight
} from 'lucide-react';
import Logo from '@/app/components/Logo';
import ThemeToggle from '@/app/components/ThemeToggle';
import { GlowingEffect } from '@/components/ui/glowing-effect';
import { SmokeCardDemo } from '@/components/ui/smoke-card';
import FluidCursorEffect from '@/components/ui/smokey-cursor-effect';
import { HeroGeometric } from '@/components/ui/shape-landing-hero';
import { ShootingStars } from '@/components/ui/shooting-stars';
import { cn } from '@/lib/utils';

/* ─── Assets ─── */
const heroImages = [
  '/hero_lifestyle_1.png',      // Girl Scanning
  '/feature_smart_shopping.png', // Scanning Context
  '/hero_lifestyle_2.png',      // FaceID
  '/hero_store_realistic.png',  // Realistic Store Interior (Replaced)
  '/customer_journey_exit.png'  // Store Interior
];

/* ─── Motion Variants ─── */
const fadeInUp = {
  hidden: { opacity: 0, y: 30 },
  visible: (i: number = 0) => ({
    opacity: 1,
    y: 0,
    transition: {
      duration: 0.8,
      delay: i * 0.1,
      ease: [0.22, 1, 0.36, 1] as [number, number, number, number]
    }
  })
};

const staggerContainer = {
  hidden: { opacity: 0 },
  visible: {
    opacity: 1,
    transition: {
      staggerChildren: 0.1
    }
  }
};

/* ─── Components ─── */

function BackgroundGlow() {
  return (
    <div className="absolute inset-0 overflow-hidden pointer-events-none select-none">
      <div
        className="absolute top-[-20%] left-[-10%] w-[80vw] h-[80vw] rounded-full mix-blend-screen opacity-[0.12] dark:opacity-[0.15] animate-pulse-slow"
        style={{
          background: 'radial-gradient(circle, var(--color-brand-cyan-glow), transparent 70%)',
          filter: 'blur(120px)',
        }}
      />
      <div
        className="absolute bottom-[-10%] right-[-10%] w-[60vw] h-[60vw] rounded-full mix-blend-screen opacity-[0.1] dark:opacity-[0.12]"
        style={{
          background: 'radial-gradient(circle, var(--color-brand-indigo-glow), transparent 70%)',
          filter: 'blur(120px)',
        }}
      />
      <div
        className="absolute inset-0 opacity-[0.03] dark:opacity-[0.05]"
        style={{
          backgroundImage: `linear-gradient(var(--color-text-muted) 1px, transparent 1px),
                            linear-gradient(90deg, var(--color-text-muted) 1px, transparent 1px)`,
          backgroundSize: '100px 100px',
        }}
      />
    </div>
  );
}

function Navbar() {
  const { scrollY } = useScroll();
  const [isScrolled, setIsScrolled] = useState(false);

  useTransform(scrollY, (value) => {
    if (value > 20 && !isScrolled) setIsScrolled(true);
    if (value <= 20 && isScrolled) setIsScrolled(false);
    return value;
  });

  return (
    <motion.nav
      initial={{ y: -100 }}
      animate={{ y: 0 }}
      transition={{ duration: 0.8, ease: [0.19, 1, 0.22, 1] }}
      className={`fixed top-0 left-0 right-0 z-50 transition-all duration-300 border-b ${isScrolled
        ? 'bg-bg-deep/85 backdrop-blur-xl border-border-subtle py-3 shadow-lg shadow-black/5'
        : 'bg-transparent border-transparent py-5'
        }`}
    >
      <div className="w-full max-w-[1400px] mx-auto px-4 md:px-8 flex items-center justify-between">
        <Link href="/" className="flex items-center gap-3 group">
          <Logo asLink={false} size="xl" collapsed />
        </Link>

        {/* Desktop Nav */}
        <div className="hidden md:flex items-center gap-8">
          {['Ecosystem', 'How it Works', 'Features'].map((item) => (
            <Link
              key={item}
              href={`#${item.toLowerCase().replace(/\s+/g, '-')}`}
              className="text-sm font-medium text-text-secondary hover:text-text-primary transition-colors relative group"
            >
              {item}
              <span className="absolute -bottom-1 left-0 w-0 h-[1px] bg-brand-cyan transition-all duration-300 group-hover:w-full" />
            </Link>
          ))}
        </div>

        <div className="flex items-center gap-4">
          <ThemeToggle />
          <Link
            href="/login"
            className="hidden sm:block text-sm font-medium text-text-primary hover:text-brand-cyan transition-colors"
          >
            Log in
          </Link>
          <Link
            href="/register"
            className="bg-gradient-to-r from-brand-cyan to-brand-indigo text-white px-5 py-2.5 rounded-full text-sm font-semibold hover:scale-105 active:scale-95 transition-transform duration-300 shadow-lg"
          >
            Start Free
          </Link>
        </div>
      </div>
    </motion.nav>
  );
}


interface FeatureGlowCardProps {
  area: string;
  icon: React.ReactNode;
  title: string;
  description: React.ReactNode;
}

const FeatureGlowCard = ({ area, icon, title, description }: FeatureGlowCardProps) => {
  return (
    <li className={cn("min-h-[14rem] list-none", area)}>
      <div className="relative h-full rounded-[1.25rem] border-[0.75px] border-border-subtle p-2 md:rounded-[1.5rem] md:p-3">
        <GlowingEffect
          spread={40}
          glow={true}
          disabled={false}
          proximity={64}
          inactiveZone={0.01}
          borderWidth={3}
        />
        <div className="relative flex h-full flex-col justify-between gap-6 overflow-hidden rounded-xl border-[0.75px] border-border-subtle bg-bg-surface p-6 shadow-sm md:p-6">
          <div className="relative flex flex-1 flex-col justify-between gap-3">
            <div className="w-fit rounded-lg border-[0.75px] border-border-subtle bg-bg-base p-2">
              {icon}
            </div>
            <div className="space-y-3">
              <h3 className="pt-0.5 text-xl leading-[1.375rem] font-semibold tracking-[-0.04em] md:text-2xl md:leading-[1.875rem] text-balance text-text-primary">
                {title}
              </h3>
              <p className="text-sm leading-[1.125rem] md:text-base md:leading-[1.375rem] text-text-secondary">
                {description}
              </p>
            </div>
          </div>
        </div>
      </div>
    </li>
  );
};

export default function CinematicLandingPage() {
  const { scrollY } = useScroll();
  const y1 = useTransform(scrollY, [0, 1000], [0, 200]);
  const y2 = useTransform(scrollY, [0, 1000], [0, -150]);

  const [currentImageIndex, setCurrentImageIndex] = useState(0);

  useEffect(() => {
    const timer = setInterval(() => {
      setCurrentImageIndex((prev) => (prev + 1) % heroImages.length);
    }, 4000); // 4 seconds per slide
    return () => clearInterval(timer);
  }, []);

  return (
    <div className="min-h-screen bg-bg-deep text-text-primary overflow-x-hidden selection:bg-brand-cyan/20 relative">
      <div className="absolute inset-x-0 top-0 h-screen z-0 pointer-events-none">
        <FluidCursorEffect />
      </div>

      <div className="absolute inset-0 bg-hero-radial pointer-events-none z-10 opacity-50" />

      <Navbar />

      {/* ═══════════ HERO SECTION ═══════════ */}
      <section className="relative min-h-screen flex items-center pt-32 pb-20 md:pt-40 overflow-hidden z-20">
        <BackgroundGlow />

        <div className="w-full max-w-[1400px] mx-auto px-4 md:px-8 grid lg:grid-cols-2 gap-12 lg:gap-20 items-center relative z-10">

          {/* Left: Copy */}
          <motion.div
            style={{ y: y1 }}
            initial="hidden"
            whileInView="visible"
            viewport={{ once: true, margin: "-100px" }}
            variants={staggerContainer}
            className="text-center lg:text-left"
          >
            <motion.div variants={fadeInUp} className="inline-flex items-center gap-2 px-3 py-1 rounded-full border border-brand-cyan/20 bg-brand-cyan/5 backdrop-blur-md mb-8 mx-auto lg:mx-0">
              <span className="w-1.5 h-1.5 rounded-full bg-brand-cyan animate-pulse" />
              <span className="text-xs font-semibold text-brand-cyan tracking-wide uppercase">NFC-First Architecture</span>
            </motion.div>

            <motion.h1 variants={fadeInUp} className="text-5xl md:text-7xl font-bold tracking-tight mb-6 leading-[1.1] text-text-primary">
              Cashierless Retail.<br />
              <span className="text-transparent bg-clip-text bg-gradient-to-r from-[#0EA5E9] via-[#6366F1] to-[#10B981] animate-shimmer bg-[length:200%_auto]">Reimagined.</span>
            </motion.h1>

            <motion.p variants={fadeInUp} className="text-lg md:text-xl text-text-secondary/90 max-w-xl mb-10 mx-auto lg:mx-0 leading-relaxed">
              The first infrastructure platform designed for invisible payments.
              Turn any physical space into a digital checkout experience with a single tap.
            </motion.p>

            <motion.div variants={fadeInUp} className="flex flex-col sm:flex-row gap-4 justify-center lg:justify-start">
              <Link
                href="/register"
                className="group relative px-8 py-4 bg-gradient-to-r from-brand-cyan to-brand-indigo rounded-full text-white font-semibold text-lg overflow-hidden shadow-[0_0_20px_rgba(14,165,233,0.3)] hover:shadow-[0_0_30px_rgba(16,185,129,0.4)] hover:scale-105 transition-all duration-300"
              >
                <span className="relative z-10 flex items-center justify-center gap-2">
                  Deploy Store <ArrowRight className="w-4 h-4 group-hover:translate-x-1 transition-transform" />
                </span>
              </Link>

              <Link
                href="/demo"
                className="group px-8 py-4 rounded-full border border-border-subtle text-text-primary font-medium hover:bg-bg-surface hover:text-text-primary transition-colors flex items-center justify-center gap-2"
              >
                <Play className="w-4 h-4 fill-current group-hover:scale-110 transition-transform" /> Watch Demo
              </Link>
            </motion.div>

            <motion.div variants={fadeInUp} className="mt-12 pt-8 border-t border-border-subtle opacity-60 flex justify-center lg:justify-start">
              <span className="text-sm font-semibold tracking-widest text-text-muted uppercase">Trusted by 500+ Retailers</span>
            </motion.div>
          </motion.div>

          {/* Right: Dynamic Lifestyle Slider */}
          <div className="relative h-[500px] md:h-[600px] w-full mt-10 lg:mt-0 rounded-[2rem] overflow-hidden border border-white/5 shadow-2xl">
            <AnimatePresence mode='wait'>
              <motion.div
                key={currentImageIndex}
                initial={{ opacity: 0, scale: 1.1 }}
                animate={{ opacity: 1, scale: 1 }}
                exit={{ opacity: 0 }}
                transition={{ duration: 1.5, ease: "easeOut" }}
                className="absolute inset-0"
              >
                <Image
                  src={heroImages[currentImageIndex]}
                  alt="SoApp Lifestyle"
                  fill
                  className="object-cover"
                  priority
                />
                <div className="absolute inset-0 bg-gradient-to-t from-bg-deep/80 via-transparent to-transparent opacity-60" />
              </motion.div>
            </AnimatePresence>

            {/* Slider Indicators */}
            <div className="absolute bottom-6 left-1/2 -translate-x-1/2 flex gap-2 z-20">
              {heroImages.map((_, i) => (
                <button
                  key={i}
                  onClick={() => setCurrentImageIndex(i)}
                  className={`h-1.5 rounded-full transition-all duration-300 ${i === currentImageIndex ? 'w-8 bg-brand-cyan' : 'w-2 bg-white/30 hover:bg-white/50'}`}
                />
              ))}
            </div>
          </div>

        </div>
      </section>

      {/* ═══════════ SECTION TRANSITION: Hero → Ecosystem ═══════════ */}
      <div className="relative h-32 md:h-48 -mt-1 z-20 pointer-events-none">
        <div className="absolute inset-0 bg-gradient-to-b from-bg-deep via-bg-deep/80 to-transparent" />
      </div>

      {/* ═══════════ PLATFORM ECOSYSTEM ═══════════ */}
      <section id="ecosystem" className="pb-32 md:pb-40 bg-gradient-to-b from-bg-deep via-bg-deep to-bg-base relative overflow-hidden">
        <HeroGeometric />
        <div className="absolute inset-0 pointer-events-none bg-[radial-gradient(ellipse_at_center,rgba(14,165,233,0.05),transparent_50%)] blur-[30px] -top-[10%] z-0" />

        <div className="w-full max-w-[1400px] mx-auto px-4 md:px-8 relative z-10">
          <div className="grid lg:grid-cols-2 gap-8 md:gap-16 max-w-5xl mx-auto mt-8">

            {/* Pillar 1: Customer App */}
            <motion.div
              initial={{ opacity: 0, y: 20 }}
              whileInView={{ opacity: 1, y: 0 }}
              viewport={{ once: true, margin: "-100px" }}
              transition={{ delay: 0.1 }}
              className="group relative h-[500px] rounded-[2.5rem] overflow-hidden bg-bg-surface/50 backdrop-blur-md border border-border-subtle hover:border-brand-cyan/50 transition-all duration-500 flex flex-col items-center justify-end p-8 text-center shadow-lg hover:shadow-xl"
            >
              <div className="absolute inset-0 bg-gradient-to-t from-bg-deep via-transparent to-transparent z-10" />
              {/* Aligned Top Padding: pt-16 */}
              <div className="absolute top-0 inset-x-0 h-full flex justify-center pt-16 transition-transform duration-500 group-hover:scale-105">
                {/* Constrained Phone Container: max-w-[280px] */}
                <div className="relative w-full max-w-[280px] h-[400px] rounded-[2.5rem] overflow-hidden shadow-float border border-white/10 ring-1 ring-white/5 bg-bg-deep">
                  <Image src="/customer_app_cinematic.png" alt="Customer App" fill className="object-cover object-top" />
                  <div className="absolute inset-0 bg-gradient-to-t from-bg-deep/80 via-transparent to-transparent" />
                </div>
              </div>

              <div className="relative z-20 mt-auto">
                <h3 className="text-2xl font-bold mb-2 flex items-center justify-center gap-2">
                  <Smartphone size={24} className="text-brand-cyan" /> Customer App
                </h3>
                <p className="text-text-secondary mb-4">Scan products. Pay instantly. Walk out.</p>
                <Link href="#download" className="inline-flex items-center gap-1 text-sm font-semibold text-brand-cyan hover:text-brand-cyan-light">
                  Explore App <ChevronRight size={14} />
                </Link>
              </div>
            </motion.div>

            {/* Pillar 2: Store Dashboard */}
            <motion.div
              initial={{ opacity: 0, y: 20 }}
              whileInView={{ opacity: 1, y: 0 }}
              viewport={{ once: true, margin: "-100px" }}
              transition={{ delay: 0.2 }}
              className="group relative h-[500px] rounded-[2.5rem] overflow-hidden bg-bg-surface/50 backdrop-blur-md border border-border-subtle hover:border-brand-indigo/50 transition-all duration-500 flex flex-col items-center justify-end p-8 text-center shadow-lg hover:shadow-xl"
            >
              <div className="absolute inset-0 bg-gradient-to-t from-bg-deep via-transparent to-transparent z-10" />
              {/* Aligned Top Padding: pt-16 */}
              <div className="absolute top-0 inset-x-0 h-full flex justify-center pt-16 transition-transform duration-500 group-hover:scale-105">
                {/* Constrained Dashboard Container: max-w-lg (Wider) */}
                <div className="relative w-full max-w-lg aspect-video shadow-float rounded-xl overflow-hidden border border-border-subtle bg-bg-surface ring-1 ring-white/5">
                  {/* Window Frame Header */}
                  <div className="h-6 bg-bg-deep/50 backdrop-blur flex items-center px-3 gap-1.5 border-b border-border-subtle">
                    <div className="w-2 h-2 rounded-full bg-danger/50" />
                    <div className="w-2 h-2 rounded-full bg-warning/50" />
                    <div className="w-2 h-2 rounded-full bg-success/50" />
                  </div>
                  {/* Image Container - NEW CLEAN DASHBOARD IMAGE */}
                  <div className="relative w-full h-[calc(100%-1.5rem)]">
                    <Image src="/retail_analytics_dashboard_clean.png" alt="Store Dashboard" fill className="object-cover object-top" />
                  </div>
                </div>
              </div>

              <div className="relative z-20 mt-auto">
                <h3 className="text-2xl font-bold mb-2 flex items-center justify-center gap-2">
                  <LayoutDashboard size={24} className="text-brand-indigo" /> Store Dashboard
                </h3>
                <p className="text-text-secondary mb-4">Track real-time inventory & revenue.</p>
                <Link href="/register" className="inline-flex items-center gap-1 text-sm font-semibold text-brand-indigo hover:text-brand-indigo-light">
                  View Demo <ChevronRight size={14} />
                </Link>
              </div>
            </motion.div>

          </div>
        </div>
      </section>

      {/* ═══════════ SECTION TRANSITION: Ecosystem → How It Works ═══════════ */}
      <div className="relative h-40 md:h-56 pointer-events-none overflow-hidden">
        <div className="absolute inset-0 bg-gradient-to-b from-bg-base via-bg-base/60 to-bg-deep" />
        <div className="absolute bottom-0 left-1/2 -translate-x-1/2 w-[60vw] h-[1px] bg-gradient-to-r from-transparent via-brand-cyan/20 to-transparent" />
      </div>

      {/* ═══════════ HOW IT WORKS ═══════════ */}
      <section id="how-it-works" className="py-32 md:py-40 relative overflow-hidden bg-bg-deep">
        {/* Shooting Stars Background Layers */}
        <div className="absolute inset-0 pointer-events-none z-0">
          <ShootingStars
            starColor="#0EA5E9"
            trailColor="#2EB9DF"
            minSpeed={15}
            maxSpeed={35}
            minDelay={1000}
            maxDelay={3000}
          />
          <ShootingStars
            starColor="#6366F1"
            trailColor="#818CF8"
            minSpeed={10}
            maxSpeed={25}
            minDelay={2000}
            maxDelay={4000}
          />
          <ShootingStars
            starColor="#10B981"
            trailColor="#34D399"
            minSpeed={20}
            maxSpeed={40}
            minDelay={1500}
            maxDelay={3500}
          />
        </div>

        <div className="w-full max-w-[1400px] mx-auto px-4 md:px-8 relative z-10">
          <div className="mb-24 md:w-2/3">
            <h2 className="text-4xl md:text-6xl font-bold tracking-tight mb-6 leading-tight">
              Invisible infrastructure. <span className="text-transparent bg-clip-text bg-gradient-to-r from-brand-cyan to-brand-indigo">Zero friction.</span>
            </h2>
            <p className="text-lg md:text-xl text-text-muted max-w-xl">Three steps to turn any shelf into a checkout counter.</p>
          </div>

          <div className="grid md:grid-cols-3 gap-8 relative mt-16">
            {/* Connector Line */}
            <div className="absolute top-8 left-0 w-full h-0.5 bg-border-subtle hidden md:block" />

            {[
              {
                num: '01',
                title: 'Tap to Cart',
                desc: 'Tap phone on shelf tag. Item added instantly.',
                image: '/customer_journey_scan.png',
                icon: Nfc
              },
              {
                num: '02',
                title: 'One-Click Pay',
                desc: 'Review cart and pay with FaceID or card.',
                image: '/customer_journey_pay.png',
                icon: Zap
              },
              {
                num: '03',
                title: 'Just Walk Out',
                desc: 'Exit via RFID gate. Receipt sent automatically.',
                image: '/customer_journey_exit.png',
                icon: DoorOpen
              }
            ].map((step, i) => (
              <motion.div
                key={step.num}
                initial={{ opacity: 0, y: 30 }}
                whileInView={{ opacity: 1, y: 0 }}
                viewport={{ once: true, margin: "-100px" }}
                transition={{ duration: 0.5, delay: i * 0.1 }}
                className="group relative pt-12"
              >
                {/* Step Connector Dot */}
                <div className="absolute top-0 left-8 md:left-1/2 md:-translate-x-1/2 w-4 h-4 rounded-full bg-bg-surface border-2 border-brand-cyan z-20 box-content ring-8 ring-bg-deep group-hover:scale-125 transition-transform duration-300" />

                <div className="relative rounded-2xl overflow-hidden bg-bg-surface border border-border-subtle shadow-lg hover:shadow-cyan-500/10 hover:border-brand-cyan/30 transition-all duration-500 group-hover:-translate-y-2 h-[340px] flex flex-col">
                  {/* Image Area */}
                  <div className="relative h-48 w-full overflow-hidden">
                    <div className="absolute inset-0 bg-brand-indigo/10 mix-blend-overlay z-10 group-hover:bg-transparent transition-colors duration-500" />
                    <Image
                      src={step.image}
                      alt={step.title}
                      fill
                      className="object-cover transition-transform duration-700 group-hover:scale-110"
                    />
                  </div>

                  {/* Content Area */}
                  <div className="p-6 flex-1 flex flex-col justify-between relative bg-bg-surface">
                    <div>
                      <h3 className="text-xl font-bold mb-2 flex items-center gap-2">
                        <span className="text-brand-cyan font-mono text-sm">0{i + 1}</span>
                        {step.title}
                      </h3>
                      <p className="text-text-secondary text-sm leading-relaxed">{step.desc}</p>
                    </div>
                    <div className="absolute top-[-20px] right-6 w-10 h-10 rounded-full bg-bg-surface border border-border-subtle flex items-center justify-center text-brand-cyan shadow-sm group-hover:scale-110 transition-transform">
                      <step.icon size={18} />
                    </div>
                  </div>
                </div>
              </motion.div>
            ))}
          </div>
        </div>
      </section>

      {/* ═══════════ SMOKE EFFECT DEMO ═══════════ */}
      <SmokeCardDemo />

      {/* ═══════════ SECTION TRANSITION: Smoke → Features ═══════════ */}
      <div className="relative h-32 md:h-40 pointer-events-none overflow-hidden">
        <div className="absolute inset-0 bg-gradient-to-b from-bg-deep via-bg-deep/70 to-bg-base" />
        <div className="absolute bottom-0 left-1/2 -translate-x-1/2 w-[40vw] h-[1px] bg-gradient-to-r from-transparent via-brand-indigo/15 to-transparent" />
      </div>

      {/* ═══════════ FEATURES GRID (GlowingEffect) ═══════════ */}
      <section id="features" className="py-24 md:py-32 relative bg-gradient-to-b from-bg-base via-bg-base to-bg-deep">
        <div className="w-full max-w-[1400px] mx-auto px-4 md:px-8">
          <motion.div
            initial={{ opacity: 0, y: 20 }}
            whileInView={{ opacity: 1, y: 0 }}
            viewport={{ once: true, margin: "-100px" }}
            className="text-center max-w-3xl mx-auto mb-24"
          >
            <h2 className="text-3xl md:text-5xl font-bold tracking-tight mb-6">Enterprise-Grade Security</h2>
            <p className="text-lg text-text-secondary">Built to scale from pop-up stores to hypermarkets.</p>
          </motion.div>

          <ul className="grid grid-cols-1 grid-rows-none gap-4 md:grid-cols-12 md:grid-rows-3 lg:gap-4 xl:max-h-[34rem] xl:grid-rows-2">
            <FeatureGlowCard
              area="md:[grid-area:1/1/2/7] xl:[grid-area:1/1/2/5]"
              icon={<ShieldCheck className="h-4 w-4" />}
              title="Data Encryption"
              description="AES-256 encryption across all transactions, ensuring bank-grade security for every customer."
            />
            <FeatureGlowCard
              area="md:[grid-area:1/7/2/13] xl:[grid-area:2/1/3/5]"
              icon={<QrCode className="h-4 w-4" />}
              title="Anti-Theft AI"
              description="Computer vision powered loss prevention integrated directly into the checkout flow."
            />
            <FeatureGlowCard
              area="md:[grid-area:2/1/3/7] xl:[grid-area:1/5/3/8]"
              icon={<ShoppingCart className="h-4 w-4" />}
              title="Smart Inventory"
              description="Real-time stock tracking with automatic reorder alerts and supply chain analytics."
            />
            <FeatureGlowCard
              area="md:[grid-area:2/7/3/13] xl:[grid-area:1/8/2/13]"
              icon={<Zap className="h-4 w-4" />}
              title="Lightning Fast Checkout"
              description="Sub-second transaction processing with offline fallback — never miss a sale."
            />
            <FeatureGlowCard
              area="md:[grid-area:3/1/4/13] xl:[grid-area:2/8/3/13]"
              icon={<Check className="h-4 w-4" />}
              title="99.9% Uptime"
              description="Distributed cloud architecture with automatic failover and zero-downtime deployments."
            />
          </ul>
        </div>
      </section>

      {/* ═══════════ SECTION TRANSITION: Features → CTA ═══════════ */}
      <div className="relative h-32 md:h-40 pointer-events-none overflow-hidden">
        <div className="absolute inset-0 bg-gradient-to-b from-bg-deep via-bg-deep/60 to-bg-deep" />
        <div className="absolute top-1/2 left-1/2 -translate-x-1/2 -translate-y-1/2 w-[50vw] h-[1px] bg-gradient-to-r from-transparent via-[#6366F1]/20 to-transparent" />
      </div>

      {/* ═══════════ DASHBOARD PREVIEW & CTA ═══════════ */}
      <section className="py-20 md:py-24 relative overflow-hidden bg-bg-deep">
        <div className="absolute inset-0 bg-gradient-to-b from-bg-deep via-transparent to-bg-deep pointer-events-none" />
        <div className="w-full max-w-[1400px] mx-auto px-4 md:px-8 relative z-10 text-center">

          <motion.div
            initial={{ opacity: 0, scale: 0.95 }}
            whileInView={{ opacity: 1, scale: 1 }}
            viewport={{ once: true, margin: "-100px" }}
            className="mb-16 relative inline-block"
          >
            <div className="absolute -inset-4 bg-gradient-to-r from-[#6366F1]/20 to-[#22D3EE]/20 blur-3xl opacity-50 rounded-full" />
            <h2 className="relative text-4xl md:text-6xl font-bold tracking-tight mb-6 text-text-primary">
              Ready to <span className="text-transparent bg-clip-text bg-gradient-to-r from-[#6366F1] to-[#22D3EE]">revolutionize</span> retail?
            </h2>
            <p className="relative text-lg md:text-xl text-text-secondary max-w-2xl mx-auto mb-10">
              Join the fastest growing cashierless platform. Deploy your first store in under 7 days.
            </p>

            <Link
              href="/register"
              className="inline-flex items-center gap-2 px-8 py-4 bg-gradient-to-r from-[#6366F1] to-[#22D3EE] text-white rounded-full text-lg font-bold hover:scale-105 transition-transform shadow-[0_0_40px_rgba(99,102,241,0.3)] hover:shadow-[0_0_50px_rgba(99,102,241,0.5)]"
            >
              Start for Free <ArrowRight size={20} />
            </Link>
          </motion.div>

        </div>
      </section>

      {/* ═══════════ FOOTER ═══════════ */}
      < footer className="py-20 border-t border-border-subtle bg-bg-base/50" >
        <div className="w-full max-w-[1400px] mx-auto px-4 md:px-8 grid md:grid-cols-4 gap-12">
          <div className="col-span-1 md:col-span-1">
            <div className="mb-6">
              <Logo asLink={false} size="lg" />
            </div>
            <p className="text-text-muted text-sm leading-relaxed">
              Redefining the physical retail interface. <br />
              Chennai, India.
            </p>
          </div>

          {[
            { head: 'Product', links: ['Features', 'Ecosystem', 'Pricing', 'Changelog'] },
            { head: 'Company', links: ['About', 'Careers', 'Blog', 'Contact'] },
            { head: 'Resources', links: ['Documentation', 'API Reference', 'Community', 'Status'] },
          ].map((col) => (
            <div key={col.head}>
              <h4 className="font-semibold mb-6">{col.head}</h4>
              <ul className="space-y-4">
                {col.links.map(l => (
                  <li key={l}><a href="#" className="text-text-secondary hover:text-text-primary text-sm transition-colors">{l}</a></li>
                ))}
              </ul>
            </div>
          ))}
        </div>
        <div className="w-full max-w-[1400px] mx-auto px-4 md:px-8 mt-20 pt-8 border-t border-border-subtle flex flex-col md:flex-row justify-between items-center gap-4 text-xs text-text-muted">
          <p>© 2026 SoApp Inc. All rights reserved.</p>
          <div className="flex gap-8">
            <a href="#" className="hover:text-text-primary">Privacy</a>
            <a href="#" className="hover:text-text-primary">Terms</a>
            <a href="#" className="hover:text-text-primary">Security</a>
          </div>
        </div>
      </footer >
    </div >
  );
}
