'use client'

import { useEffect, useState, useRef, useCallback } from 'react'
import { motion, AnimatePresence } from 'framer-motion'
import { useZaxoStore, type AppTab, type ZaxoMessage } from '@/lib/store'
import { DEMO_CHATS, DEMO_MESSAGES, DEMO_CALLS, DEMO_STATUSES, DEMO_USERS, formatTime } from '@/lib/zaxo-data'
import { ChatListItem } from '@/components/zaxo/chat-list-item'
import { MessageBubble } from '@/components/zaxo/message-bubble'
import { ChatHeader } from '@/components/zaxo/chat-header'
import { MessageInput } from '@/components/zaxo/message-input'
import { EncryptionBanner } from '@/components/zaxo/encryption-banner'
import { TypingIndicator } from '@/components/zaxo/typing-indicator'
import { CallListItem } from '@/components/zaxo/call-list-item'
import { StatusListItem } from '@/components/zaxo/status-list-item'
import { Avatar } from '@/components/zaxo/avatar'
import { GlassCard } from '@/components/zaxo/glass-card'
import {
  MessageCircle, Phone, Video, Settings, Search, MoreVertical,
  ArrowDown, Pin, BellOff, Delete, CheckCheck, Archive,
  Plus, Camera, Edit3, QrCode, Shield, Palette, Bell,
  HardDrive, HelpCircle, Info, Moon, Lock, Users,
  PhoneCall, PhoneMissed, PhoneOutgoing, PhoneIncoming,
  ChevronRight, LogOut, User, Star, Sparkles, Heart,
  Globe, Zap, Eye, Volume2, X, Send, MessageSquare, Mic as MicIcon
} from 'lucide-react'

// ==================== LANDING PAGE ====================

