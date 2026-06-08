import { db } from '@/lib/db'
import { NextRequest, NextResponse } from 'next/server'

export async function GET(request: NextRequest) {
  try {
    const { searchParams } = new URL(request.url)
    const chatId = searchParams.get('chatId')

    if (!chatId) {
      return NextResponse.json(
        { success: false, error: 'chatId query parameter is required' },
        { status: 400 }
      )
    }

    const limit = parseInt(searchParams.get('limit') || '50', 10)
    const before = searchParams.get('before') // message ID for cursor-based pagination

    const whereClause: Record<string, unknown> = {
      chatId,
      isDeleted: false,
    }

    if (before) {
      const beforeMessage = await db.message.findUnique({
        where: { id: before },
        select: { createdAt: true },
      })
      if (beforeMessage) {
        whereClause.createdAt = { lt: beforeMessage.createdAt }
      }
    }

    const messages = await db.message.findMany({
      where: whereClause,
      include: {
        sender: {
          select: {
            id: true,
            name: true,
            avatar: true,
          },
        },
        replyTo: {
          include: {
            sender: {
              select: {
                id: true,
                name: true,
              },
            },
          },
        },
      },
      orderBy: { createdAt: 'desc' },
      take: limit,
    })

    // Return in chronological order (oldest first)
    const sortedMessages = messages.reverse()

    return NextResponse.json({
      success: true,
      data: sortedMessages,
      hasMore: messages.length === limit,
    })
  } catch (error) {
    console.error('Get messages error:', error)
    return NextResponse.json(
      { success: false, error: 'Failed to fetch messages' },
      { status: 500 }
    )
  }
}

export async function POST(request: NextRequest) {
  try {
    const body = await request.json()
    const { chatId, senderId, content, type, mediaUrl, mediaType, replyToId, receiverId } = body

    if (!chatId || !senderId) {
      return NextResponse.json(
        { success: false, error: 'chatId and senderId are required' },
        { status: 400 }
      )
    }

    if (!content && !mediaUrl) {
      return NextResponse.json(
        { success: false, error: 'Message must have content or media' },
        { status: 400 }
      )
    }

    // Verify the chat exists
    const chat = await db.chat.findUnique({
      where: { id: chatId },
    })

    if (!chat) {
      return NextResponse.json(
        { success: false, error: 'Chat not found' },
        { status: 404 }
      )
    }

    // Verify the sender is a member of the chat
    const membership = await db.chatMember.findUnique({
      where: {
        chatId_userId: { chatId, userId: senderId },
      },
    })

    if (!membership) {
      return NextResponse.json(
        { success: false, error: 'Sender is not a member of this chat' },
        { status: 403 }
      )
    }

    const message = await db.message.create({
      data: {
        chatId,
        senderId,
        content: content || null,
        type: type || 'text',
        mediaUrl: mediaUrl || null,
        mediaType: mediaType || null,
        replyToId: replyToId || null,
        receiverId: receiverId || null,
        status: 'sent',
      },
      include: {
        sender: {
          select: {
            id: true,
            name: true,
            avatar: true,
          },
        },
        replyTo: {
          include: {
            sender: {
              select: {
                id: true,
                name: true,
              },
            },
          },
        },
      },
    })

    // Update the chat's last message info
    await db.chat.update({
      where: { id: chatId },
      data: {
        lastMessagePreview: content || `[${type || 'media'}]`,
        lastMessageSender: (await db.user.findUnique({ where: { id: senderId } }))?.name || 'Unknown',
        lastMessageAt: new Date(),
      },
    })

    // Increment unread count for other members
    await db.chatMember.updateMany({
      where: {
        chatId,
        userId: { not: senderId },
      },
      data: {
        unreadCount: { increment: 1 },
      },
    })

    return NextResponse.json({ success: true, data: message }, { status: 201 })
  } catch (error) {
    console.error('Send message error:', error)
    return NextResponse.json(
      { success: false, error: 'Failed to send message' },
      { status: 500 }
    )
  }
}
