import { db } from '@/lib/db'
import { NextResponse } from 'next/server'

const DEMO_USERS = [
  {
    email: 'alex@zaxo.app',
    name: 'Alex Johnson',
    phone: '+1234567890',
    about: 'Living life to the fullest! 🚀',
    isOnline: true,
    avatar: 'https://api.dicebear.com/7.x/avataaars/svg?seed=Alex',
  },
  {
    email: 'sarah@zaxo.app',
    name: 'Sarah Williams',
    phone: '+1234567891',
    about: 'Coffee lover ☕ | Designer 🎨',
    isOnline: true,
    avatar: 'https://api.dicebear.com/7.x/avataaars/svg?seed=Sarah',
  },
  {
    email: 'mike@zaxo.app',
    name: 'Mike Chen',
    phone: '+1234567892',
    about: 'Coding my way through life 💻',
    isOnline: false,
    avatar: 'https://api.dicebear.com/7.x/avataaars/svg?seed=Mike',
  },
  {
    email: 'emma@zaxo.app',
    name: 'Emma Davis',
    phone: '+1234567893',
    about: 'Travel enthusiast ✈️',
    isOnline: true,
    avatar: 'https://api.dicebear.com/7.x/avataaars/svg?seed=Emma',
  },
  {
    email: 'david@zaxo.app',
    name: 'David Park',
    phone: '+1234567894',
    about: 'Music is my therapy 🎵',
    isOnline: false,
    avatar: 'https://api.dicebear.com/7.x/avataaars/svg?seed=David',
  },
  {
    email: 'lisa@zaxo.app',
    name: 'Lisa Anderson',
    phone: '+1234567895',
    about: 'Book worm 📚 | Cat lover 🐱',
    isOnline: true,
    avatar: 'https://api.dicebear.com/7.x/avataaars/svg?seed=Lisa',
  },
]

const DEMO_CHAT_MESSAGES: Record<string, Array<{ senderIndex: number; content: string }>> = {
  sarah: [
    { senderIndex: 0, content: 'Hey Sarah! How are you doing?' },
    { senderIndex: 1, content: "I'm great! Just finished a new design project 🎨" },
    { senderIndex: 0, content: "That's awesome! Can you share it?" },
    { senderIndex: 1, content: "Sure! I'll send you the link later today" },
    { senderIndex: 0, content: 'Looking forward to it! 😊' },
  ],
  mike: [
    { senderIndex: 0, content: 'Mike, did you push the latest changes?' },
    { senderIndex: 2, content: 'Yes! Just merged the PR 🎉' },
    { senderIndex: 0, content: 'Perfect, I will review it now' },
    { senderIndex: 2, content: 'Let me know if you find any issues' },
  ],
  emma: [
    { senderIndex: 3, content: 'Are you coming to the trip next weekend?' },
    { senderIndex: 0, content: 'Absolutely! Where are we going?' },
    { senderIndex: 3, content: 'Thinking about the mountains 🏔️' },
    { senderIndex: 0, content: "Sounds amazing! I'll pack my gear" },
    { senderIndex: 3, content: "Don't forget to bring warm clothes!" },
  ],
  david: [
    { senderIndex: 4, content: 'Have you listened to the new album?' },
    { senderIndex: 0, content: 'Not yet! Which one?' },
    { senderIndex: 4, content: 'The new indie rock album, it is incredible 🎸' },
    { senderIndex: 0, content: "I'll check it out tonight!" },
  ],
  lisa: [
    { senderIndex: 5, content: 'Just finished reading that book you recommended!' },
    { senderIndex: 0, content: 'What did you think?' },
    { senderIndex: 5, content: "It was absolutely amazing! I couldn't put it down 📖" },
    { senderIndex: 0, content: "Right?! The ending was mind-blowing" },
    { senderIndex: 5, content: 'I already ordered the sequel 😄' },
  ],
}

const GROUP_MESSAGES = [
  { senderIndex: 1, content: 'Hey everyone! Meeting at 3 PM today' },
  { senderIndex: 2, content: 'Got it! I will be there' },
  { senderIndex: 3, content: 'Same here 👍' },
  { senderIndex: 0, content: "I'll prepare the presentation" },
  { senderIndex: 4, content: 'Can we also discuss the roadmap?' },
  { senderIndex: 5, content: 'Yes, that would be great!' },
  { senderIndex: 0, content: "I'll add it to the agenda" },
]