function LandingPage() {
  const setViewMode = useZaxoStore((s) => s.setViewMode)

  const features = [
    { icon: MessageCircle, title: 'Free Messaging', desc: 'Send unlimited messages, photos, and videos for free', color: 'from-violet-500 to-fuchsia-500' },
    { icon: Phone, title: 'Crystal Clear Calls', desc: 'HD voice and video calls with anyone worldwide', color: 'from-emerald-400 to-cyan-500' },
    { icon: Shield, title: 'End-to-End Encrypted', desc: 'Your messages are secured with military-grade encryption', color: 'from-pink-500 to-rose-500' },
    { icon: Users, title: 'Group Chats', desc: 'Create groups for family, friends, and work', color: 'from-amber-400 to-orange-500' },
    { icon: Zap, title: 'Lightning Fast', desc: 'Messages delivered instantly with cutting-edge technology', color: 'from-blue-500 to-indigo-500' },
    { icon: Globe, title: '100% Free Forever', desc: 'No hidden costs, no subscriptions, no limits', color: 'from-teal-400 to-emerald-500' },
  ]

  const stats = [
    { label: 'Active Users', value: '2M+', icon: Users },
    { label: 'Messages Daily', value: '50M+', icon: MessageCircle },
    { label: 'Countries', value: '150+', icon: Globe },
    { label: 'Uptime', value: '99.9%', icon: Zap },
  ]

  return (
    <div className="min-h-screen overflow-y-auto scrollbar-thin bg-[#0F0F1A]">
      {/* Hero Section */}
      <section className="relative min-h-screen flex flex-col items-center justify-center px-4 py-20 overflow-hidden">
        {/* Animated background orbs */}
        <div className="absolute inset-0 overflow-hidden pointer-events-none">
          <motion.div
            className="absolute w-[500px] h-[500px] rounded-full opacity-20"
            style={{
              background: 'radial-gradient(circle, #7C3AED 0%, transparent 70%)',
              left: '10%',
              top: '10%',
            }}
            animate={{
              x: [0, 50, -30, 0],
              y: [0, -30, 40, 0],
              scale: [1, 1.1, 0.9, 1],
            }}
            transition={{ duration: 15, repeat: Infinity, ease: 'easeInOut' }}
          />
          <motion.div
            className="absolute w-[400px] h-[400px] rounded-full opacity-15"
            style={{
              background: 'radial-gradient(circle, #06D6A0 0%, transparent 70%)',
              right: '5%',
              top: '30%',
            }}
            animate={{
              x: [0, -40, 30, 0],
              y: [0, 50, -20, 0],
              scale: [1, 0.9, 1.1, 1],
            }}
            transition={{ duration: 18, repeat: Infinity, ease: 'easeInOut' }}
          />
          <motion.div
            className="absolute w-[350px] h-[350px] rounded-full opacity-15"
            style={{
              background: 'radial-gradient(circle, #F72585 0%, transparent 70%)',
              left: '30%',
              bottom: '10%',
            }}
            animate={{
              x: [0, 60, -20, 0],
              y: [0, -40, 30, 0],
              scale: [1, 1.15, 0.85, 1],
            }}
            transition={{ duration: 20, repeat: Infinity, ease: 'easeInOut' }}
          />
        </div>

        {/* Logo */}
        <motion.div
          initial={{ scale: 0, rotate: -180 }}
          animate={{ scale: 1, rotate: 0 }}
          transition={{ type: 'spring', duration: 1.2, bounce: 0.4 }}
          className="relative mb-8"
        >
          <div className="w-28 h-28 rounded-3xl gradient-primary flex items-center justify-center glow-purple shadow-2xl">
            <span className="text-5xl font-bold text-white">Z</span>
          </div>
          {/* Pulse rings */}
          {[0, 1, 2].map((i) => (
            <motion.div
              key={i}
              className="absolute inset-0 rounded-3xl border-2 border-[#7C3AED]"
              animate={{ scale: [1, 2], opacity: [0.5, 0] }}
              transition={{
                duration: 2,
                repeat: Infinity,
                delay: i * 0.6,
                ease: 'easeOut',
              }}
            />
          ))}
        </motion.div>

        {/* Title */}
        <motion.h1
          initial={{ opacity: 0, y: 30 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ delay: 0.5, duration: 0.8 }}
          className="text-5xl sm:text-7xl font-bold mb-4 text-center"
        >
          <span className="text-gradient">Zaxo</span>
        </motion.h1>

        <motion.p
          initial={{ opacity: 0, y: 20 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ delay: 0.7, duration: 0.8 }}
          className="text-xl sm:text-2xl text-[#B0B0C3] mb-2 text-center"
        >
          Message & Call Freely.
        </motion.p>

        <motion.p
          initial={{ opacity: 0, y: 20 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ delay: 0.9, duration: 0.8 }}
          className="text-lg text-[#7C3AED] font-semibold mb-10 text-center glow-text-purple"
        >
          100% Free Forever ✨
        </motion.p>

        {/* CTA Buttons */}
        <motion.div
          initial={{ opacity: 0, y: 20 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ delay: 1.1, duration: 0.8 }}
          className="flex flex-col sm:flex-row items-center gap-4"
        >
          <motion.button
            whileHover={{ scale: 1.05, boxShadow: '0 0 30px rgba(124, 58, 237, 0.5)' }}
            whileTap={{ scale: 0.95 }}
            onClick={() => setViewMode('app')}
            className="px-8 py-4 gradient-primary rounded-2xl text-white font-semibold text-lg shadow-xl flex items-center gap-2"
          >
            <MessageCircle className="w-5 h-5" />
            Try Zaxo Now
          </motion.button>
          <motion.button
            whileHover={{ scale: 1.05 }}
            whileTap={{ scale: 0.95 }}
            className="px-8 py-4 rounded-2xl text-white font-semibold text-lg border border-[#3A3A5C] hover:border-[#7C3AED] hover:bg-[#7C3AED]/10 transition-all flex items-center gap-2"
          >
            Learn More
            <ChevronRight className="w-5 h-5" />
          </motion.button>
        </motion.div>

        {/* Phone mockup */}
        <motion.div
          initial={{ opacity: 0, y: 60 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ delay: 1.3, duration: 1 }}
          className="mt-16 w-full max-w-sm"
        >
          <div className="relative rounded-[2.5rem] border-2 border-[#3A3A5C] bg-[#1A1A2E] p-2 shadow-2xl overflow-hidden">
            <div className="rounded-[2rem] overflow-hidden">
              {/* Mock chat screen */}
              <div className="bg-[#0F0F1A] p-4">
                <div className="flex items-center gap-3 mb-4 glass-strong rounded-xl p-3">
                  <div className="w-8 h-8 rounded-full bg-gradient-to-br from-violet-500 to-fuchsia-500" />
                  <div>
                    <p className="text-white text-sm font-semibold">Sarah Chen</p>
                    <p className="text-[#06D6A0] text-xs">Online</p>
                  </div>
                </div>
                {/* Messages */}
                <div className="space-y-2">
                  <motion.div
                    initial={{ opacity: 0, x: -20 }}
                    animate={{ opacity: 1, x: 0 }}
                    transition={{ delay: 2, duration: 0.5 }}
                    className="message-bubble-received p-2.5 max-w-[70%]"
                  >
                    <p className="text-white text-xs">Hey! Have you tried Zaxo? 🎉</p>
                  </motion.div>
                  <motion.div
                    initial={{ opacity: 0, x: 20 }}
                    animate={{ opacity: 1, x: 0 }}
                    transition={{ delay: 2.3, duration: 0.5 }}
                    className="message-bubble-sent p-2.5 max-w-[70%] ml-auto"
                  >
                    <p className="text-white text-xs">Yes! The design is amazing! 💜</p>
                  </motion.div>
                  <motion.div
                    initial={{ opacity: 0, x: -20 }}
                    animate={{ opacity: 1, x: 0 }}
                    transition={{ delay: 2.6, duration: 0.5 }}
                    className="message-bubble-received p-2.5 max-w-[70%]"
                  >
                    <p className="text-white text-xs">And it&apos;s 100% free! ✨</p>
                  </motion.div>
                </div>
              </div>
            </div>
          </div>
        </motion.div>

        {/* Scroll indicator */}
        <motion.div
          animate={{ y: [0, 10, 0] }}
          transition={{ duration: 2, repeat: Infinity }}
          className="absolute bottom-8"
        >
          <ArrowDown className="w-6 h-6 text-[#B0B0C3]" />
        </motion.div>
      </section>

      {/* Features Section */}
      <section className="px-4 py-20 max-w-6xl mx-auto">
        <motion.div
          initial={{ opacity: 0 }}
          whileInView={{ opacity: 1 }}
          viewport={{ once: true }}
          className="text-center mb-16"
        >
          <h2 className="text-3xl sm:text-5xl font-bold text-white mb-4">
            Why Choose <span className="text-gradient">Zaxo</span>?
          </h2>
          <p className="text-lg text-[#B0B0C3] max-w-2xl mx-auto">
            Everything you need to stay connected, with features that put privacy and design first.
          </p>
        </motion.div>

        <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-6">
          {features.map((feature, i) => (
            <motion.div
              key={feature.title}
              initial={{ opacity: 0, y: 30 }}
              whileInView={{ opacity: 1, y: 0 }}
              viewport={{ once: true }}
              transition={{ delay: i * 0.1 }}
            >
              <GlassCard
                variant="default"
                glow="none"
                whileHover={{ scale: 1.02, y: -4 }}
                className="p-6 h-full"
              >
                <div className={`w-12 h-12 rounded-xl bg-gradient-to-br ${feature.color} flex items-center justify-center mb-4`}>
                  <feature.icon className="w-6 h-6 text-white" />
                </div>
                <h3 className="text-lg font-semibold text-white mb-2">{feature.title}</h3>
                <p className="text-sm text-[#B0B0C3]">{feature.desc}</p>
              </GlassCard>
            </motion.div>
          ))}
        </div>
      </section>

      {/* Stats Section */}
      <section className="px-4 py-20">
        <div className="max-w-4xl mx-auto glass-strong rounded-3xl p-8 sm:p-12">
          <div className="grid grid-cols-2 sm:grid-cols-4 gap-8">
            {stats.map((stat, i) => (
              <motion.div
                key={stat.label}
                initial={{ opacity: 0, scale: 0.8 }}
                whileInView={{ opacity: 1, scale: 1 }}
                viewport={{ once: true }}
                transition={{ delay: i * 0.1, type: 'spring' }}
                className="text-center"
              >
                <stat.icon className="w-6 h-6 text-[#7C3AED] mx-auto mb-2" />
                <p className="text-2xl sm:text-3xl font-bold text-gradient">{stat.value}</p>
                <p className="text-sm text-[#B0B0C3] mt-1">{stat.label}</p>
              </motion.div>
            ))}
          </div>
        </div>
      </section>

      {/* Download CTA */}
      <section className="px-4 py-20 max-w-4xl mx-auto text-center">
        <motion.div
          initial={{ opacity: 0, y: 30 }}
          whileInView={{ opacity: 1, y: 0 }}
          viewport={{ once: true }}
        >
          <h2 className="text-3xl sm:text-5xl font-bold text-white mb-4">
            Ready to <span className="text-gradient">Get Started</span>?
          </h2>
          <p className="text-lg text-[#B0B0C3] mb-8">
            Join millions of users who trust Zaxo for their daily communication.
          </p>
          <motion.button
            whileHover={{ scale: 1.05, boxShadow: '0 0 40px rgba(124, 58, 237, 0.5)' }}
            whileTap={{ scale: 0.95 }}
            onClick={() => setViewMode('app')}
            className="px-10 py-5 gradient-primary rounded-2xl text-white font-bold text-xl shadow-2xl animate-pulse-glow"
          >
            Try Zaxo Web App →
          </motion.button>
        </motion.div>
      </section>

      {/* Footer */}
      <footer className="border-t border-[#3A3A5C] px-4 py-8 mt-auto">
        <div className="max-w-6xl mx-auto flex flex-col sm:flex-row items-center justify-between gap-4">
          <div className="flex items-center gap-2">
            <div className="w-8 h-8 rounded-lg gradient-primary flex items-center justify-center">
              <span className="text-white font-bold text-sm">Z</span>
            </div>
            <span className="text-white font-semibold">Zaxo</span>
            <span className="text-[#B0B0C3] text-sm">© 2026</span>
          </div>
          <div className="flex items-center gap-6 text-sm text-[#B0B0C3]">
            <span className="hover:text-white cursor-pointer transition-colors">Privacy</span>
            <span className="hover:text-white cursor-pointer transition-colors">Terms</span>
            <span className="hover:text-white cursor-pointer transition-colors">Contact</span>
          </div>
        </div>
      </footer>
    </div>
  )
}

