'use client'

import { cn } from '@/lib/utils'
import { motion } from 'framer-motion'
import { ChevronLeft, Phone, Video, MoreVertical, Lock } from 'lucide-react'
import { Avatar } from './avatar'
import { TypingIndicator } from './typing-indicator'
import type { ZaxoUser } from '@/lib/store'

interface ChatHeaderProps {
  user?: ZaxoUser
  groupName?: string
  groupAvatar?: string
  isGroup?: boolean
  isOnline?: boolean
  isTyping?: boolean
  membersCount?: number
  onBack?: () => void
  onAudioCall?: () => void
  onVideoCall?: () => void
  onInfo?: () => void
}

export function ChatHeader({
  user,
  groupName,
  groupAvatar,
  isGroup = false,
  isOnline = false,
  isTyping = false,
  membersCount,
  onBack,
  onAudioCall,
  onVideoCall,
  onInfo,
}: ChatHeaderProps) {
  const displayName = isGroup ? groupName || 'Group' : user?.name || 'Chat'
  const statusText = isGroup
    ? `${membersCount || 0} members`
    : isTyping
      ? 'typing...'
      : isOnline
        ? 'Online'
        : user?.lastSeen || 'Offline'

  return (
    <motion.div
      initial={{ y: -20, opacity: 0 }}
      animate={{ y: 0, opacity: 1 }}
      className="flex items-center gap-2 px-2 py-2 glass-strong"
    >
      <button
        onClick={onBack}
        className="p-2 rounded-full hover:bg-white/5 transition-colors"
      >
        <ChevronLeft className="w-5 h-5 text-white" />
      </button>

      <div
        className="flex items-center gap-3 flex-1 min-w-0 cursor-pointer"
        onClick={onInfo}
      >
        <Avatar
          user={isGroup ? undefined : user}
          src={isGroup ? groupAvatar : undefined}
          name={displayName}
          size="sm"
          showOnline={!isGroup && isOnline}
        />
        <div className="min-w-0">
          <h3 className="font-semibold text-white text-[15px] truncate">
            {displayName}
          </h3>
          <div className="flex items-center gap-1">
            {isTyping ? (
              <TypingIndicator className="p-0 !gap-0.5" />
            ) : (
              <>
                <Lock className="w-3 h-3 text-[#B0B0C3]" />
                <span className={cn(
                  'text-xs',
                  isOnline ? 'text-[#06D6A0]' : 'text-[#B0B0C3]'
                )}>
                  {statusText}
                </span>
              </>
            )}
          </div>
        </div>
      </div>

      <div className="flex items-center gap-1">
        <button
          onClick={onVideoCall}
          className="p-2 rounded-full hover:bg-white/5 transition-colors"
        >
          <Video className="w-5 h-5 text-[#B0B0C3]" />
        </button>
        <button
          onClick={onAudioCall}
          className="p-2 rounded-full hover:bg-white/5 transition-colors"
        >
          <Phone className="w-5 h-5 text-[#B0B0C3]" />
        </button>
        <button
          onClick={onInfo}
          className="p-2 rounded-full hover:bg-white/5 transition-colors"
        >
          <MoreVertical className="w-5 h-5 text-[#B0B0C3]" />
        </button>
      </div>
    </motion.div>
  )
}
