import { db } from '@/lib/db'
import { NextRequest, NextResponse } from 'next/server'
import { Prisma } from '@prisma/client'

export async function POST(request: NextRequest) {
  try {
    const body = await request.json()
    const { email } = body

    if (!email || typeof email !== 'string' || email.trim().length === 0) {
      return NextResponse.json(
        { success: false, error: 'Email is required' },
        { status: 400 }
      )
    }

    // Basic email validation
    const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/
    if (!emailRegex.test(email)) {
      return NextResponse.json(
        { success: false, error: 'Please provide a valid email address' },
        { status: 400 }
      )
    }

    const trimmedEmail = email.trim().toLowerCase()

    const newsletter = await db.newsletter.create({
      data: {
        email: trimmedEmail,
      },
    })

    return NextResponse.json(
      {
        success: true,
        message: 'Successfully subscribed to the newsletter!',
        data: {
          id: newsletter.id,
          email: newsletter.email,
          createdAt: newsletter.createdAt,
        },
      },
      { status: 201 }
    )
  } catch (error) {
    console.error('Newsletter subscription error:', error)

    // Handle unique constraint violation (email already subscribed)
    if (
      error instanceof Prisma.PrismaClientKnownRequestError &&
      error.code === 'P2002'
    ) {
      return NextResponse.json(
        {
          success: false,
          error: 'This email is already subscribed to the newsletter',
        },
        { status: 409 }
      )
    }

    return NextResponse.json(
      { success: false, error: 'Failed to subscribe to newsletter' },
      { status: 500 }
    )
  }
}