// ==================== CHAT LIST SCREEN ====================

function ChatListScreen() {
  const { chats, setCurrentChatId, searchQuery, setSearchQuery, isSearchOpen, setIsSearchOpen } = useZaxoStore()

  const filteredChats = chats.filter((chat) => {
    if (!searchQuery) return !chat.isArchived
    const name = chat.isGroup ? chat.groupName || '' : chat.participants[0]?.name || ''
    return name.toLowerCase().includes(searchQuery.toLowerCase())
  })

  const pinnedChats = filteredChats.filter((c) => c.isPinned)
  const recentChats = filteredChats.filter((c) => !c.isPinned)

  return (
    <div className="flex flex-col h-full">
      {/* Header */}
      <div className="glass-strong px-4 py-3">
        <div className="flex items-center justify-between mb-3">
          <h1 className="text-2xl font-bold text-gradient-purple">Zaxo</h1>
          <div className="flex items-center gap-2">
            <button
              onClick={() => setIsSearchOpen(!isSearchOpen)}
              className="p-2 rounded-full hover:bg-white/5 transition-colors"
            >
              <Search className="w-5 h-5 text-[#B0B0C3]" />
            </button>
            <button className="p-2 rounded-full hover:bg-white/5 transition-colors">
              <MoreVertical className="w-5 h-5 text-[#B0B0C3]" />
            </button>
          </div>
        </div>

        {/* Search bar */}
        <AnimatePresence>
          {isSearchOpen && (
            <motion.div
              initial={{ height: 0, opacity: 0 }}
              animate={{ height: 'auto', opacity: 1 }}
              exit={{ height: 0, opacity: 0 }}
              className="overflow-hidden"
            >
              <div className="flex items-center gap-2 bg-[#252540] rounded-xl px-3 py-2">
                <Search className="w-4 h-4 text-[#B0B0C3] shrink-0" />
                <input
                  type="text"
                  value={searchQuery}
                  onChange={(e) => setSearchQuery(e.target.value)}
                  placeholder="Search chats..."
                  className="flex-1 bg-transparent text-white text-sm placeholder-[#6B7280] outline-none"
                  autoFocus
                />
                {searchQuery && (
                  <button onClick={() => setSearchQuery('')}>
                    <X className="w-4 h-4 text-[#B0B0C3]" />
                  </button>
                )}
              </div>
            </motion.div>
          )}
        </AnimatePresence>
      </div>

      {/* Chat list */}
      <div className="flex-1 overflow-y-auto scrollbar-thin">
        {pinnedChats.length > 0 && (
          <>
            <div className="flex items-center gap-2 px-4 py-2 text-xs text-[#B0B0C3] font-semibold sticky top-0 bg-[#0F0F1A]/80 backdrop-blur-sm z-10">
              <Pin className="w-3 h-3" />
              PINNED
            </div>
            {pinnedChats.map((chat, i) => (
              <ChatListItem
                key={chat.id}
                chat={chat}
                currentUserId="me"
                onClick={() => setCurrentChatId(chat.id)}
                index={i}
              />
            ))}
          </>
        )}

        <div className="flex items-center gap-2 px-4 py-2 text-xs text-[#B0B0C3] font-semibold sticky top-0 bg-[#0F0F1A]/80 backdrop-blur-sm z-10">
          <MessageCircle className="w-3 h-3" />
          RECENT
        </div>

        {recentChats.length > 0 ? (
          recentChats.map((chat, i) => (
            <ChatListItem
              key={chat.id}
              chat={chat}
              currentUserId="me"
              onClick={() => setCurrentChatId(chat.id)}
              index={pinnedChats.length + i}
            />
          ))
        ) : (
          <div className="flex flex-col items-center justify-center py-20 px-4">
            <motion.div
              animate={{ y: [0, -10, 0] }}
              transition={{ duration: 3, repeat: Infinity }}
            >
              <MessageCircle className="w-16 h-16 text-[#3A3A5C] mb-4" />
            </motion.div>
            <p className="text-[#B0B0C3] text-center">No conversations yet</p>
            <p className="text-sm text-[#6B7280] text-center mt-1">Start a new chat to begin messaging</p>
          </div>
        )}
      </div>

      {/* FAB */}
      <motion.button
        whileHover={{ scale: 1.1 }}
        whileTap={{ scale: 0.9 }}
        className="absolute bottom-6 right-6 w-14 h-14 rounded-2xl gradient-primary shadow-xl flex items-center justify-center glow-purple z-20"
      >
        <Edit3 className="w-6 h-6 text-white" />
      </motion.button>
    </div>
  )
}

// ==================== CONVERSATION SCREEN ====================

