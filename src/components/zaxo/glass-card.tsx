'use client'

import { motion, type HTMLMotionProps } from 'framer-motion'
import { cn } from '@/lib/utils'

interface GlassCardProps extends HTMLMotionProps<'div'> {
  variant?: 'default' | 'strong' | 'light'
  glow?: 'none' | 'purple' | 'green' | 'pink'
  children: React.ReactNode
  className?: string
}

export function GlassCard({ variant = 'default', glow = 'none', children, className, ...props }: GlassCardProps) {
  const variantClasses = {
    default: 'glass',
    strong: 'glass-strong',
    light: 'glass-light',
  }

  const glowClasses = {
    none: '',
    purple: 'glow-purple',
    green: 'glow-green',
    pink: 'glow-pink',
  }

  return (
    <motion.div
      className={cn(
        'rounded-2xl',
        variantClasses[variant],
        glowClasses[glow],
        className
      )}
      {...props}
    >
      {children}
    </motion.div>
  )
}