export async function POST() {
  try {
    // Clear existing data in reverse dependency order
    await db.statusView.deleteMany()
    await db.status.deleteMany()
    await db.message.deleteMany()
    await db.chatMember.deleteMany()
    await db.chat.deleteMany()
    await db.call.deleteMany()
    await db.newsletter.deleteMany()
    await db.contact.deleteMany()
    await db.user.deleteMany()

    // Create demo users
    const users = []
    for (const userData of DEMO_USERS) {
      const user = await db.user.create({
        data: userData,
      })
      users.push(user)
    }

    // Create 1-on-1 chats
    const chats = []
    const chatEntries = Object.entries(DEMO_CHAT_MESSAGES)

    for (const [chatKey, messages] of chatEntries) {
      const partnerIndex = DEMO_USERS.findIndex(
        (u) => u.name.toLowerCase().startsWith(chatKey)
      )
      if (partnerIndex === -1) continue

      const lastMsg = messages[messages.length - 1]
      const chat = await db.chat.create({
        data: {
          isGroup: false,
          lastMessagePreview: lastMsg.content,
          lastMessageSender: users[lastMsg.senderIndex].name,
          lastMessageAt: new Date(Date.now() - Math.floor(Math.random() * 3600000)),
          members: {
            create: [
              { userId: users[0].id, role: 'member' },
              { userId: users[partnerIndex].id, role: 'member' },
            ],
          },
        },
        include: { members: true },
      })
      chats.push(chat)

      // Create messages for this chat
      for (let i = 0; i < messages.length; i++) {
        const msg = messages[i]
        await db.message.create({
          data: {
            chatId: chat.id,
            senderId: users[msg.senderIndex].id,
            receiverId:
              msg.senderIndex === 0 ? users[partnerIndex].id : users[0].id,
            content: msg.content,
            type: 'text',
            status: 'delivered',
            createdAt: new Date(
              Date.now() - (messages.length - i) * 60000 - Math.floor(Math.random() * 30000)
            ),
          },
        })
      }
    }

    // Create a group chat
    const groupChat = await db.chat.create({
      data: {
        isGroup: true,
        groupName: 'Project Alpha Team 🚀',
        groupDescription: 'A team working on Project Alpha',
        groupAvatar: 'https://api.dicebear.com/7.x/shapes/svg?seed=ProjectAlpha',
        lastMessagePreview: GROUP_MESSAGES[GROUP_MESSAGES.length - 1].content,
        lastMessageSender: users[GROUP_MESSAGES[GROUP_MESSAGES.length - 1].senderIndex].name,
        lastMessageAt: new Date(Date.now() - Math.floor(Math.random() * 1800000)),
        members: {
          create: users.map((user, index) => ({
            userId: user.id,
            role: index === 0 ? 'admin' : 'member',
          })),
        },
      },
      include: { members: true },
    })
    chats.push(groupChat)

    // Create group messages
    for (let i = 0; i < GROUP_MESSAGES.length; i++) {
      const msg = GROUP_MESSAGES[i]
      await db.message.create({
        data: {
          chatId: groupChat.id,
          senderId: users[msg.senderIndex].id,
          content: msg.content,
          type: 'text',
          status: 'delivered',
          createdAt: new Date(
            Date.now() - (GROUP_MESSAGES.length - i) * 60000 - Math.floor(Math.random() * 30000)
          ),
        },
      })
    }

    // Create some demo statuses
    await db.status.createMany({
      data: [
        {
          userId: users[1].id,
          type: 'text',
          text: 'Working on something exciting! 🎨',
          bgColor: '#25D366',
          expiresAt: new Date(Date.now() + 24 * 60 * 60 * 1000),
        },
        {
          userId: users[3].id,
          type: 'text',
          text: 'Beautiful sunset today 🌅',
          bgColor: '#E67E22',
          expiresAt: new Date(Date.now() + 24 * 60 * 60 * 1000),
        },
        {
          userId: users[5].id,
          type: 'text',
          text: 'Just finished an amazing book! 📚',
          bgColor: '#8E44AD',
          expiresAt: new Date(Date.now() + 24 * 60 * 60 * 1000),
        },
      ],
    })

    // Create a demo call
    await db.call.create({
      data: {
        callerId: users[0].id,
        receiverId: users[1].id,
        type: 'video',
        status: 'completed',
        startTime: new Date(Date.now() - 2 * 60 * 60 * 1000),
        endTime: new Date(Date.now() - 2 * 60 * 60 * 1000 + 15 * 60 * 1000),
        duration: 900,
      },
    })

    return NextResponse.json(
      {
        success: true,
        message: 'Database seeded successfully',
        data: {
          users: users.length,
          chats: chats.length,
          messages: Object.values(DEMO_CHAT_MESSAGES).reduce((sum, m) => sum + m.length, 0) + GROUP_MESSAGES.length,
        },
      },
      { status: 201 }
    )
  } catch (error) {
    console.error('Seed error:', error)
    return NextResponse.json(
      { success: false, error: 'Failed to seed database' },
      { status: 500 }
    )
  }
}