function ConversationScreen() {
  const { currentChatId, chats, messages, setCurrentChatId, addMessage, replyToMessage, setReplyToMessage, isTyping } = useZaxoStore()
  const messagesEndRef = useRef<HTMLDivElement>(null)
  const otherUserIdRef = useRef<string>('')

  const chat = chats.find((c) => c.id === currentChatId)
  const chatMessages = currentChatId ? (messages[currentChatId] || []) : []
  const otherUser = chat?.participants.find((p) => p.id !== 'me') || chat?.participants[0]
  const showTyping = currentChatId ? isTyping[currentChatId] : false

  // Keep a ref to the other user id so the timeout can read it without stale closures
  otherUserIdRef.current = otherUser?.id || 'user1'

  useEffect(() => {
    messagesEndRef.current?.scrollIntoView({ behavior: 'smooth' })
  }, [chatMessages.length])

  const handleSend = useCallback((content: string) => {
    if (!currentChatId) return

    const newMessage: ZaxoMessage = {
      id: `msg_${Date.now()}`,
      chatId: currentChatId,
      senderId: 'me',
      type: 'text',
      content,
      isStarred: false,
      status: 'sent',
      timestamp: new Date().toISOString(),
      replyTo: replyToMessage?.id,
    }

    addMessage(currentChatId, newMessage)
    setReplyToMessage(null)

    const uid = otherUserIdRef.current
    const chatIdCopy = currentChatId

    // If chatting with AI Assistant, use LLM API
    if (uid === 'ai-assistant') {
      // Show typing indicator
      useZaxoStore.getState().setTyping(chatIdCopy, true)

      fetch('/api/zaxo/ai-chat', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ message: content, chatId: chatIdCopy }),
      })
        .then((res) => res.json())
        .then((data) => {
          const aiReply: ZaxoMessage = {
            id: `msg_${Date.now()}_ai`,
            chatId: chatIdCopy,
            senderId: 'ai-assistant',
            type: 'text',
            content: data.response || data.error || 'Something went wrong. Try again!',
            isStarred: false,
            status: 'read',
            timestamp: new Date().toISOString(),
          }
          addMessage(chatIdCopy, aiReply)
          useZaxoStore.getState().setTyping(chatIdCopy, false)
        })
        .catch(() => {
          useZaxoStore.getState().setTyping(chatIdCopy, false)
        })
    } else {
      // Simulate reply for other users
      setTimeout(() => {
        const autoReply: ZaxoMessage = {
          id: `msg_${Date.now()}_reply`,
          chatId: chatIdCopy,
          senderId: uid,
          type: 'text',
          content: getAutoReply(content),
          isStarred: false,
          status: 'read',
          timestamp: new Date().toISOString(),
        }
        addMessage(chatIdCopy, autoReply)
      }, 1500 + Math.random() * 2000)
    }
  }, [currentChatId, replyToMessage?.id, addMessage, setReplyToMessage])

  if (!chat || !otherUser) return null

  return (
    <div className="flex flex-col h-full">
      <ChatHeader
        user={chat.isGroup ? undefined : otherUser}
        groupName={chat.groupName}
        groupAvatar={chat.groupAvatar}
        isGroup={chat.isGroup}
        isOnline={otherUser.isOnline}
        isTyping={showTyping}
        membersCount={chat.participants.length}
        onBack={() => setCurrentChatId(null)}
        onAudioCall={() => {}}
        onVideoCall={() => {}}
        onInfo={() => {}}
      />

      {/* Messages area */}
      <div className="flex-1 overflow-y-auto scrollbar-thin py-3 gradient-mesh">
        <EncryptionBanner />

        {/* Date separator */}
        <div className="flex items-center justify-center my-3">
          <span className="px-3 py-1 rounded-lg bg-[#1A1A2E]/80 text-xs text-[#B0B0C3]">
            Today
          </span>
        </div>

        {chatMessages.map((message, i) => {
          const isMine = message.senderId === 'me'
          const sender = isMine ? undefined : chat.participants.find((p) => p.id === message.senderId)
          const prevMessage = i > 0 ? chatMessages[i - 1] : null
          const showTail = !prevMessage || prevMessage.senderId !== message.senderId

          return (
            <MessageBubble
              key={message.id}
              message={message}
              isMine={isMine}
              sender={sender}
              showAvatar={!isMine}
              showTail={showTail}
              onReply={() => setReplyToMessage(message)}
              index={i}
            />
          )
        })}

        {/* Typing indicator */}
        <AnimatePresence>
          {showTyping && (
            <motion.div
              initial={{ opacity: 0, y: 10 }}
              animate={{ opacity: 1, y: 0 }}
              exit={{ opacity: 0, y: 10 }}
              className="flex items-center gap-2 px-6 py-2"
            >
              <Avatar user={otherUser} size="xs" />
              <div className="message-bubble-received px-4 py-3">
                <TypingIndicator />
              </div>
            </motion.div>
          )}
        </AnimatePresence>

        <div ref={messagesEndRef} />
      </div>

      {/* Input */}
      <MessageInput
        onSend={handleSend}
        replyTo={replyToMessage}
        onCancelReply={() => setReplyToMessage(null)}
      />
    </div>
  )
}

// ==================== STATUS SCREEN ====================

function StatusScreen() {
  const { statuses } = useZaxoStore()
  const [viewingStatus, setViewingStatus] = useState<string | null>(null)
  const [progress, setProgress] = useState(0)

  const currentStatus = statuses.find((s) => s.id === viewingStatus)

  useEffect(() => {
    if (!viewingStatus) return

    let current = 0
    const interval = setInterval(() => {
      current += 2
      if (current >= 100) {
        clearInterval(interval)
        setViewingStatus(null)
        setProgress(100)
      } else {
        setProgress(current)
      }
    }, 100)

    return () => clearInterval(interval)
  }, [viewingStatus, setViewingStatus])

  return (
    <div className="flex flex-col h-full">
      <div className="glass-strong px-4 py-3">
        <h2 className="text-xl font-bold text-white">Status</h2>
      </div>

      <div className="flex-1 overflow-y-auto scrollbar-thin">
        {/* My Status */}
        <StatusListItem isMyStatus onClick={() => {}} />

        <div className="flex items-center gap-2 px-4 py-2 text-xs text-[#B0B0C3] font-semibold">
          <Eye className="w-3 h-3" />
          RECENT UPDATES
        </div>

        {statuses.map((status, i) => (
          <StatusListItem
            key={status.id}
            status={status}
            onClick={() => setViewingStatus(status.id)}
            index={i}
          />
        ))}
      </div>

      {/* Status viewer modal */}
      <AnimatePresence>
        {viewingStatus && currentStatus && (
          <motion.div
            initial={{ opacity: 0 }}
            animate={{ opacity: 1 }}
            exit={{ opacity: 0 }}
            className="fixed inset-0 z-50 bg-[#0F0F1A] flex flex-col"
          >
            {/* Progress bar */}
            <div className="flex gap-1 px-2 pt-2">
              <div className="flex-1 h-0.5 bg-white/20 rounded-full overflow-hidden">
                <motion.div
                  className="h-full bg-white rounded-full"
                  style={{ width: `${progress}%` }}
                />
              </div>
            </div>

            {/* Header */}
            <div className="flex items-center gap-3 px-4 py-3">
              <button onClick={() => setViewingStatus(null)}>
                <X className="w-6 h-6 text-white" />
              </button>
              <Avatar user={currentStatus.user} size="sm" />
              <div>
                <p className="text-white font-semibold text-sm">{currentStatus.user.name}</p>
                <p className="text-white/60 text-xs">{formatTime(currentStatus.timestamp)}</p>
              </div>
            </div>

            {/* Content */}
            <div className="flex-1 flex items-center justify-center p-8">
              <div
                className="w-full max-w-md aspect-[3/4] rounded-3xl flex items-center justify-center p-8"
                style={{ backgroundColor: currentStatus.bgColor || '#7C3AED' }}
              >
                <p className="text-white text-2xl font-semibold text-center">{currentStatus.content}</p>
              </div>
            </div>

            {/* Reply */}
            <div className="flex items-center gap-2 px-4 py-3">
              <input
                type="text"
                placeholder="Reply to status..."
                className="flex-1 bg-[#252540] rounded-full px-4 py-2 text-white text-sm placeholder-[#6B7280] outline-none"
              />
              <button className="p-2 rounded-full bg-[#7C3AED]">
                <Send className="w-5 h-5 text-white" />
              </button>
            </div>
          </motion.div>
        )}
      </AnimatePresence>

      {/* FAB */}
      <motion.button
        whileHover={{ scale: 1.1 }}
        whileTap={{ scale: 0.9 }}
        className="absolute bottom-6 right-6 w-14 h-14 rounded-2xl gradient-secondary shadow-xl flex items-center justify-center z-20"
      >
        <Camera className="w-6 h-6 text-white" />
      </motion.button>
    </div>
  )
}

