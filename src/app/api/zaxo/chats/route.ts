import { db } from '@/lib/db'
import { NextRequest, NextResponse } from 'next/server'

export async function GET(request: NextRequest) {
  try {
    const { searchParams } = new URL(request.url)
    const userId = searchParams.get('userId')

    const whereClause = userId
      ? { members: { some: { userId } } }
      : {}

    const chats = await db.chat.findMany({
      where: whereClause,
      include: {
        members: {
          include: {
            user: {
              select: {
                id: true,
                name: true,
                avatar: true,
                isOnline: true,
                about: true,
              },
            },
          },
        },
        messages: {
          take: 1,
          orderBy: { createdAt: 'desc' },
          include: {
            sender: {
              select: {
                id: true,
                name: true,
                avatar: true,
              },
            },
          },
        },
      },
      orderBy: { lastMessageAt: 'desc' },
    })

    // Format the response to include the "other user" for 1-on-1 chats
    const formattedChats = chats.map((chat) => {
      const otherMembers = chat.members.filter(
        (m) => !userId || m.userId !== userId
      )
      return {
        id: chat.id,
        isGroup: chat.isGroup,
        groupName: chat.groupName,
        groupAvatar: chat.groupAvatar,
        groupDescription: chat.groupDescription,
        lastMessageAt: chat.lastMessageAt,
        lastMessagePreview: chat.lastMessagePreview,
        lastMessageSender: chat.lastMessageSender,
        createdAt: chat.createdAt,
        updatedAt: chat.updatedAt,
        otherUser: chat.isGroup
          ? null
          : otherMembers[0]?.user ?? null,
        members: chat.members.map((m) => ({
          id: m.id,
          role: m.role,
          isPinned: m.isPinned,
          isMuted: m.isMuted,
          isArchived: m.isArchived,
          unreadCount: m.unreadCount,
          user: m.user,
        })),
        lastMessage: chat.messages[0] ?? null,
      }
    })

    return NextResponse.json({ success: true, data: formattedChats })
  } catch (error) {
    console.error('Get chats error:', error)
    return NextResponse.json(
      { success: false, error: 'Failed to fetch chats' },
      { status: 500 }
    )
  }
}

export async function POST(request: NextRequest) {
  try {
    const body = await request.json()
    const { isGroup, groupName, groupDescription, memberIds } = body

    if (!memberIds || !Array.isArray(memberIds) || memberIds.length === 0) {
      return NextResponse.json(
        { success: false, error: 'At least one member ID is required' },
        { status: 400 }
      )
    }

    if (isGroup && !groupName) {
      return NextResponse.json(
        { success: false, error: 'Group name is required for group chats' },
        { status: 400 }
      )
    }

    // For 1-on-1 chats, check if a chat already exists between the two users
    if (!isGroup && memberIds.length === 2) {
      const existingChat = await db.chat.findFirst({
        where: {
          isGroup: false,
          members: {
            every: {
              userId: { in: memberIds },
            },
          },
        },
        include: {
          members: {
            include: {
              user: {
                select: {
                  id: true,
                  name: true,
                  avatar: true,
                  isOnline: true,
                },
              },
            },
          },
        },
      })

      if (existingChat) {
        return NextResponse.json({ success: true, data: existingChat })
      }
    }

    const chat = await db.chat.create({
      data: {
        isGroup: isGroup ?? false,
        groupName: isGroup ? groupName : null,
        groupDescription: isGroup ? groupDescription : null,
        members: {
          create: memberIds.map((userId: string, index: number) => ({
            userId,
            role: isGroup && index === 0 ? 'admin' : 'member',
          })),
        },
      },
      include: {
        members: {
          include: {
            user: {
              select: {
                id: true,
                name: true,
                avatar: true,
                isOnline: true,
              },
            },
          },
        },
      },
    })

    return NextResponse.json({ success: true, data: chat }, { status: 201 })
  } catch (error) {
    console.error('Create chat error:', error)
    return NextResponse.json(
      { success: false, error: 'Failed to create chat' },
      { status: 500 }
    )
  }
}
