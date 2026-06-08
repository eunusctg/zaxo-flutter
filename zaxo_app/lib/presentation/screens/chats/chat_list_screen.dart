import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:zaxo/core/constants/app_colors.dart';
import 'package:zaxo/core/constants/app_dimensions.dart';
import 'package:zaxo/presentation/widgets/profile_avatar.dart';
import 'package:zaxo/domain/entities/message.dart';

class ChatListScreen extends StatefulWidget {
  const ChatListScreen({super.key});

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  bool _isSearching = false;
  final _searchController = TextEditingController();

  // Demo chat data
  final List<_DemoChat> _chats = const [
    _DemoChat(
      name: 'Sarah Wilson',
      lastMessage: 'Hey! How are you doing?',
      time: '2m ago',
      unreadCount: 3,
      isOnline: true,
      messageStatus: MessageStatus.read,
      avatarLetter: 'S',
    ),
    _DemoChat(
      name: 'Alex Chen',
      lastMessage: 'The project looks amazing! 🚀',
      time: '15m ago',
      unreadCount: 1,
      isOnline: true,
      messageStatus: MessageStatus.delivered,
      avatarLetter: 'A',
    ),
    _DemoChat(
      name: 'Zaxo AI',
      lastMessage: 'I can help you with anything! Just ask.',
      time: '1h ago',
      unreadCount: 0,
      isOnline: true,
      messageStatus: MessageStatus.read,
      avatarLetter: 'Z',
      isAI: true,
    ),
    _DemoChat(
      name: 'Design Team',
      lastMessage: 'Mike: New mockups are ready',
      time: '2h ago',
      unreadCount: 5,
      isOnline: false,
      isGroup: true,
      avatarLetter: 'D',
    ),
    _DemoChat(
      name: 'Emma Davis',
      lastMessage: 'See you tomorrow!',
      time: 'Yesterday',
      unreadCount: 0,
      isOnline: false,
      messageStatus: MessageStatus.read,
      avatarLetter: 'E',
    ),
    _DemoChat(
      name: 'James Park',
      lastMessage: 'Thanks for the help 👍',
      time: 'Yesterday',
      unreadCount: 0,
      isOnline: false,
      messageStatus: MessageStatus.read,
      avatarLetter: 'J',
    ),
    _DemoChat(
      name: 'Lisa Wang',
      lastMessage: 'The meeting is at 3 PM',
      time: 'Mon',
      unreadCount: 0,
      isOnline: true,
      messageStatus: MessageStatus.read,
      avatarLetter: 'L',
    ),
    _DemoChat(
      name: 'Dev Community',
      lastMessage: 'Tom: Flutter 4.0 is incredible',
      time: 'Sun',
      unreadCount: 12,
      isOnline: false,
      isGroup: true,
      avatarLetter: 'D',
    ),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: _isSearching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                style: const TextStyle(color: Colors.white, fontSize: 16),
                decoration: InputDecoration(
                  hintText: 'Search chats...',
                  hintStyle: TextStyle(color: AppColors.textSecondary),
                  border: InputBorder.none,
                ),
                onChanged: (_) => setState(() {}),
              )
            : const Text(
                'Zaxo',
                style: TextStyle(
                  fontFamily: 'Outfit',
                  fontWeight: FontWeight.w700,
                  fontSize: 24,
                  color: Colors.white,
                ),
              ),
        actions: [
          IconButton(
            icon: Icon(_isSearching ? Icons.close : Icons.search, color: AppColors.textSecondary),
            onPressed: () {
              setState(() {
                _isSearching = !_isSearching;
                if (!_isSearching) _searchController.clear();
              });
            },
          ),
          IconButton(
            icon: Icon(Icons.camera_alt_outlined, color: AppColors.textSecondary),
            onPressed: () {},
          ),
        ],
      ),
      body: _chats.isEmpty
          ? _buildEmptyState()
          : ListView.separated(
              padding: const EdgeInsets.only(top: 8, bottom: 80),
              itemCount: _chats.length,
              separatorBuilder: (_, __) => Divider(
                color: AppColors.outline.withValues(alpha: 0.2),
                indent: 76,
                endIndent: 16,
                height: 1,
              ),
              itemBuilder: (context, index) {
                final chat = _chats[index];
                return _ChatListItem(chat: chat, onTap: () => context.go('/chat/${index}'));
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.chat, color: Colors.white),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.chat_bubble_outline, size: 64, color: AppColors.outline),
          const SizedBox(height: 16),
          Text(
            'No chats yet',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 16),
          ),
          const SizedBox(height: 8),
          Text(
            'Start a conversation by tapping the chat button',
            style: TextStyle(color: AppColors.textSecondary.withValues(alpha: 0.6), fontSize: 13),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _ChatListItem extends StatelessWidget {
  const _ChatListItem({required this.chat, required this.onTap});
  final _DemoChat chat;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            // Avatar
            ProfileAvatar(
              name: chat.name,
              size: AvatarSize.md,
              isOnline: chat.isOnline,
              showOnlineIndicator: chat.isOnline,
              backgroundColor: chat.isAI ? AppColors.tertiary : null,
            ),

            const SizedBox(width: 12),

            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Name
                      Expanded(
                        child: Row(
                          children: [
                            Flexible(
                              child: Text(
                                chat.name,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: chat.unreadCount > 0 ? FontWeight.w600 : FontWeight.w500,
                                  fontFamily: 'Inter',
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (chat.isAI) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                                decoration: BoxDecoration(
                                  gradient: AppColors.primaryGradient,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: const Text(
                                  'AI',
                                  style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w700),
                                ),
                              ),
                            ],
                            if (chat.isGroup) ...[
                              const SizedBox(width: 4),
                              Icon(Icons.group, size: 14, color: AppColors.textSecondary),
                            ],
                          ],
                        ),
                      ),
                      // Time
                      Text(
                        chat.time,
                        style: TextStyle(
                          color: chat.unreadCount > 0 ? AppColors.secondary : AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 3),

                  Row(
                    children: [
                      // Message status
                      if (chat.messageStatus != null && !chat.isGroup)
                        Padding(
                          padding: const EdgeInsets.only(right: 4),
                          child: _StatusIcon(status: chat.messageStatus!),
                        ),

                      // Last message
                      Expanded(
                        child: Text(
                          chat.lastMessage,
                          style: TextStyle(
                            color: chat.unreadCount > 0 ? AppColors.textPrimary : AppColors.textSecondary,
                            fontSize: 13,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),

                      // Unread badge
                      if (chat.unreadCount > 0) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.unreadBadge,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          constraints: const BoxConstraints(minWidth: 20),
                          child: Text(
                            '${chat.unreadCount}',
                            style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],

                      // Mute indicator
                      if (chat.isMuted) ...[
                        const SizedBox(width: 6),
                        Icon(Icons.notifications_off, size: 14, color: AppColors.textSecondary),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusIcon extends StatelessWidget {
  const _StatusIcon({required this.status});
  final MessageStatus status;

  @override
  Widget build(BuildContext context) {
    switch (status) {
      case MessageStatus.sending:
        return Icon(Icons.access_time, size: 14, color: AppColors.textSecondary);
      case MessageStatus.sent:
        return Icon(Icons.check, size: 14, color: AppColors.textSecondary);
      case MessageStatus.delivered:
        return Icon(Icons.done_all, size: 14, color: AppColors.textSecondary);
      case MessageStatus.read:
        return const Icon(Icons.done_all, size: 14, color: AppColors.secondary);
      case MessageStatus.failed:
        return const Icon(Icons.error_outline, size: 14, color: AppColors.error);
    }
  }
}

class _DemoChat {
  final String name;
  final String lastMessage;
  final String time;
  final int unreadCount;
  final bool isOnline;
  final MessageStatus? messageStatus;
  final String avatarLetter;
  final bool isGroup;
  final bool isAI;
  final bool isMuted;

  const _DemoChat({
    required this.name,
    required this.lastMessage,
    required this.time,
    this.unreadCount = 0,
    this.isOnline = false,
    this.messageStatus,
    required this.avatarLetter,
    this.isGroup = false,
    this.isAI = false,
    this.isMuted = false,
  });
}