// ==================== CALLS SCREEN ====================

function CallsScreen() {
  const { calls } = useZaxoStore()
  const [filter, setFilter] = useState<'all' | 'missed' | 'outgoing' | 'incoming'>('all')

  const filteredCalls = calls.filter((call) => {
    if (filter === 'all') return true
    return call.status === filter
  })

  const filterOptions = [
    { key: 'all' as const, label: 'All' },
    { key: 'missed' as const, label: 'Missed' },
    { key: 'outgoing' as const, label: 'Outgoing' },
    { key: 'incoming' as const, label: 'Incoming' },
  ]

  return (
    <div className="flex flex-col h-full">
      <div className="glass-strong px-4 py-3">
        <h2 className="text-xl font-bold text-white mb-3">Calls</h2>
        <div className="flex gap-2">
          {filterOptions.map((opt) => (
            <button
              key={opt.key}
              onClick={() => setFilter(opt.key)}
              className={`px-4 py-1.5 rounded-full text-sm font-medium transition-all ${
                filter === opt.key
                  ? 'gradient-primary text-white'
                  : 'bg-[#252540] text-[#B0B0C3] hover:bg-[#3A3A5C]'
              }`}
            >
              {opt.label}
            </button>
          ))}
        </div>
      </div>

      <div className="flex-1 overflow-y-auto scrollbar-thin">
        {filteredCalls.length > 0 ? (
          filteredCalls.map((call, i) => (
            <CallListItem key={call.id} call={call} index={i} />
          ))
        ) : (
          <div className="flex flex-col items-center justify-center py-20 px-4">
            <motion.div
              animate={{ y: [0, -10, 0] }}
              transition={{ duration: 3, repeat: Infinity }}
            >
              <Phone className="w-16 h-16 text-[#3A3A5C] mb-4" />
            </motion.div>
            <p className="text-[#B0B0C3] text-center">No calls yet</p>
            <p className="text-sm text-[#6B7280] text-center mt-1">
              Start a call to see your history here
            </p>
          </div>
        )}
      </div>

      {/* FAB */}
      <motion.button
        whileHover={{ scale: 1.1 }}
        whileTap={{ scale: 0.9 }}
        className="absolute bottom-6 right-6 w-14 h-14 rounded-2xl gradient-primary shadow-xl flex items-center justify-center glow-purple z-20"
      >
        <Phone className="w-6 h-6 text-white" />
      </motion.button>
    </div>
  )
}

// ==================== SETTINGS SCREEN ====================

function SettingsScreen() {
  const { currentUser } = useZaxoStore()

  const settingGroups = [
    {
      items: [
        { icon: QrCode, label: 'QR Code', desc: 'Scan or share your QR code' },
        { icon: Shield, label: 'Privacy', desc: 'Block contacts, disappearing messages' },
        { icon: Lock, label: 'Security', desc: 'Two-step verification, encryption' },
      ]
    },
    {
      items: [
        { icon: Palette, label: 'Appearance', desc: 'Theme, wallpaper, font size' },
        { icon: Bell, label: 'Notifications', desc: 'Message tones, vibration, LED' },
        { icon: HardDrive, label: 'Storage & Data', desc: 'Usage, auto-download, network' },
      ]
    },
    {
      items: [
        { icon: HelpCircle, label: 'Help', desc: 'FAQ, contact support, report' },
        { icon: Info, label: 'About Zaxo', desc: 'Version 1.0.0, licenses, terms' },
      ]
    },
  ]

  return (
    <div className="flex flex-col h-full">
      <div className="glass-strong px-4 py-3">
        <h2 className="text-xl font-bold text-white">Settings</h2>
      </div>

      <div className="flex-1 overflow-y-auto scrollbar-thin">
        {/* Profile card */}
        <motion.div
          initial={{ opacity: 0, y: 10 }}
          animate={{ opacity: 1, y: 0 }}
          className="flex items-center gap-4 px-4 py-4 cursor-pointer hover:bg-white/5 transition-colors"
        >
          <Avatar user={currentUser} size="lg" />
          <div className="flex-1 min-w-0">
            <h3 className="font-semibold text-white text-lg">{currentUser.name}</h3>
            <p className="text-sm text-[#B0B0C3]">{currentUser.about}</p>
          </div>
          <QrCode className="w-5 h-5 text-[#7C3AED] shrink-0" />
        </motion.div>

        {/* Settings groups */}
        {settingGroups.map((group, gi) => (
          <div key={gi}>
            <div className="space-y-0">
              {group.items.map((item, i) => (
                <motion.div
                  key={item.label}
                  initial={{ opacity: 0, x: -10 }}
                  animate={{ opacity: 1, x: 0 }}
                  transition={{ delay: (gi * 3 + i) * 0.05 }}
                  className="flex items-center gap-4 px-4 py-3 cursor-pointer hover:bg-white/5 transition-colors"
                >
                  <div className="w-10 h-10 rounded-xl bg-[#252540] flex items-center justify-center shrink-0">
                    <item.icon className="w-5 h-5 text-[#B0B0C3]" />
                  </div>
                  <div className="flex-1 min-w-0">
                    <p className="text-white text-[15px]">{item.label}</p>
                    <p className="text-xs text-[#B0B0C3]">{item.desc}</p>
                  </div>
                  <ChevronRight className="w-4 h-4 text-[#6B7280] shrink-0" />
                </motion.div>
              ))}
            </div>
            {gi < settingGroups.length - 1 && (
              <div className="h-2 bg-[#0F0F1A]" />
            )}
          </div>
        ))}

        {/* Logout */}
        <div className="h-2 bg-[#0F0F1A]" />
        <div className="flex items-center justify-center gap-2 px-4 py-4 cursor-pointer hover:bg-white/5 transition-colors">
          <LogOut className="w-5 h-5 text-red-400" />
          <span className="text-red-400 font-medium">Log Out</span>
        </div>

        {/* Version info */}
        <div className="text-center py-4 text-xs text-[#6B7280]">
          <p>from <span className="text-gradient font-semibold">zaxo.eu.cc</span></p>
          <p className="mt-1">Zaxo v1.0.0</p>
        </div>
      </div>
    </div>
  )
}

