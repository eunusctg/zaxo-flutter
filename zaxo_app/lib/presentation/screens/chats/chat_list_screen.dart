import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:go_router/go_router.dart';
import 'package:zaxo/core/constants/app_colors.dart';
import 'package:zaxo/core/constants/app_dimensions.dart';
import 'package:zaxo/core/constants/app_animations.dart';
import 'package:zaxo/core/extensions/context_extensions.dart';
import 'package:zaxo/core/utils/date_formatter.dart';
import 'package:zaxo/domain/entities/chat.dart';
import 'package:zaxo/domain/entities/user.dart';
import 'package:zaxo/presentation/blocs/chat/chat_bloc.dart';
import 'package:zaxo/presentation/blocs/chat/chat_event.dart';
import 'package:zaxo/presentation/blocs/chat/chat_state.dart';
import 'package:zaxo/presentation/widgets/online_status_indicator.dart';

/// Chat list screen with search, sections, swipe actions, and multi-select.
///
/// Features:
/// - SliverAppBar with blur effect on collapse
/// - Expandable search bar with morph animation
/// - Real-time filtering with debounce
/// - Section headers: "PINNED" / "RECENT" (sticky with blur)
/// - SliverList with BouncingScrollPhysics
/// - Each item: avatar with online indicator, name, last message,
///   timestamp, unread badge, pinned/muted icons
/// - Swipe: right = archive (green), left = more options (delete/mute/pin)
/// - Long press: multi-select mode with checkboxes
/// - Pull-to-refresh with custom indicator
/// - Empty state with floating illustration
/// - Staggered entrance animations
class ChatListScreen extends StatefulWidget {
  const ChatListScreen({super.key});

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen>
    with TickerProviderStateMixin {
  bool _isSearchExpanded = false;
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;
  final ScrollController _scrollController = ScrollController();
  bool _isAppBarCollapsed = false;

  @override
  void initState() {
    super.initState();
    context.read<ChatBloc>().add(const ChatStarted());

    _scrollController.addListener(() {
      final collapsed = _scrollController.hasClients &&
          _scrollController.offset > 80;
      if (collapsed != _isAppBarCollapsed) {
        setState(() => _isAppBarCollapsed = collapsed);
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _debounce?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      context.read<ChatBloc>().add(ChatSearchQueryChanged(query: query));
    });
  }

  void _toggleSearch() {
    setState(() => _isSearchExpanded = !_isSearchExpanded);
    if (!_isSearchExpanded) {
      _searchController.clear();
      context.read<ChatBloc>().add(const ChatSearchQueryChanged(query: ''));
    } else {
      // Auto-focus when expanding
      Future.delayed(const Duration(milliseconds: 200), () {
        FocusScope.of(context).requestFocus(FocusNode());
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ChatBloc, ChatState>(
      listener: (context, state) {
        if (state is ChatError) {
          context.showSnackBar(state.message, isError: true);
        }
      },
      builder: (context, state) {
        return CustomScrollView(
          controller: _scrollController,
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          slivers: [
            // ── SliverAppBar with search ─────────────────────
            _buildSliverAppBar(),

            // ── Refresh indicator ────────────────────────────
            CupertinoSliverRefreshControl(
              onRefresh: () async {
                HapticFeedback.lightImpact();
                context.read<ChatBloc>().add(const ChatRefreshed());
              },
            ),

            // ── Content ──────────────────────────────────────
            if (state is ChatLoaded) ...[
              if (state.filteredChats.isEmpty)
                const SliverFillRemaining(
                  child: _EmptyChatState(),
                )
              else ...[
                // Pinned section
                if (state.pinnedChats.isNotEmpty) ...[
                  _buildSectionHeader('PINNED'),
                  _buildChatList(state.pinnedChats, state),
                ],
                // Recent section
                if (state.recentChats.isNotEmpty) ...[
                  _buildSectionHeader('RECENT'),
                  _buildChatList(state.recentChats, state),
                ] else if (state.pinnedChats.isEmpty) ...[
                  _buildChatList(state.filteredChats, state),
                ],
              ],
            ] else if (state is ChatLoading) ...[
              const SliverFillRemaining(
                child: Center(child: CircularProgressIndicator.adaptive()),
              ),
            ] else if (state is ChatError) ...[
              SliverFillRemaining(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.error_outline,
                          size: 48, color: AppColors.error),
                      const SizedBox(height: 12),
                      Text(state.message,
                          style: context.textTheme.bodyMedium),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: () => context
                            .read<ChatBloc>()
                            .add(const ChatStarted()),
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  // ── SliverAppBar ─────────────────────────────────────────

  Widget _buildSliverAppBar() {
    return SliverAppBar(
      floating: true,
      pinned: true,
      expandedHeight: _isSearchExpanded ? 120 : 60,
      elevation: 0,
      backgroundColor: _isAppBarCollapsed
          ? context.isDarkMode
              ? AppColors.surface.withValues(alpha: 0.85)
              : AppColors.lightSurface.withValues(alpha: 0.85)
          : context.isDarkMode
              ? AppColors.surface
              : AppColors.lightSurface,
      flexibleSpace: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: _isAppBarCollapsed ? 10 : 0,
            sigmaY: _isAppBarCollapsed ? 10 : 0,
          ),
          child: FlexibleSpaceBar(
            titlePadding: EdgeInsets.zero,
            expandedTitleScale: 1.0,
            title: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.paddingLg,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  // Search bar (animated)
                  AnimatedSize(
                    duration: AppAnimations.durationNormal,
                    curve: AppAnimations.spring,
                    alignment: Alignment.topCenter,
                    child: _isSearchExpanded
                        ? _buildSearchField()
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      actions: [
        AnimatedSwitcher(
          duration: AppAnimations.durationFast,
          child: _isSearchExpanded
              ? IconButton(
                  key: const ValueKey('close_search'),
                  icon: const Icon(Icons.close),
                  onPressed: _toggleSearch,
                )
              : IconButton(
                  key: const ValueKey('open_search'),
                  icon: const Icon(Icons.search),
                  onPressed: _toggleSearch,
                ),
        ),
      ],
    );
  }

  Widget _buildSearchField() {
    return Container(
      height: 40,
      margin: const EdgeInsets.only(top: 8, bottom: 8),
      decoration: BoxDecoration(
        color: context.isDarkMode
            ? AppColors.surfaceVariant
            : AppColors.lightSurfaceVariant,
        borderRadius: BorderRadius.circular(20),
      ),
      child: TextField(
        controller: _searchController,
        onChanged: _onSearchChanged,
        autofocus: true,
        style: TextStyle(
          color: context.isDarkMode ? AppColors.textPrimary : AppColors.lightTextPrimary,
          fontSize: 14,
        ),
        decoration: InputDecoration(
          hintText: 'Search chats...',
          hintStyle: TextStyle(
            color: AppColors.textSecondary.withValues(alpha: 0.5),
          ),
          prefixIcon: const Icon(Icons.search, size: 20),
          prefixIconColor: AppColors.textSecondary,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 10),
        ),
      ),
    )
        .animate()
        .fadeIn(duration: AppAnimations.durationFast)
        .slideY(begin: -0.2, end: 0, duration: AppAnimations.durationNormal);
  }

  // ── Section Headers ──────────────────────────────────────

  Widget _buildSectionHeader(String title) {
    return SliverPersistentHeader(
      pinned: true,
      delegate: _StickySectionHeader(
        title: title,
        isDark: context.isDarkMode,
      ),
    );
  }

  // ── Chat List ────────────────────────────────────────────

  Widget _buildChatList(List<Chat> chats, ChatLoaded state) {
    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final chat = chats[index];
          final isSelected =
              state.isSelecting && state.selectedChatIds.contains(chat.id);

          return _ChatListItem(
            chat: chat,
            isSelecting: state.isSelecting,
            isSelected: isSelected,
            staggerIndex: index,
            onTap: () {
              if (state.isSelecting) {
                context.read<ChatBloc>().add(
                      ChatSelectionToggled(chatId: chat.id),
                    );
              } else {
                context.read<ChatBloc>().add(
                      ChatSelected(chatId: chat.id),
                    );
                context.push('/chat/${chat.id}');
              }
            },
            onLongPress: () {
              HapticFeedback.mediumImpact();
              if (!state.isSelecting) {
                context.read<ChatBloc>().add(
                      const ChatSelectionModeToggled(isSelecting: true),
                    );
                context.read<ChatBloc>().add(
                      ChatSelectionToggled(chatId: chat.id),
                    );
              }
            },
            onArchive: () {
              context.read<ChatBloc>().add(
                    ChatArchived(chatId: chat.id, isArchived: true),
                  );
            },
            onDelete: () {
              context.read<ChatBloc>().add(
                    ChatDeleted(chatId: chat.id),
                  );
            },
            onPin: () {
              context.read<ChatBloc>().add(
                    ChatPinned(chatId: chat.id, isPinned: !chat.isPinned),
                  );
            },
            onMute: () {
              context.read<ChatBloc>().add(
                    ChatMuted(chatId: chat.id, isMuted: !chat.isMuted),
                  );
            },
          );
        },
        childCount: chats.length,
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════
//  Chat List Item
// ══════════════════════════════════════════════════════════

class _ChatListItem extends StatelessWidget {
  const _ChatListItem({
    required this.chat,
    required this.isSelecting,
    required this.isSelected,
    required this.staggerIndex,
    required this.onTap,
    required this.onLongPress,
    required this.onArchive,
    required this.onDelete,
    required this.onPin,
    required this.onMute,
  });

  final Chat chat;
  final bool isSelecting;
  final bool isSelected;
  final int staggerIndex;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final VoidCallback onArchive;
  final VoidCallback onDelete;
  final VoidCallback onPin;
  final VoidCallback onMute;

  /// Get the display name for a chat.
  String get _displayName {
    if (chat.isGroup) return chat.groupName ?? 'Group';
    return chat.participants.isNotEmpty ? chat.participants.first.name : 'Unknown';
  }

  /// Get the avatar URL for a chat.
  String? get _avatarUrl {
    if (chat.isGroup) return chat.groupAvatar;
    return chat.participants.isNotEmpty ? chat.participants.first.avatarUrl : null;
  }

  /// Whether the other participant is online.
  bool get _isOnline {
    if (chat.isGroup) return false;
    return chat.participants.isNotEmpty && chat.participants.first.isOnline;
  }

  @override
  Widget build(BuildContext context) {
    final widget = Slidable(
      key: ValueKey(chat.id),
      endActionPane: ActionPane(
        extentRatio: 0.25,
        motion: const StretchMotion(),
        children: [
          SlidableAction(
            onPressed: (_) => onArchive(),
            backgroundColor: AppColors.success,
            foregroundColor: Colors.white,
            icon: Icons.archive,
            label: 'Archive',
            borderRadius: const BorderRadius.horizontal(
              left: Radius.circular(AppDimensions.radiusMd),
            ),
          ),
        ],
      ),
      startActionPane: ActionPane(
        extentRatio: 0.5,
        motion: const StretchMotion(),
        children: [
          SlidableAction(
            onPressed: (_) => onDelete(),
            backgroundColor: AppColors.error,
            foregroundColor: Colors.white,
            icon: Icons.delete,
            label: 'Delete',
          ),
          SlidableAction(
            onPressed: (_) => onMute(),
            backgroundColor: AppColors.warning,
            foregroundColor: Colors.white,
            icon: chat.isMuted ? Icons.volume_up : Icons.volume_off,
            label: chat.isMuted ? 'Unmute' : 'Mute',
          ),
          SlidableAction(
            onPressed: (_) => onPin(),
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            icon: chat.isPinned ? Icons.push_pin : Icons.push_pin,
            label: chat.isPinned ? 'Unpin' : 'Pin',
          ),
        ],
      ),
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: AnimatedContainer(
          duration: AppAnimations.durationFast,
          color: isSelected
              ? AppColors.primary.withValues(alpha: 0.12)
              : Colors.transparent,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.paddingLg,
              vertical: AppDimensions.paddingSm,
            ),
            child: Row(
              children: [
                // Checkbox or Avatar
                if (isSelecting)
                  Padding(
                    padding: const EdgeInsets.only(right: AppDimensions.paddingMd),
                    child: AnimatedSwitcher(
                      duration: AppAnimations.durationFast,
                      child: Icon(
                        isSelected
                            ? Icons.check_circle
                            : Icons.circle_outlined,
                        key: ValueKey(isSelected),
                        color: isSelected ? AppColors.primary : AppColors.outline,
                        size: 24,
                      ),
                    ),
                  )
                else
                  Padding(
                    padding: const EdgeInsets.only(right: AppDimensions.paddingMd),
                    child: AvatarWithStatus(
                      avatarUrl: _avatarUrl,
                      name: _displayName,
                      isOnline: _isOnline,
                      avatarSize: AppDimensions.avatarMd,
                    ),
                  ),

                // Name + last message
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              _displayName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 15,
                                color: context.isDarkMode
                                    ? AppColors.textPrimary
                                    : AppColors.lightTextPrimary,
                              ),
                            ),
                          ),
                          if (chat.isPinned)
                            Padding(
                              padding: const EdgeInsets.only(left: 4),
                              child: Icon(
                                Icons.push_pin,
                                size: 14,
                                color: AppColors.textSecondary
                                    .withValues(alpha: 0.6),
                              ),
                            ),
                          if (chat.isMuted)
                            Padding(
                              padding: const EdgeInsets.only(left: 4),
                              child: Icon(
                                Icons.volume_off,
                                size: 14,
                                color: AppColors.textSecondary
                                    .withValues(alpha: 0.6),
                              ),
                            ),
                          const SizedBox(width: 6),
                          Text(
                            chat.lastMessageTime != null
                                ? DateFormatter.formatChatListTime(
                                    chat.lastMessageTime!)
                                : '',
                            style: TextStyle(
                              fontSize: 12,
                              color: chat.unreadCount > 0
                                  ? AppColors.primary
                                  : AppColors.textSecondary,
                              fontWeight: chat.unreadCount > 0
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              _lastMessagePreview,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                          if (chat.unreadCount > 0)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.unreadBadge,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              constraints: const BoxConstraints(
                                minWidth: AppDimensions.unreadBadgeMinWidth,
                                minHeight: AppDimensions.unreadBadgeSize - 4,
                              ),
                              child: Text(
                                '${chat.unreadCount}',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );

    // Staggered entrance animation
    return widget
        .animate()
        .fadeIn(
          duration: AppAnimations.durationNormal,
          delay: AppAnimations.staggerAt(staggerIndex.clamp(0, 15)),
        )
        .slideX(
          begin: 0.05,
          end: 0,
          duration: AppAnimations.durationNormal,
          curve: AppAnimations.defaultCurve,
          delay: AppAnimations.staggerAt(staggerIndex.clamp(0, 15)),
        );
  }

  String get _lastMessagePreview {
    final msg = chat.lastMessage;
    if (msg == null) return 'No messages yet';
    if (msg.isDeleted) return 'This message was deleted';

    switch (msg.type) {
      case MessageType.text:
        return msg.content;
      case MessageType.image:
        return '📷 Photo';
      case MessageType.voice:
        return '🎤 Voice message';
      case MessageType.video:
        return '🎥 Video';
      case MessageType.document:
        return '📄 Document';
      case MessageType.location:
        return '📍 Location';
      case MessageType.contact:
        return '👤 Contact';
    }
  }
}

// ══════════════════════════════════════════════════════════
//  Sticky Section Header
// ══════════════════════════════════════════════════════════

class _StickySectionHeader extends SliverPersistentHeaderDelegate {
  _StickySectionHeader({
    required this.title,
    required this.isDark,
  });

  final String title;
  final bool isDark;

  @override
  double get minExtent => 32;

  @override
  double get maxExtent => 32;

  @override
  bool shouldRebuild(covariant _StickySectionHeader oldDelegate) {
    return title != oldDelegate.title || isDark != oldDelegate.isDark;
  }

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          color: (isDark ? AppColors.surface : AppColors.lightSurface)
              .withValues(alpha: 0.85),
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.paddingLg,
            vertical: 6,
          ),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              title,
              style: TextStyle(
                color: AppColors.primary,
                fontSize: 12,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════
//  Empty State
// ══════════════════════════════════════════════════════════

class _EmptyChatState extends StatelessWidget {
  const _EmptyChatState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Floating illustration placeholder
          Container(
            width: 160,
            height: 160,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.08),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.chat_bubble_outline,
              size: 64,
              color: AppColors.primary.withValues(alpha: 0.4),
            ),
          )
              .animate(onPlay: (c) => c.repeat(reverse: true))
              .moveY(
                begin: 0,
                end: -12,
                duration: 2000.ms,
                curve: Curves.easeInOut,
              ),
          const SizedBox(height: 24),
          Text(
            'No conversations yet',
            style: context.textTheme.titleMedium?.copyWith(
              color: context.isDarkMode
                  ? AppColors.textSecondary
                  : AppColors.lightTextSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Start a new chat to begin messaging',
            style: context.textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondary.withValues(alpha: 0.6),
            ),
          ),
        ],
      ),
    );
  }
}
