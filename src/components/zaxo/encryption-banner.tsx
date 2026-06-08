'use client'

import { cn } from '@/lib/utils'
import { motion } from 'framer-motion'
import { Shield, Lock, CheckCircle2 } from 'lucide-react'

interface EncryptionBannerProps {
  className?: string
}

export function EncryptionBanner({ className }: EncryptionBannerProps) {
  return (
    <motion.div
      initial={{ opacity: 0, y: -10 }}
      animate={{ opacity: 1, y: 0 }}
      className={cn(
        'flex items-center justify-center gap-1.5 py-2 px-4',
        'bg-[#1A1A2E]/50 rounded-xl mx-3 mb-2',
        className
      )}
    >
      <Lock className="w-3 h-3 text-[#B0B0C3]" />
      <span className="text-[11px] text-[#B0B0C3]">
        Messages are end-to-end encrypted. Click to learn more.
      </span>
    </motion.div>
  )
}
