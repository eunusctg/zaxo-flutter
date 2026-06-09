import { NextRequest, NextResponse } from 'next/server'

const conversationHistories = new Map<string, Array<{ role: string; content: string }>>()

export async function POST(request: NextRequest) {
  try {
    const { message, chatId } = await request.json()

    if (!message || !chatId) {
      return NextResponse.json(
        { success: false, error: 'Message and chatId are required' },
        { status: 400 }
      )
    }

    // Dynamic import of z-ai-web-dev-sdk (server-side only)
    const ZAI = (await import('z-ai-web-dev-sdk')).default
    const zai = await ZAI.create()

    // Build conversation context
    let conversationHistory = conversationHistories.get(chatId) || [
      {
        role: 'assistant',
        content: `You are Zaxo AI, a friendly and helpful AI assistant integrated into the Zaxo messaging app. You are witty, knowledgeable, and conversational. Keep your responses concise and engaging - like chatting with a smart friend. Use emojis occasionally. You are part of Zaxo, a free messaging and calling app with end-to-end encryption. Be helpful, creative, and fun.`
      }
    ]

    // Add user message
    conversationHistory.push({
      role: 'user',
      content: message
    })

    // Keep conversation history manageable (last 20 messages + system prompt)
    if (conversationHistory.length > 21) {
      conversationHistory = [
        conversationHistory[0],
        ...conversationHistory.slice(-20)
      ]
    }

    const completion = await zai.chat.completions.create({
      messages: conversationHistory as Array<{ role: 'assistant' | 'user'; content: string }>,
      thinking: { type: 'disabled' }
    })

    const aiResponse = completion.choices?.[0]?.message?.content || 'Sorry, I couldn\'t generate a response. Please try again! 🤔'

    // Add AI response to history
    conversationHistory.push({
      role: 'assistant',
      content: aiResponse
    })

    // Save updated history
    conversationHistories.set(chatId, conversationHistory)

    return NextResponse.json({
      success: true,
      response: aiResponse,
    })
  } catch (error) {
    console.error('AI Chat error:', error)
    return NextResponse.json(
      {
        success: false,
        error: error instanceof Error ? error.message : 'Failed to generate AI response',
        response: "I'm having trouble thinking right now. Try again in a moment! 🔄"
      },
      { status: 500 }
    )
  }
}
