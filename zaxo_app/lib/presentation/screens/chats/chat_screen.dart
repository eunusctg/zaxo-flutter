import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:zaxo/core/constants/app_colors.dart';
import 'package:zaxo/core/constants/app_dimensions.dart';
import 'package:zaxo/core/utils/date_formatter.dart';
import 'package:zaxo/domain/entities/message.dart';
import 'package:zaxo/presentation/widgets/profile_avatar.dart';
import 'package:zaxo/presentation/widgets/typing_indicator.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key, required this.chatId});
  final String chatId;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();
  final _inputFocusNode = FocusNode();
  bool _isTyping = false;
  bool _showEmoji = false;
  bool _showAttach = false;

  // Demo messages
  late List<Message> _messages;

  @override
  void initState() {
    super.initState();
    _messages = _generateDemoMessages();
    _scrollToBottom();
  }

  List<Message> _generateDemoMessages() {
    final now = DateTime.now();
    return [
      Message(id: '1', chatId: widget.chatId, senderId: 'other', content: 'Hey! How are you? 👋', createdAt: now.subtract(const Duration(hours: 2)), status: MessageStatus.read),
      Message(id: '2', chatId: widget.chatId, senderId: 'me', content: "I'm doing great! Just finished the new design for Zaxo.", createdAt: now.subtract(const Duration(hours: 2)).add(const Duration(minutes: 5)), status: MessageStatus.read),
      Message(id: '3', chatId: widget.chatId, senderId: 'other', content: 'That sounds awesome! Can I see a preview?', createdAt: now.subtract(const Duration(hours: 2)).add(const Duration(minutes: 8)), status: MessageStatus.read),
      Message(id: '4', chatId: widget.chatId, senderId: 'me', content: 'Sure! Let me share it with you. The glassmorphism effects look really clean on the dark theme.', createdAt: now.subtract(const Duration(hours: 1)).add(const Duration(minutes: 2)), status: MessageStatus.read),
      Message(id: '5', chatId: widget.chatId, senderId: 'other', content: 'The gradient bubbles are 🔥 How did you implement the blur effect?', createdAt: now.subtract(const Duration(hours: 1)).add(const Duration(minutes: 10)), status: MessageStatus.read),
      Message(id: '6', chatId: widget.chatId, senderId: 'me', content: 'Used BackdropFilter with ImageFilter.blur in Flutter. Works great on both iOS and Android!', createdAt: now.subtract(const Duration(minutes: 30)), status: MessageStatus.delivered),
      Message(id: '7', chatId: widget.chatId, senderId: 'other', content: 'Nice! The animations are so smooth too. Love the typing indicator 💜', createdAt: now.subtract(const Duration(minutes: 5)), status: MessageStatus.read),
      Message(id: '8', chatId: widget.chatId, senderId: 'me', content: 'Thanks! flutter_animate makes it really easy to add spring animations.', createdAt: now.subtract(const Duration(minutes: 2)), status: MessageStatus.delivered),
    ];
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _sendMessage() {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _messages = [
        ..._messages,
        Message(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          chatId: widget.chatId,
          senderId: 'me',
          content: text,
          createdAt: DateTime.now(),
          status: MessageStatus.sending,
        ),
      ];
    });
    _messageController.clear();
    _scrollToBottom();

    // Simulate auto-reply
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          // Mark sent message as delivered
          _messages = _messages.map((m) {
            if (m.senderId == 'me' && m.status == MessageStatus.sending) {
              return m.copyWith(status: MessageStatus.delivered);
            }
            return m;
          }).toList();

          _isTyping = true;
        });

        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) {
            setState(() {
              _isTyping = false;
              _messages = [
                ..._messages,
                Message(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  chatId: widget.chatId,
                  senderId: 'other',
                  content: _getAutoReply(text),
                  createdAt: DateTime.now(),
                  status: MessageStatus.read,
                ),
              ];

              // Mark our messages as read
              _messages = _messages.map((m) {
                if (m.senderId == 'me' && m.status == MessageStatus.delivered) {
                  return m.copyWith(status: MessageStatus.read);
                }
                return m;
              }).toList();
            });
            _scrollToBottom();
          }
        });
      }
    });
  }

  String _getAutoReply(String message) {
    final replies = [
      "That's really cool! 😄",
      "I totally agree with you on that!",
      "Let me think about it and get back to you.",
      "Sounds like a great plan! 👍",
      "Wow, I didn't know that! Thanks for sharing.",
      "Haha, that made me laugh 😂",
      "I'm on it! Will update you soon.",
      "Perfect, let's do it! 🚀",
    ];
    return replies[DateTime.now().millisecond % replies.length];
  }

  void _showAttachmentSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppDimensions.radiusXl)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.outline,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _attachOption(Icons.photo_library, 'Photo', AppColors.primary),
                _attachOption(Icons.camera_alt, 'Camera', AppColors.secondary),
                _attachOption(Icons.insert_drive_file, 'Document', AppColors.tertiary),
                _attachOption(Icons.headset, 'Audio', Colors.orange),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _attachOption(Icons.person, 'Contact', Colors.blue),
                _attachOption(Icons.location_on, 'Location', Colors.green),
                _attachOption(Icons.barcode_reader, 'QR Code', Colors.teal),
                _attachOption(Icons.poll, 'Poll', Colors.pink),
              ],
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _attachOption(IconData icon, String label, Color color) {
    return Column(
      children: [
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    _inputFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => context.pop(),
        ),
        title: Row(
          children: [
            const ProfileAvatar(name: 'Sarah', size: AvatarSize.sm, isOnline: true, showOnlineIndicator: true),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Sarah Wilson',
                    style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600, fontFamily: 'Inter'),
                  ),
                  Text(
                    _isTyping ? 'typing...' : 'Online',
                    style: TextStyle(
                      color: _isTyping ? AppColors.secondary : AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.videocam_outlined, color: AppColors.textSecondary),
            onPressed: () => context.go('/call/video/${widget.chatId}'),
          ),
          IconButton(
            icon: Icon(Icons.call_outlined, color: AppColors.textSecondary),
            onPressed: () => context.go('/call/audio/${widget.chatId}'),
          ),
          IconButton(
            icon: Icon(Icons.more_vert, color: AppColors.textSecondary),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          // Encryption banner
          Container(
            padding: const EdgeInsets.symmetric(vertical: 6),
            color: AppColors.surfaceVariant.withValues(alpha: 0.3),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.lock_outline, size: 12, color: AppColors.textSecondary.withValues(alpha: 0.6)),
                const SizedBox(width: 6),
                Text(
                  'Messages are end-to-end encrypted',
                  style: TextStyle(
                    color: AppColors.textSecondary.withValues(alpha: 0.6),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),

          // Messages
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: _messages.length + (_isTyping ? 1 : 0),
              itemBuilder: (context, index) {
                if (_isTyping && index == _messages.length) {
                  return Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceVariant,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const TypingIndicator(visible: true, dotSize: 6),
                    ),
                  );
                }

                final message = _messages[index];
                final isMine = message.senderId == 'me';
                final showTail = index == _messages.length - 1 ||
                    _messages[index + 1].senderId != message.senderId;

                return _buildMessageBubble(message, isMine, showTail);
              },
            ),
          ),

          // Input bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.surface,
              border: Border(
                top: BorderSide(color: AppColors.outline.withValues(alpha: 0.2), width: 0.5),
              ),
            ),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  // Attach
                  IconButton(
                    icon: Icon(Icons.attach_file, color: AppColors.textSecondary),
                    onPressed: _showAttachmentSheet,
                  ),

                  // Text input
                  Expanded(
                    child: Container(
                      constraints: const BoxConstraints(maxHeight: 120),
                      child: TextField(
                        controller: _messageController,
                        focusNode: _inputFocusNode,
                        style: const TextStyle(color: Colors.white, fontSize: 15),
                        maxLines: null,
                        textInputAction: TextInputAction.newline,
                        decoration: InputDecoration(
                          hintText: 'Message',
                          hintStyle: TextStyle(color: AppColors.textSecondary.withValues(alpha: 0.5)),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(24),
                            borderSide: BorderSide.none,
                          ),
                          filled: true,
                          fillColor: AppColors.surfaceVariant,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          isDense: true,
                        ),
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                  ),

                  // Emoji or Mic/Send
                  if (_messageController.text.isEmpty)
                    IconButton(
                      icon: Icon(Icons.mic, color: AppColors.textSecondary),
                      onPressed: () {},
                    )
                  else
                    Container(
                      margin: const EdgeInsets.only(left: 4),
                      child: IconButton(
                        icon: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            gradient: AppColors.primaryGradient,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.send, color: Colors.white, size: 18),
                        ),
                        onPressed: _sendMessage,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(Message message, bool isMine, bool showTail) {
    return Align(
      alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.78,
        ),
        margin: EdgeInsets.only(
          left: isMine ? 48.0 : 12.0,
          right: isMine ? 12.0 : 48.0,
          top: 2.0,
          bottom: 2.0,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          gradient: isMine ? AppColors.chatBubbleSent : null,
          color: isMine ? null : AppColors.surfaceVariant,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(isMine ? 16 : (showTail ? 4 : 16)),
            bottomRight: Radius.circular(isMine ? (showTail ? 4 : 16) : 16),
          ),
        ),
        child: Column(
          crossAxisAlignment: isMine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Text(
              message.content,
              style: TextStyle(
                color: isMine ? Colors.white : AppColors.textPrimary,
                fontSize: 15,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  DateFormatter.formatMessageTime(message.createdAt),
                  style: TextStyle(
                    color: isMine ? Colors.white60 : AppColors.textSecondary,
                    fontSize: 11,
                  ),
                ),
                if (isMine) ...[
                  const SizedBox(width: 4),
                  _buildStatusIcon(message.status),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusIcon(MessageStatus status) {
    switch (status) {
      case MessageStatus.sending:
        return Icon(Icons.access_time, size: 14, color: Colors.white38);
      case MessageStatus.sent:
        return Icon(Icons.check, size: 14, color: Colors.white60);
      case MessageStatus.delivered:
        return Icon(Icons.done_all, size: 14, color: Colors.white70);
      case MessageStatus.read:
        return const Icon(Icons.done_all, size: 14, color: AppColors.secondary);
      case MessageStatus.failed:
        return const Icon(Icons.error_outline, size: 14, color: AppColors.error);
    }
  }
}
