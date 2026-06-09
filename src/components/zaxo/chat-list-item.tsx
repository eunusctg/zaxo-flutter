'use client'

import { cn } from '@/lib/utils'
import { Avatar } from './avatar'
import type { ZaxoChat, ZaxoUser } from '@/lib/store'
import { formatTime } from '@/lib/zaxo-data'
import { Check, CheckCheck, Pin, Volume2, VolumeX } from 'lucide-react'
import { motion } from 'framer-motion'

interface ChatListItemProps {
  chat: ZaxoChat
  currentUserId: string
  isSelected?: boolean
  isSelectionMode?: boolean
  onSelect?: (id: string) => void
  onClick?: (chat: ZaxoChat) => void
  index?: number
}

export function ChatListItem({
  chat,
  currentUserId,
  isSelected = false,
  isSelectionMode = false,
  onSelect,
  onClick,
  index = 0,
}: ChatListItemProps) {
  const otherUser = chat.participants.find((p) => p.id !== currentUserId) || chat.participants[0]
  const displayName = chat.isGroup ? chat.groupName || 'Group' : otherUser.name
  const displayAvatar = chat.isGroup ? chat.groupAvatar : otherUser.avatar
  const isOnline = !chat.isGroup && otherUser.isOnline
  const isLastMessageMine = chat.lastMessage?.senderId === currentUserId

  const messageStatus = () => {
    if (!isLastMessageMine) return null
    switch (chat.lastMessage?.status) {
      case 'sent':
        return <Check className="w-4 h-4 text-gray-400" />
      case 'delivered':
        return <CheckCheck className="w-4 h-4 text-gray-400" />
      case 'read':
        return <CheckCheck className="w-4 h-4 text-[#06D6A0]" />
      default:
        return null
    }
  }

  return (
    <motion.div
      initial={{ opacity: 0, x: -20 }}
      animate={{ opacity: 1, x: 0 }}
      transition={{ delay: index * 0.05, duration: 0.3 }}
      onClick={() => (isSelectionMode ? onSelect?.(chat.id) : onClick?.(chat))}
      className={cn(
        'flex items-center gap-3 px-4 py-3 cursor-pointer transition-all duration-200',
        'hover:bg-white/5 active:bg-white/8',
        isSelected && 'bg-[#7C3AED]/15',
        chat.isPinned && 'bg-white/[0.02]'
      )}
    >
      {isSelectionMode && (
        <motion.div
          initial={{ scale: 0 }}
          animate={{ scale: 1 }}
          className={cn(
            'w-5 h-5 rounded-full border-2 flex items-center justify-center transition-all',
            isSelected
              ? 'bg-[#7C3AED] border-[#7C3AED]'
              : 'border-[#3A3A5C]'
          )}
        >
          {isSelected && (
            <Check className="w-3 h-3 text-white" />
          )}
        </motion.div>
      )}

      <Avatar
        user={!chat.isGroup ? otherUser : undefined}
        src={chat.isGroup ? displayAvatar : undefined}
        name={displayName}
        size="md"
        showOnline={!chat.isGroup && isOnline}
      />

      <div className="flex-1 min-w-0">
        <div className="flex items-center justify-between gap-2">
          <div className="flex items-center gap-1.5 min-w-0">
            <span className="font-semibold text-white truncate text-[15px]">
              {displayName}
            </span>
            {chat.isPinned && !isSelectionMode && (
              <Pin className="w-3.5 h-3.5 text-[#B0B0C3] shrink-0" />
            )}
          </div>
          <div className="flex items-center gap-1 shrink-0">
            {chat.unreadCount > 0 && !isSelectionMode ? (
              <span className="min-w-[20px] h-5 px-1.5 rounded-full bg-[#F72585] text-white text-xs font-bold flex items-center justify-center">
                {chat.unreadCount}
              </span>
            ) : (
              <span className="text-xs text-[#B0B0C3]">
                {chat.lastMessage ? formatTime(chat.lastMessage.timestamp) : ''}
              </span>
            )}
          </div>
        </div>

        <div className="flex items-center gap-1 mt-0.5">
          {chat.isMuted && (
            <VolumeX className="w-3.5 h-3.5 text-[#B0B0C3] shrink-0" />
          )}
          {isLastMessageMine && messageStatus()}
          <p className="text-sm text-[#B0B0C3] truncate">
            {chat.lastMessage?.content || 'No messages yet'}
          </p>
        </div>
      </div>
    </motion.div>
  )
}
