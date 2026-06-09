import { create } from 'zustand'

export type ViewMode = 'landing' | 'app'
export type AppTab = 'chats' | 'status' | 'calls' | 'settings'
export type ChatViewMode = 'list' | 'conversation' | 'profile'

export interface ZaxoUser {
  id: string
  name: string
  avatar: string
  about: string
  isOnline: boolean
  lastSeen: string
  phone?: string
}

export interface ZaxoMessage {
  id: string
  chatId: string
  senderId: string
  type: 'text' | 'image' | 'voice' | 'video' | 'document' | 'location' | 'contact'
  content: string
  mediaUrl?: string
  replyTo?: string
  isStarred: boolean
  status: 'sent' | 'delivered' | 'read'
  timestamp: string
}

export interface ZaxoChat {
  id: string
  isGroup: boolean
  groupName?: string
  groupAvatar?: string
  participants: ZaxoUser[]
  lastMessage?: ZaxoMessage
  unreadCount: number
  isPinned: boolean
  isMuted: boolean
  isArchived: boolean
  updatedAt: string
}

export interface ZaxoCall {
  id: string
  caller: ZaxoUser
  receiver: ZaxoUser
  type: 'audio' | 'video'
  status: 'missed' | 'outgoing' | 'incoming' | 'ongoing'
  duration?: number
  timestamp: string
}

export interface ZaxoStatus {
  id: string
  user: ZaxoUser
  type: 'text' | 'image' | 'video'
  content: string
  mediaUrl?: string
  bgColor?: string
  timestamp: string
  expiresAt: string
  viewedBy: string[]
}

interface ZaxoState {
  viewMode: ViewMode
  setViewMode: (mode: ViewMode) => void
  
  appTab: AppTab
  setAppTab: (tab: AppTab) => void
  
  chatViewMode: ChatViewMode
  setChatViewMode: (mode: ChatViewMode) => void
  
  currentChatId: string | null
  setCurrentChatId: (id: string | null) => void
  
  currentUser: ZaxoUser
  setCurrentUser: (user: ZaxoUser) => void
  
  chats: ZaxoChat[]
  setChats: (chats: ZaxoChat[]) => void
  
  messages: Record<string, ZaxoMessage[]>
  addMessage: (chatId: string, message: ZaxoMessage) => void
  setMessages: (chatId: string, messages: ZaxoMessage[]) => void
  
  calls: ZaxoCall[]
  setCalls: (calls: ZaxoCall[]) => void
  
  statuses: ZaxoStatus[]
  setStatuses: (statuses: ZaxoStatus[]) => void
  
  searchQuery: string
  setSearchQuery: (query: string) => void
  
  isSearchOpen: boolean
  setIsSearchOpen: (open: boolean) => void
  
  selectedChatIds: string[]
  toggleChatSelection: (id: string) => void
  clearSelection: () => void
  
  isRecording: boolean
  setIsRecording: (recording: boolean) => void
  
  replyToMessage: ZaxoMessage | null
  setReplyToMessage: (message: ZaxoMessage | null) => void
  
  showEmojiPicker: boolean
  setShowEmojiPicker: (show: boolean) => void
  
  isCallActive: boolean
  setIsCallActive: (active: boolean) => void
  
  activeCallType: 'audio' | 'video' | null
  setActiveCallType: (type: 'audio' | 'video' | null) => void
  
  activeCallUser: ZaxoUser | null
  setActiveCallUser: (user: ZaxoUser | null) => void
  
  showAttachMenu: boolean
  setShowAttachMenu: (show: boolean) => void
  
  isTyping: Record<string, boolean>
  setTyping: (chatId: string, typing: boolean) => void
}

export const useZaxoStore = create<ZaxoState>((set) => ({
  viewMode: 'landing',
  setViewMode: (mode) => set({ viewMode: mode }),
  
  appTab: 'chats',
  setAppTab: (tab) => set({ appTab: tab }),
  
  chatViewMode: 'list',
  setChatViewMode: (mode) => set({ chatViewMode: mode }),
  
  currentChatId: null,
  setCurrentChatId: (id) => set({ currentChatId: id, chatViewMode: id ? 'conversation' : 'list' }),
  
  currentUser: {
    id: 'me',
    name: 'You',
    avatar: '',
    about: 'Hey there! I am using Zaxo',
    isOnline: true,
    lastSeen: 'Online',
    phone: '+1 234 567 8900',
  },
  setCurrentUser: (user) => set({ currentUser: user }),
  
  chats: [],
  setChats: (chats) => set({ chats }),
  
  messages: {},
  addMessage: (chatId, message) => 
    set((state) => ({
      messages: {
        ...state.messages,
        [chatId]: [...(state.messages[chatId] || []), message],
      },
    })),
  setMessages: (chatId, messages) =>
    set((state) => ({
      messages: { ...state.messages, [chatId]: messages },
    })),
  
  calls: [],
  setCalls: (calls) => set({ calls }),
  
  statuses: [],
  setStatuses: (statuses) => set({ statuses }),
  
  searchQuery: '',
  setSearchQuery: (query) => set({ searchQuery: query }),
  
  isSearchOpen: false,
  setIsSearchOpen: (open) => set({ isSearchOpen: open }),
  
  selectedChatIds: [],
  toggleChatSelection: (id) =>
    set((state) => ({
      selectedChatIds: state.selectedChatIds.includes(id)
        ? state.selectedChatIds.filter((i) => i !== id)
        : [...state.selectedChatIds, id],
    })),
  clearSelection: () => set({ selectedChatIds: [] }),
  
  isRecording: false,
  setIsRecording: (recording) => set({ isRecording: recording }),
  
  replyToMessage: null,
  setReplyToMessage: (message) => set({ replyToMessage: message }),
  
  showEmojiPicker: false,
  setShowEmojiPicker: (show) => set({ showEmojiPicker: show }),
  
  isCallActive: false,
  setIsCallActive: (active) => set({ isCallActive: active }),
  
  activeCallType: null,
  setActiveCallType: (type) => set({ activeCallType: type }),
  
  activeCallUser: null,
  setActiveCallUser: (user) => set({ activeCallUser: user }),
  
  showAttachMenu: false,
  setShowAttachMenu: (show) => set({ showAttachMenu: show }),
  
  isTyping: {},
  setTyping: (chatId, typing) =>
    set((state) => ({
      isTyping: { ...state.isTyping, [chatId]: typing },
    })),
}))