// ==================== BOTTOM NAV ====================

function BottomNav() {
  const { appTab, setAppTab } = useZaxoStore()

  const tabs: { key: AppTab; label: string; icon: typeof MessageCircle; activeIcon: typeof MessageCircle }[] = [
    { key: 'chats', label: 'Chats', icon: MessageCircle, activeIcon: MessageCircle },
    { key: 'status', label: 'Status', icon: Eye, activeIcon: Eye },
    { key: 'calls', label: 'Calls', icon: Phone, activeIcon: Phone },
    { key: 'settings', label: 'Settings', icon: Settings, activeIcon: Settings },
  ]

  return (
    <div className="glass-strong border-t border-[#3A3A5C]/50">
      <div className="flex items-center justify-around py-1">
        {tabs.map((tab) => {
          const isActive = appTab === tab.key
          const Icon = isActive ? tab.activeIcon : tab.icon

          return (
            <button
              key={tab.key}
              onClick={() => setAppTab(tab.key)}
              className="flex flex-col items-center gap-0.5 py-2 px-4 relative"
            >
              <motion.div
                animate={{ scale: isActive ? 1.1 : 1, y: isActive ? -2 : 0 }}
                transition={{ type: 'spring', stiffness: 400, damping: 17 }}
              >
                <Icon
                  className={`w-5 h-5 transition-colors ${
                    isActive ? 'text-[#7C3AED]' : 'text-[#B0B0C3]'
                  }`}
                  fill={isActive ? 'currentColor' : 'none'}
                  strokeWidth={isActive ? 1.5 : 1.5}
                />
              </motion.div>
              <span
                className={`text-[10px] font-medium transition-colors ${
                  isActive ? 'text-[#7C3AED]' : 'text-[#B0B0C3]'
                }`}
              >
                {tab.label}
              </span>
              {isActive && (
                <motion.div
                  layoutId="navIndicator"
                  className="absolute -bottom-1 w-6 h-0.5 rounded-full gradient-primary"
                  transition={{ type: 'spring', stiffness: 500, damping: 30 }}
                />
              )}
            </button>
          )
        })}
      </div>
    </div>
  )
}

// ==================== ACTIVE CALL OVERLAY ====================

function ActiveCallOverlay() {
  const { isCallActive, activeCallType, activeCallUser, setIsCallActive, setActiveCallType, setActiveCallUser } = useZaxoStore()
  const [callDuration, setCallDuration] = useState(0)

  useEffect(() => {
    if (!isCallActive) return

    const interval = setInterval(() => {
      setCallDuration((prev) => prev + 1)
    }, 1000)

    return () => clearInterval(interval)
  }, [isCallActive])

  const formatDuration = (seconds: number) => {
    const mins = Math.floor(seconds / 60)
    const secs = seconds % 60
    return `${mins.toString().padStart(2, '0')}:${secs.toString().padStart(2, '0')}`
  }

  if (!isCallActive || !activeCallUser) return null

  return (
    <motion.div
      initial={{ opacity: 0 }}
      animate={{ opacity: 1 }}
      exit={{ opacity: 0 }}
      className="fixed inset-0 z-50 bg-[#0F0F1A] flex flex-col"
    >
      {/* Background gradient */}
      <div className="absolute inset-0 gradient-mesh" />

      {/* Content */}
      <div className="relative flex-1 flex flex-col items-center justify-center gap-6">
        {/* Avatar with pulse rings */}
        <div className="relative">
          {[0, 1, 2].map((i) => (
            <motion.div
              key={i}
              className="absolute inset-0 rounded-full border border-[#7C3AED]/30"
              animate={{ scale: [1, 2.5], opacity: [0.5, 0] }}
              transition={{ duration: 2.5, repeat: Infinity, delay: i * 0.8 }}
            />
          ))}
          <motion.div
            animate={{ scale: [1, 1.05, 1] }}
            transition={{ duration: 2, repeat: Infinity, ease: 'easeInOut' }}
          >
            <Avatar user={activeCallUser} size="xl" />
          </motion.div>
        </div>

        <motion.div
          animate={{ y: [0, -5, 0] }}
          transition={{ duration: 3, repeat: Infinity, ease: 'easeInOut' }}
          className="text-center"
        >
          <h2 className="text-2xl font-bold text-white">{activeCallUser.name}</h2>
          <p className="text-[#B0B0C3] mt-1">
            {callDuration === 0 ? 'Calling...' : formatDuration(callDuration)}
          </p>
          <p className="text-sm text-[#7C3AED] mt-1">
            {activeCallType === 'video' ? '📹 Video Call' : '📞 Audio Call'}
          </p>
        </motion.div>
      </div>

      {/* Call controls */}
      <div className="relative flex items-center justify-center gap-8 py-12">
        <motion.button
          whileTap={{ scale: 0.9 }}
          className="w-14 h-14 rounded-full bg-[#252540] flex items-center justify-center"
        >
          <Volume2 className="w-6 h-6 text-white" />
        </motion.button>
        <motion.button
          whileTap={{ scale: 0.9 }}
          className="w-14 h-14 rounded-full bg-[#252540] flex items-center justify-center"
        >
          <Video className="w-6 h-6 text-white" />
        </motion.button>
        <motion.button
          whileTap={{ scale: 0.9 }}
          onClick={() => {
            setIsCallActive(false)
            setActiveCallType(null)
            setActiveCallUser(null)
          }}
          className="w-16 h-16 rounded-full bg-red-500 flex items-center justify-center glow-pink"
        >
          <Phone className="w-7 h-7 text-white rotate-[135deg]" />
        </motion.button>
        <motion.button
          whileTap={{ scale: 0.9 }}
          className="w-14 h-14 rounded-full bg-[#252540] flex items-center justify-center"
        >
          <MicIcon className="w-6 h-6 text-white" />
        </motion.button>
      </div>
    </motion.div>
  )
}

// ==================== MAIN APP VIEW ====================

