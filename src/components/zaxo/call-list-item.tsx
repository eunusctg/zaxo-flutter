'use client'

import { cn } from '@/lib/utils'
import { Avatar } from './avatar'
import type { ZaxoCall } from '@/lib/store'
import { formatTime, formatCallDuration } from '@/lib/zaxo-data'
import { Phone, Video, PhoneMissed, PhoneOutgoing, PhoneIncoming } from 'lucide-react'
import { motion } from 'framer-motion'

interface CallListItemProps {
  call: ZaxoCall
  onClick?: (call: ZaxoCall) => void
  index?: number
}

export function CallListItem({ call, onClick, index = 0 }: CallListItemProps) {
  const isMine = call.caller.id === 'me'
  const otherUser = isMine ? call.receiver : call.caller

  const statusConfig = {
    missed: { icon: PhoneMissed, color: 'text-red-400', label: 'Missed' },
    outgoing: { icon: PhoneOutgoing, color: 'text-[#06D6A0]', label: 'Outgoing' },
    incoming: { icon: PhoneIncoming, color: 'text-[#06D6A0]', label: 'Incoming' },
    ongoing: { icon: Phone, color: 'text-[#7C3AED]', label: 'Ongoing' },
  }

  const config = statusConfig[call.status]
  const StatusIcon = config.icon

  return (
    <motion.div
      initial={{ opacity: 0, x: -20 }}
      animate={{ opacity: 1, x: 0 }}
      transition={{ delay: index * 0.05, duration: 0.3 }}
      onClick={() => onClick?.(call)}
      className="flex items-center gap-3 px-4 py-3 cursor-pointer hover:bg-white/5 active:bg-white/8 transition-all"
    >
      <Avatar user={otherUser} size="md" showOnline={otherUser.isOnline} />

      <div className="flex-1 min-w-0">
        <div className="flex items-center justify-between">
          <span className={cn(
            'font-semibold text-[15px] truncate',
            call.status === 'missed' ? 'text-red-400' : 'text-white'
          )}>
            {otherUser.name}
          </span>
          <div className="flex items-center gap-2 shrink-0">
            <StatusIcon className={cn('w-4 h-4', config.color)} />
            <span className="text-xs text-[#B0B0C3]">
              {formatTime(call.timestamp)}
            </span>
          </div>
        </div>

        <div className="flex items-center gap-1.5 mt-0.5">
          {call.type === 'video' ? (
            <Video className="w-3.5 h-3.5 text-[#B0B0C3]" />
          ) : (
            <Phone className="w-3.5 h-3.5 text-[#B0B0C3]" />
          )}
          <span className={cn('text-sm', config.color)}>
            {config.label}
            {call.duration && ` (${formatCallDuration(call.duration)})`}
          </span>
        </div>
      </div>
    </motion.div>
  )
}
