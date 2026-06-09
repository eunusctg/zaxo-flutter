'use client'

import { cn } from '@/lib/utils'
import { motion } from 'framer-motion'
import { Send, Mic, Smile, Paperclip, X, Image, Camera, FileText, MapPin, UserCircle, BarChart3 } from 'lucide-react'
import { useState, useRef } from 'react'
import type { ZaxoMessage } from '@/lib/store'

interface MessageInputProps {
  onSend: (content: string) => void
  replyTo?: ZaxoMessage | null
  onCancelReply?: () => void
  isRecording?: boolean
  onToggleRecording?: () => void
  className?: string
}

export function MessageInput({
  onSend,
  replyTo,
  onCancelReply,
  isRecording = false,
  onToggleRecording,
  className,
}: MessageInputProps) {
  const [message, setMessage] = useState('')
  const [showAttach, setShowAttach] = useState(false)
  const inputRef = useRef<HTMLInputElement>(null)

  const handleSend = () => {
    if (message.trim()) {
      onSend(message.trim())
      setMessage('')
    }
  }

  const handleKeyDown = (e: React.KeyboardEvent) => {
    if (e.key === 'Enter' && !e.shiftKey) {
      e.preventDefault()
      handleSend()
    }
  }

  const attachItems = [
    { icon: Camera, label: 'Camera', color: 'text-red-400' },
    { icon: Image, label: 'Gallery', color: 'text-purple-400' },
    { icon: FileText, label: 'Document', color: 'text-blue-400' },
    { icon: MapPin, label: 'Location', color: 'text-green-400' },
    { icon: UserCircle, label: 'Contact', color: 'text-cyan-400' },
    { icon: BarChart3, label: 'Poll', color: 'text-yellow-400' },
  ]

  return (
    <div className={cn('relative', className)}>
      {/* Reply preview */}
      {replyTo && (
        <motion.div
          initial={{ height: 0, opacity: 0 }}
          animate={{ height: 'auto', opacity: 1 }}
          exit={{ height: 0, opacity: 0 }}
          className="flex items-center gap-2 px-4 py-2 bg-[#1A1A2E] border-t border-[#3A3A5C]"
        >
          <div className="w-1 h-8 rounded-full bg-[#7C3AED]" />
          <div className="flex-1 min-w-0">
            <p className="text-xs font-semibold text-[#7C3AED]">Replying to</p>
            <p className="text-xs text-[#B0B0C3] truncate">{replyTo.content}</p>
          </div>
          <button onClick={onCancelReply} className="p-1 rounded-full hover:bg-white/5">
            <X className="w-4 h-4 text-[#B0B0C3]" />
          </button>
        </motion.div>
      )}

      {/* Attachment menu */}
      {showAttach && (
        <motion.div
          initial={{ opacity: 0, y: 10 }}
          animate={{ opacity: 1, y: 0 }}
          exit={{ opacity: 0, y: 10 }}
          className="absolute bottom-full left-2 mb-2 glass-strong rounded-2xl p-3 shadow-xl"
        >
          <div className="grid grid-cols-3 gap-3">
            {attachItems.map((item) => (
              <button
                key={item.label}
                onClick={() => setShowAttach(false)}
                className="flex flex-col items-center gap-1.5 p-2 rounded-xl hover:bg-white/5 transition-colors"
              >
                <div className="w-10 h-10 rounded-full bg-white/10 flex items-center justify-center">
                  <item.icon className={cn('w-5 h-5', item.color)} />
                </div>
                <span className="text-[10px] text-[#B0B0C3]">{item.label}</span>
              </button>
            ))}
          </div>
        </motion.div>
      )}

      {/* Input bar */}
      <div className="flex items-end gap-2 px-3 py-2 bg-[#1A1A2E]">
        <button
          onClick={() => setShowAttach(!showAttach)}
          className="p-2 rounded-full hover:bg-white/5 transition-colors shrink-0"
        >
          <Paperclip className="w-5 h-5 text-[#B0B0C3]" />
        </button>

        <div className="flex-1 flex items-end gap-2 bg-[#252540] rounded-2xl px-3 py-2">
          <button className="p-0.5 rounded-full hover:bg-white/5 transition-colors shrink-0">
            <Smile className="w-5 h-5 text-[#B0B0C3]" />
          </button>
          <input
            ref={inputRef}
            type="text"
            value={message}
            onChange={(e) => setMessage(e.target.value)}
            onKeyDown={handleKeyDown}
            placeholder="Type a message..."
            className="flex-1 bg-transparent text-white text-sm placeholder-[#6B7280] outline-none min-w-0"
          />
        </div>

        {message.trim() ? (
          <motion.button
            key="send"
            initial={{ scale: 0, rotate: -180 }}
            animate={{ scale: 1, rotate: 0 }}
            exit={{ scale: 0, rotate: 180 }}
            onClick={handleSend}
            className="p-2.5 rounded-full gradient-primary shrink-0 hover:opacity-90 transition-opacity"
          >
            <Send className="w-4 h-4 text-white" />
          </motion.button>
        ) : (
          <motion.button
            key="mic"
            initial={{ scale: 0 }}
            animate={{ scale: 1 }}
            onClick={onToggleRecording}
            className={cn(
              'p-2.5 rounded-full shrink-0 transition-all',
              isRecording
                ? 'bg-red-500 glow-pink'
                : 'bg-[#7C3AED] hover:opacity-90'
            )}
          >
            <Mic className="w-4 h-4 text-white" />
          </motion.button>
        )}
      </div>
    </div>
  )
}