function AppView() {
  const { appTab, currentChatId, chatViewMode, setViewMode } = useZaxoStore()

  return (
    <div className="flex flex-col h-full max-w-lg mx-auto relative">
      {/* App content */}
      <div className="flex-1 overflow-hidden relative">
        <AnimatePresence mode="wait">
          {appTab === 'chats' && (
            <motion.div
              key="chats"
              initial={{ opacity: 0, x: -20 }}
              animate={{ opacity: 1, x: 0 }}
              exit={{ opacity: 0, x: 20 }}
              className="h-full"
            >
              {currentChatId && chatViewMode === 'conversation' ? (
                <ConversationScreen />
              ) : (
                <ChatListScreen />
              )}
            </motion.div>
          )}

          {appTab === 'status' && (
            <motion.div
              key="status"
              initial={{ opacity: 0, x: -20 }}
              animate={{ opacity: 1, x: 0 }}
              exit={{ opacity: 0, x: 20 }}
              className="h-full"
            >
              <StatusScreen />
            </motion.div>
          )}

          {appTab === 'calls' && (
            <motion.div
              key="calls"
              initial={{ opacity: 0, x: -20 }}
              animate={{ opacity: 1, x: 0 }}
              exit={{ opacity: 0, x: 20 }}
              className="h-full"
            >
              <CallsScreen />
            </motion.div>
          )}

          {appTab === 'settings' && (
            <motion.div
              key="settings"
              initial={{ opacity: 0, x: -20 }}
              animate={{ opacity: 1, x: 0 }}
              exit={{ opacity: 0, x: 20 }}
              className="h-full"
            >
              <SettingsScreen />
            </motion.div>
          )}
        </AnimatePresence>
      </div>

      {/* Bottom nav (hidden when in conversation) */}
      {!(appTab === 'chats' && currentChatId) && <BottomNav />}

      {/* Back to landing button */}
      <motion.button
        whileHover={{ scale: 1.05 }}
        whileTap={{ scale: 0.95 }}
        onClick={() => setViewMode('landing')}
        className="absolute top-4 right-4 px-3 py-1.5 rounded-full glass-light text-xs text-[#B0B0C3] hover:text-white z-30 transition-colors"
      >
        ← Back to Home
      </motion.button>
    </div>
  )
}

// ==================== DESKTOP APP VIEW (with sidebar) ====================

function DesktopAppView() {
  const { appTab, setAppTab, chats, currentChatId, setCurrentChatId, messages, addMessage, replyToMessage, setReplyToMessage, isTyping } = useZaxoStore()
  const messagesEndRef = useRef<HTMLDivElement>(null)
  const otherUserIdRef = useRef<string>('')

  const selectedChat = chats.find((c) => c.id === currentChatId)
  const chatMessages = currentChatId ? (messages[currentChatId] || []) : []
  const otherUser = selectedChat?.participants.find((p) => p.id !== 'me') || selectedChat?.participants[0]
  otherUserIdRef.current = otherUser?.id || 'user1'

  useEffect(() => {
    messagesEndRef.current?.scrollIntoView({ behavior: 'smooth' })
  }, [chatMessages.length])

  const handleSend = useCallback((content: string) => {
    if (!currentChatId) return

    const newMessage: ZaxoMessage = {
      id: `msg_${Date.now()}`,
      chatId: currentChatId,
      senderId: 'me',
      type: 'text',
      content,
      isStarred: false,
      status: 'sent',
      timestamp: new Date().toISOString(),
      replyTo: replyToMessage?.id,
    }

    addMessage(currentChatId, newMessage)
    setReplyToMessage(null)

    const uid = otherUserIdRef.current
    const chatIdCopy = currentChatId

    // If chatting with AI Assistant, use LLM API
    if (uid === 'ai-assistant') {
      useZaxoStore.getState().setTyping(chatIdCopy, true)

      fetch('/api/zaxo/ai-chat', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ message: content, chatId: chatIdCopy }),
      })
        .then((res) => res.json())
        .then((data) => {
          const aiReply: ZaxoMessage = {
            id: `msg_${Date.now()}_ai`,
            chatId: chatIdCopy,
            senderId: 'ai-assistant',
            type: 'text',
            content: data.response || data.error || 'Something went wrong. Try again!',
            isStarred: false,
            status: 'read',
            timestamp: new Date().toISOString(),
          }
          addMessage(chatIdCopy, aiReply)
          useZaxoStore.getState().setTyping(chatIdCopy, false)
        })
        .catch(() => {
          useZaxoStore.getState().setTyping(chatIdCopy, false)
        })
    } else {
      // Simulate reply
      setTimeout(() => {
        const autoReply: ZaxoMessage = {
          id: `msg_${Date.now()}_reply`,
          chatId: chatIdCopy,
          senderId: uid,
          type: 'text',
          content: getAutoReply(content),
          isStarred: false,
          status: 'read',
          timestamp: new Date().toISOString(),
        }
        addMessage(chatIdCopy, autoReply)
      }, 1500 + Math.random() * 2000)
    }
  }, [currentChatId, replyToMessage?.id, addMessage, setReplyToMessage])

  const sidebarTabs: { key: AppTab; label: string; icon: typeof MessageCircle }[] = [
    { key: 'chats', label: 'Chats', icon: MessageCircle },
    { key: 'status', label: 'Status', icon: Eye },
    { key: 'calls', label: 'Calls', icon: Phone },
    { key: 'settings', label: 'Settings', icon: Settings },
  ]

  return (
    <div className="flex h-full">
      {/* Sidebar */}
      <div className="w-[380px] border-r border-[#3A3A5C]/50 flex flex-col shrink-0">
        {/* Sidebar header */}
        <div className="glass-strong px-4 py-3 flex items-center justify-between">
          <h1 className="text-xl font-bold text-gradient-purple">Zaxo</h1>
          <div className="flex items-center gap-1">
            <button className="p-2 rounded-full hover:bg-white/5 transition-colors">
              <Search className="w-5 h-5 text-[#B0B0C3]" />
            </button>
            <button className="p-2 rounded-full hover:bg-white/5 transition-colors">
              <MoreVertical className="w-5 h-5 text-[#B0B0C3]" />
            </button>
          </div>
        </div>

        {/* Tab switcher */}
        <div className="flex border-b border-[#3A3A5C]/30">
          {sidebarTabs.map((tab) => (
            <button
              key={tab.key}
              onClick={() => setAppTab(tab.key)}
              className={`flex-1 flex items-center justify-center gap-1.5 py-2.5 text-xs font-medium transition-all relative ${
                appTab === tab.key ? 'text-[#7C3AED]' : 'text-[#B0B0C3] hover:text-white'
              }`}
            >
              <tab.icon className="w-4 h-4" />
              {tab.label}
              {appTab === tab.key && (
                <motion.div
                  layoutId="sidebarIndicator"
                  className="absolute bottom-0 left-2 right-2 h-0.5 gradient-primary rounded-full"
                />
              )}
            </button>
          ))}
        </div>

        {/* Sidebar content */}
        <div className="flex-1 overflow-y-auto scrollbar-thin">
          {appTab === 'chats' && (
            <div className="space-y-0">
              {chats.filter((c) => !c.isArchived).map((chat, i) => (
                <ChatListItem
                  key={chat.id}
                  chat={chat}
                  currentUserId="me"
                  isSelected={chat.id === currentChatId}
                  onClick={() => setCurrentChatId(chat.id)}
                  index={i}
                />
              ))}
            </div>
          )}

          {appTab === 'status' && (
            <div>
              <StatusListItem isMyStatus />
              <div className="flex items-center gap-2 px-4 py-2 text-xs text-[#B0B0C3] font-semibold">
                <Eye className="w-3 h-3" /> RECENT UPDATES
              </div>
              {DEMO_STATUSES.map((status, i) => (
                <StatusListItem key={status.id} status={status} index={i} />
              ))}
            </div>
          )}

          {appTab === 'calls' && (
            <div>
              {DEMO_CALLS.map((call, i) => (
                <CallListItem key={call.id} call={call} index={i} />
              ))}
            </div>
          )}

          {appTab === 'settings' && <SettingsScreen />}
        </div>
      </div>

      {/* Main content area */}
      <div className="flex-1 flex flex-col">
        {selectedChat && currentChatId ? (
          <>
            <ChatHeader
              user={selectedChat.isGroup ? undefined : otherUser}
              groupName={selectedChat.groupName}
              groupAvatar={selectedChat.groupAvatar}
              isGroup={selectedChat.isGroup}
              isOnline={otherUser?.isOnline}
              isTyping={currentChatId ? isTyping[currentChatId] : false}
              membersCount={selectedChat.participants.length}
              onAudioCall={() => {}}
              onVideoCall={() => {}}
              onInfo={() => {}}
            />

            <div className="flex-1 overflow-y-auto scrollbar-thin py-3 gradient-mesh">
              <EncryptionBanner />
              <div className="flex items-center justify-center my-3">
                <span className="px-3 py-1 rounded-lg bg-[#1A1A2E]/80 text-xs text-[#B0B0C3]">Today</span>
              </div>

              {chatMessages.map((message, i) => {
                const isMine = message.senderId === 'me'
                const sender = isMine ? undefined : selectedChat.participants.find((p) => p.id === message.senderId)
                const prevMessage = i > 0 ? chatMessages[i - 1] : null
                const showTail = !prevMessage || prevMessage.senderId !== message.senderId

                return (
                  <MessageBubble
                    key={message.id}
                    message={message}
                    isMine={isMine}
                    sender={sender}
                    showAvatar={!isMine}
                    showTail={showTail}
                    onReply={() => setReplyToMessage(message)}
                    index={i}
                  />
                )
              })}
              <div ref={messagesEndRef} />
            </div>

            <MessageInput
              onSend={handleSend}
              replyTo={replyToMessage}
              onCancelReply={() => setReplyToMessage(null)}
            />
          </>
        ) : (
          <div className="flex-1 flex flex-col items-center justify-center gradient-mesh">
            <motion.div
              initial={{ scale: 0 }}
              animate={{ scale: 1 }}
              transition={{ type: 'spring', duration: 0.8 }}
            >
              <div className="w-24 h-24 rounded-3xl gradient-primary flex items-center justify-center mb-6 glow-purple">
                <MessageSquare className="w-12 h-12 text-white" />
              </div>
            </motion.div>
            <h2 className="text-2xl font-bold text-white mb-2">Zaxo Web</h2>
            <p className="text-[#B0B0C3] text-center max-w-sm">
              Select a chat to start messaging. Your messages are end-to-end encrypted.
            </p>
            <div className="flex items-center gap-1.5 mt-3 text-sm text-[#6B7280]">
              <Lock className="w-4 h-4" />
              End-to-end encrypted
            </div>
          </div>
        )}
      </div>
    </div>
  )
}

