'use client'

import { cn } from '@/lib/utils'
import { Avatar } from './avatar'
import type { ZaxoMessage, ZaxoUser } from '@/lib/store'
import { formatTime } from '@/lib/zaxo-data'
import { Check, CheckCheck, Star, Reply, Copy, Trash2, Forward, MoreVertical } from 'lucide-react'
import { motion, AnimatePresence } from 'framer-motion'
import { useState } from 'react'

interface MessageBubbleProps {
  message: ZaxoMessage
  isMine: boolean
  sender?: ZaxoUser
  showAvatar?: boolean
  showTail?: boolean
  isReply?: boolean
  replyMessage?: ZaxoMessage
  replySender?: string
  onReply?: () => void
  onStar?: () => void
  onDelete?: () => void
  onCopy?: () => void
  index?: number
}

export function MessageBubble({
  message,
  isMine,
  sender,
  showAvatar = true,
  showTail = true,
  isReply = false,
  replyMessage,
  replySender,
  onReply,
  onStar,
  onDelete,
  onCopy,
  index = 0,
}: MessageBubbleProps) {
  const [showMenu, setShowMenu] = useState(false)
  const [showTimestamp, setShowTimestamp] = useState(false)

  const statusIcon = () => {
    if (!isMine) return null
    switch (message.status) {
      case 'sent':
        return <Check className="w-3.5 h-3.5 text-white/50" />
      case 'delivered':
        return <CheckCheck className="w-3.5 h-3.5 text-white/50" />
      case 'read':
        return <CheckCheck className="w-3.5 h-3.5 text-[#06D6A0]" />
      default:
        return null
    }
  }

  return (
    <motion.div
      initial={{ opacity: 0, y: 10, scale: 0.98 }}
      animate={{ opacity: 1, y: 0, scale: 1 }}
      transition={{ delay: index * 0.03, duration: 0.25 }}
      className={cn(
        'flex gap-2 px-3 group',
        isMine ? 'justify-end' : 'justify-start'
      )}
      onClick={() => setShowTimestamp(!showTimestamp)}
    >
      {!isMine && showAvatar && (
        <div className="w-8 shrink-0 self-end">
          {showTail && sender && (
            <Avatar user={sender} size="xs" />
          )}
        </div>
      )}

      <div className="relative max-w-[75%] min-w-[80px]">
        {/* Reply preview */}
        {replyMessage && (
          <div className={cn(
            'px-3 py-1.5 mb-0.5 rounded-t-2xl border-l-2',
            isMine
              ? 'bg-purple-900/30 border-[#06D6A0]'
              : 'bg-white/5 border-[#7C3AED]'
          )}>
            <p className="text-xs font-semibold text-[#06D6A0]">{replySender}</p>
            <p className="text-xs text-[#B0B0C3] truncate">{replyMessage.content}</p>
          </div>
        )}

        {/* Message bubble */}
        <div
          className={cn(
            'px-3 py-2 relative',
            isMine
              ? 'message-bubble-sent text-white'
              : 'message-bubble-received text-white',
            !showTail && isMine && 'rounded-tr-2xl',
            !showTail && !isMine && 'rounded-tl-2xl',
            isReply && 'rounded-t-none'
          )}
        >
          {/* Content */}
          <p className="text-[14.5px] leading-relaxed whitespace-pre-wrap break-words">
            {message.type === 'text' && message.content}
            {message.type === 'image' && (
              <span className="text-[#B0B0C3] italic">📷 Photo</span>
            )}
            {message.type === 'voice' && (
              <span className="text-[#B0B0C3] italic">🎤 Voice message</span>
            )}
            {message.type === 'video' && (
              <span className="text-[#B0B0C3] italic">🎬 Video</span>
            )}
            {message.type === 'document' && (
              <span className="text-[#B0B0C3] italic">📄 Document</span>
            )}
            {message.type === 'location' && (
              <span className="text-[#B0B0C3] italic">📍 Location</span>
            )}
            {message.type === 'contact' && (
              <span className="text-[#B0B0C3] italic">👤 Contact</span>
            )}
          </p>

          {/* Timestamp and status */}
          <div className={cn(
            'flex items-center gap-1 justify-end mt-0.5',
            isMine ? 'text-white/60' : 'text-[#B0B0C3]'
          )}>
            {showTimestamp && (
              <motion.span
                initial={{ opacity: 0, width: 0 }}
                animate={{ opacity: 1, width: 'auto' }}
                className="text-[10px]"
              >
                {new Date(message.timestamp).toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' })}
              </motion.span>
            )}
            <span className="text-[10px]">
              {new Date(message.timestamp).toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' })}
            </span>
            {isMine && statusIcon()}
            {message.isStarred && <Star className="w-3 h-3 text-yellow-400 fill-yellow-400" />}
          </div>
        </div>

        {/* Context menu trigger */}
        <button
          onClick={(e) => {
            e.stopPropagation()
            setShowMenu(!showMenu)
          }}
          className={cn(
            'absolute top-1 opacity-0 group-hover:opacity-100 transition-opacity',
            'w-6 h-6 rounded-full bg-black/50 flex items-center justify-center',
            isMine ? '-left-8' : '-right-8'
          )}
        >
          <MoreVertical className="w-3 h-3 text-white" />
        </button>

        {/* Context menu */}
        <AnimatePresence>
          {showMenu && (
            <>
              <div
                className="fixed inset-0 z-40"
                onClick={(e) => {
                  e.stopPropagation()
                  setShowMenu(false)
                }}
              />
              <motion.div
                initial={{ opacity: 0, scale: 0.9 }}
                animate={{ opacity: 1, scale: 1 }}
                exit={{ opacity: 0, scale: 0.9 }}
                className={cn(
                  'absolute z-50 top-0 glass-strong rounded-xl py-1 min-w-[150px] shadow-xl',
                  isMine ? 'right-0' : 'left-0'
                )}
              >
                <button
                  onClick={(e) => { e.stopPropagation(); onReply?.(); setShowMenu(false) }}
                  className="w-full flex items-center gap-2 px-4 py-2 hover:bg-white/5 text-sm text-white"
                >
                  <Reply className="w-4 h-4" /> Reply
                </button>
                <button
                  onClick={(e) => { e.stopPropagation(); onCopy?.(); setShowMenu(false) }}
                  className="w-full flex items-center gap-2 px-4 py-2 hover:bg-white/5 text-sm text-white"
                >
                  <Copy className="w-4 h-4" /> Copy
                </button>
                <button
                  onClick={(e) => { e.stopPropagation(); onStar?.(); setShowMenu(false) }}
                  className="w-full flex items-center gap-2 px-4 py-2 hover:bg-white/5 text-sm text-white"
                >
                  <Forward className="w-4 h-4" /> Forward
                </button>
                <button
                  onClick={(e) => { e.stopPropagation(); onStar?.(); setShowMenu(false) }}
                  className="w-full flex items-center gap-2 px-4 py-2 hover:bg-white/5 text-sm text-white"
                >
                  <Star className="w-4 h-4" /> {message.isStarred ? 'Unstar' : 'Star'}
                </button>
                {isMine && (
                  <button
                    onClick={(e) => { e.stopPropagation(); onDelete?.(); setShowMenu(false) }}
                    className="w-full flex items-center gap-2 px-4 py-2 hover:bg-white/5 text-sm text-red-400"
                  >
                    <Trash2 className="w-4 h-4" /> Delete
                  </button>
                )}
              </motion.div>
            </>
          )}
        </AnimatePresence>
      </div>
    </motion.div>
  )
}
