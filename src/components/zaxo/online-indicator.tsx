'use client'

import { cn } from '@/lib/utils'
import { motion } from 'framer-motion'

interface OnlineIndicatorProps {
  isOnline: boolean
  size?: 'sm' | 'md' | 'lg'
  showPulse?: boolean
  className?: string
}

export function OnlineIndicator({ isOnline, size = 'sm', showPulse = true, className }: OnlineIndicatorProps) {
  const sizeClasses = {
    sm: 'w-3 h-3',
    md: 'w-4 h-4',
    lg: 'w-5 h-5',
  }

  const borderClasses = {
    sm: 'border-2',
    md: 'border-2',
    lg: 'border-[3px]',
  }

  return (
    <div className={cn('relative', className)}>
      {isOnline && showPulse && (
        <motion.span
          className={cn('absolute inset-0 rounded-full bg-[#06D6A0]', sizeClasses[size])}
          animate={{ scale: [1, 1.5], opacity: [0.6, 0] }}
          transition={{ duration: 1.5, repeat: Infinity, ease: 'easeOut' }}
        />
      )}
      <span
        className={cn(
          'relative block rounded-full',
          sizeClasses[size],
          borderClasses[size],
          'border-[#1A1A2E]',
          isOnline ? 'bg-[#06D6A0]' : 'bg-[#6B7280]'
        )}
      />
    </div>
  )
}