// ==================== AUTO REPLY ====================

function getAutoReply(message: string): string {
  const replies = [
    "That's awesome! 😊",
    "Haha, I love it! 😂",
    "Sounds great! Let's do it 🎉",
    "Interesting, tell me more! 🤔",
    "Totally agree with you! 💯",
    "No way! That's incredible! 🤩",
    "I was just thinking the same thing! 🤯",
    "Let me check and get back to you 📱",
    "That's so cool! ✨",
    "Wow, you're right! 💜",
    "Can't wait! 🔥",
    "Haha nice one! 😄",
    "Absolutely! 💪",
    "That made my day! 🥰",
    "Perfect timing! ⚡",
  ]

  const lower = message.toLowerCase()
  if (lower.includes('hello') || lower.includes('hi') || lower.includes('hey')) {
    return "Hey there! 👋 How are you?"
  }
  if (lower.includes('how are you')) {
    return "I'm doing great, thanks for asking! 😊 How about you?"
  }
  if (lower.includes('bye') || lower.includes('goodbye')) {
    return "See you later! 👋 Take care!"
  }
  if (lower.includes('thanks') || lower.includes('thank you')) {
    return "You're welcome! Anytime! 😊"
  }
  if (lower.includes('?')) {
    return "Hmm, let me think about that... 🤔 I'd say yes!"
  }

  return replies[Math.floor(Math.random() * replies.length)]
}

// ==================== MAIN PAGE ====================

export default function HomePage() {
  const { viewMode, setViewMode, setChats, setMessages, setCalls, setStatuses } = useZaxoStore()
  const [isMobile, setIsMobile] = useState(false)

  // Initialize demo data
  useEffect(() => {
    setChats(DEMO_CHATS)
    setMessages(DEMO_MESSAGES)
    setCalls(DEMO_CALLS)
    setStatuses(DEMO_STATUSES)
  }, [])

  // Check screen size
  useEffect(() => {
    const check = () => setIsMobile(window.innerWidth < 768)
    check()
    window.addEventListener('resize', check)
    return () => window.removeEventListener('resize', check)
  }, [])

  return (
    <div className="h-screen w-screen overflow-hidden bg-[#0F0F1A]">
      <AnimatePresence mode="wait">
        {viewMode === 'landing' ? (
          <motion.div
            key="landing"
            initial={{ opacity: 0 }}
            animate={{ opacity: 1 }}
            exit={{ opacity: 0 }}
            className="h-full"
          >
            <LandingPage />
          </motion.div>
        ) : (
          <motion.div
            key="app"
            initial={{ opacity: 0, scale: 0.95 }}
            animate={{ opacity: 1, scale: 1 }}
            exit={{ opacity: 0, scale: 0.95 }}
            transition={{ duration: 0.4 }}
            className="h-full"
          >
            {isMobile ? <AppView /> : <DesktopAppView />}
          </motion.div>
        )}
      </AnimatePresence>

      {/* Active call overlay */}
      <ActiveCallOverlay />
    </div>
  )
}
