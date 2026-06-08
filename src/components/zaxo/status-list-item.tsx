'use client'

import { cn } from '@/lib/utils'
import { Avatar } from './avatar'
import type { ZaxoStatus } from '@/lib/store'
import { formatTime } from '@/lib/zaxo-data'
import { Plus } from 'lucide-react'
import { motion } from 'framer-motion'

interface StatusListItemProps {
  status?: ZaxoStatus
  isMyStatus?: boolean
  onClick?: () => void
  index?: number
}

export function StatusListItem({ status, isMyStatus = false, onClick, index = 0 }: StatusListItemProps) {
  const isViewed = status ? status.viewedBy.length > 0 : false

  return (
    <motion.div
      initial={{ opacity: 0, x: -20 }}
      animate={{ opacity: 1, x: 0 }}
      transition={{ delay: index * 0.05, duration: 0.3 }}
      onClick={onClick}
      className="flex items-center gap-3 px-4 py-3 cursor-pointer hover:bg-white/5 active:bg-white/8 transition-all"
    >
      <div className="relative">
        <Avatar
          user={status?.user}
          name={isMyStatus ? 'You' : undefined}
          size="lg"
          showStatusRing={!isMyStatus}
          isStatusViewed={isViewed}
        />
        {isMyStatus && (
          <div className="absolute -bottom-1 -right-1 w-6 h-6 rounded-full bg-[#7C3AED] flex items-center justify-center border-2 border-[#0F0F1A]">
            <Plus className="w-3.5 h-3.5 text-white" />
          </div>
        )}
      </div>

      <div className="flex-1 min-w-0">
        <span className="font-semibold text-white text-[15px] block">
          {isMyStatus ? 'My Status' : status?.user.name}
        </span>
        <span className="text-sm text-[#B0B0C3] block mt-0.5">
          {isMyStatus
            ? 'Tap to add status update'
            : formatTime(status?.timestamp || new Date().toISOString())}
        </span>
      </div>
    </motion.div>
  )
}
