import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:zaxo/core/constants/app_colors.dart';
import 'package:zaxo/core/constants/app_dimensions.dart';
import 'package:zaxo/core/constants/app_animations.dart';
import 'package:zaxo/core/extensions/context_extensions.dart';
import 'package:zaxo/core/utils/date_formatter.dart';
import 'package:zaxo/domain/entities/message.dart';
import 'package:zaxo/domain/entities/chat.dart';
import 'package:zaxo/domain/entities/user.dart';
import 'package:zaxo/presentation/blocs/message/message_bloc.dart';
import 'package:zaxo/presentation/blocs/message/message_event.dart';
import 'package:zaxo/presentation/blocs/message/message_state.dart';
import 'package:zaxo/presentation/widgets/message_bubble.dart';
import 'package:zaxo/presentation/widgets/typing_indicator.dart';
import 'package:zaxo/presentation/widgets/online_status_indicator.dart';
import 'package:zaxo/presentation/widgets/glassmorphism_card.dart';

/// Full chat screen with message list, input bar, typing indicator,
/// encryption banner, reply feature, and scroll-to-bottom FAB.
///
/// Features:
/// - AppBar: back button, contact avatar + name, online/typing status,
///   video/audio call buttons, more options
/// - Message list: inverted AnimatedList, grouped by date separators
/// - Message bubbles: sent (gradient purple→pink), received (surface variant)
/// - Tap to show timestamp, double-tap for heart reaction
/// - Long press: context menu (Reply, Forward, Copy, Delete, Star)
/// - Typing indicator: 3 bouncing dots
/// - Input bar: Glassmorphism, attachment (+), text input (auto-expanding),
///   emoji button, voice note button, send button (morphs mic → arrow)
/// - Reply: swipe right on message, quoted preview above input
/// - Encryption banner at top
/// - Scroll to bottom FAB when scrolled up
/// - Message types: text, image, voice, video, document, location, contact
class ChatScreen extends StatefulWidget {
  const ChatScreen({
    super.key,
    required this.chatId,
    this.contactName = 'Unknown',
    this.contactAvatarUrl,
    this.isContactOnline = false,
    this.isContactTyping = false,
  });

  final String chatId;
  final String contactName;
  final String? contactAvatarUrl;
  final bool isContactOnline;
  final bool isContactTyping;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen>
    with TickerProviderStateMixin {
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _inputFocusNode = FocusNode();

  bool _isEmojiVisible = false;
  bool _isScrollToBottomVisible = false;
  bool _isRecordingVoice = false;

  // Reply state
  Message? _replyingTo;

  // Context menu
  Message? _contextMenuMessage;
  final GlobalKey<PopupMenuButtonState> _popupKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    context
        .read<MessageBloc>()
        .add(MessageLoadRequested(chatId: widget.chatId));

    _scrollController.addListener(_onScroll);
    _inputController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    _inputFocusNode.dispose();
    super.dispose();
  }

  void _onScroll() {
    final show = _scrollController.hasClients &&
        _scrollController.offset > 300;
    if (show != _isScrollToBottomVisible) {
      setState(() => _isScrollToBottomVisible = show);
    }
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        0,
        duration: AppAnimations.durationNormal,
        curve: Curves.easeOutCubic,
      );
    }
  }

  bool get _hasText => _inputController.text.trim().isNotEmpty;

  void _sendMessage() {
    final text = _inputController.text.trim();
    if (text.isEmpty) return;

    context.read<MessageBloc>().add(
          MessageSent(
            chatId: widget.chatId,
            content: text,
            replyToId: _replyingTo?.id,
          ),
        );

    _inputController.clear();
    setState(() => _replyingTo = null);
    _scrollToBottom();
  }

  void _startReply(Message message) {
    setState(() => _replyingTo = message);
    HapticFeedback.lightImpact();
  }

  void _cancelReply() {
    setState(() => _replyingTo = null);
  }

  void _toggleEmoji() {
    setState(() => _isEmojiVisible = !_isEmojiVisible);
    if (_isEmojiVisible) {
      _inputFocusNode.unfocus();
    } else {
      _inputFocusNode.requestFocus();
    }
  }

  void _onEmojiSelected(Category? category, Emoji emoji) {
    _inputController.text += emoji.emoji;
  }

  void _onBackspacePressed() {
    final text = _inputController.text;
    if (text.isNotEmpty) {
      _inputController.text = text.substring(0, text.length - 1);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<MessageBloc, MessageState>(
      listener: (context, state) {
        if (state is MessageError) {
          context.showSnackBar(state.message, isError: true);
        }
      },
      builder: (context, state) {
        final messages = state is MessageLoaded
            ? state.messages
            : state is MessageSending
                ? state.messages
                : <Message>[];

        return Scaffold(
          appBar: _buildAppBar(),
          body: Column(
            children: [
              // Encryption banner
              _buildEncryptionBanner(),

              // Messages
              Expanded(
                child: _buildMessageList(messages),
              ),

              // Typing indicator
              if (widget.isContactTyping)
                Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: const EdgeInsets.only(
                      left: AppDimensions.paddingLg,
                      bottom: AppDimensions.paddingSm,
                    ),
                    child: const TypingBubble(visible: true),
                  ),
                ),

              // Reply preview
              if (_replyingTo != null) _buildReplyPreview(),

              // Input bar
              _buildInputBar(),

              // Emoji picker
              if (_isEmojiVisible) _buildEmojiPicker(),
            ],
          ),
        );
      },
    );
  }

  // ── App Bar ──────────────────────────────────────────────

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      leadingWidth: 40,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: () => context.pop(),
        padding: EdgeInsets.zero,
      ),
      title: InkWell(
        onTap: () {
          // TODO: Navigate to contact profile
        },
        borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.paddingXs,
            vertical: AppDimensions.paddingXs,
          ),
          child: Row(
            children: [
              // Avatar
              AvatarWithStatus(
                avatarUrl: widget.contactAvatarUrl,
                name: widget.contactName,
                isOnline: widget.isContactOnline,
                avatarSize: AppDimensions.avatarSm,
              ),
              const SizedBox(width: AppDimensions.paddingSm),
              // Name + status
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.contactName,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                      color: context.isDarkMode
                          ? AppColors.textPrimary
                          : AppColors.lightTextPrimary,
                    ),
                  ),
                  Text(
                    widget.isContactTyping
                        ? 'typing...'
                        : widget.isContactOnline
                            ? 'Online'
                            : 'Offline',
                    style: TextStyle(
                      fontSize: 12,
                      color: widget.isContactTyping || widget.isContactOnline
                          ? AppColors.onlineIndicator
                          : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.videocam_outlined),
          onPressed: () {
            context.push('/call/video/${widget.chatId}');
          },
          tooltip: 'Video call',
        ),
        IconButton(
          icon: const Icon(Icons.phone_outlined),
          onPressed: () {
            context.push('/call/audio/${widget.chatId}');
          },
          tooltip: 'Audio call',
        ),
        PopupMenuButton<String>(
          key: _popupKey,
          icon: const Icon(Icons.more_vert),
          onSelected: (value) {
            // TODO: Handle menu items
          },
          itemBuilder: (context) => [
            const PopupMenuItem(value: 'view_contact', child: Text('View contact')),
            const PopupMenuItem(value: 'media', child: Text('Media, links, and docs')),
            const PopupMenuItem(value: 'search', child: Text('Search')),
            const PopupMenuItem(value: 'mute', child: Text('Mute notifications')),
            const PopupMenuItem(value: 'wallpaper', child: Text('Wallpaper')),
          ],
        ),
      ],
    );
  }

  // ── Encryption Banner ────────────────────────────────────

  Widget _buildEncryptionBanner() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.paddingLg,
        vertical: AppDimensions.paddingSm,
      ),
      color: AppColors.primary.withValues(alpha: 0.06),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.lock_outline,
              size: 14, color: AppColors.textSecondary.withValues(alpha: 0.7)),
          const SizedBox(width: 6),
          Text(
            'Messages are end-to-end encrypted',
            style: TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary.withValues(alpha: 0.7),
            ),
          ),
        ],
      ),
    );
  }

  // ── Message List ─────────────────────────────────────────

  Widget _buildMessageList(List<Message> messages) {
    if (messages.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.chat_outlined,
                size: 48,
                color: AppColors.textSecondary.withValues(alpha: 0.3)),
            const SizedBox(height: 12),
            Text(
              'No messages yet',
              style: TextStyle(
                color: AppColors.textSecondary.withValues(alpha: 0.5),
              ),
            ),
          ],
        ),
      );
    }

    // Build grouped messages with date separators
    final grouped = _groupMessagesByDate(messages);

    return Stack(
      children: [
        ListView.builder(
          controller: _scrollController,
          reverse: true,
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          padding: const EdgeInsets.symmetric(
            vertical: AppDimensions.paddingSm,
          ),
          itemCount: grouped.length,
          itemBuilder: (context, index) {
            final item = grouped[index];
            if (item.isSeparator) {
              return _DateSeparator(date: item.date!);
            }

            final msg = item.message!;
            final isMine = msg.senderId.isNotEmpty &&
                msg.isMine(msg.senderId); // Simplified; real app uses currentUserId

            return Slidable(
              key: ValueKey(msg.id),
              endActionPane: ActionPane(
                extentRatio: 0.2,
                motion: const StretchMotion(),
                children: [
                  SlidableAction(
                    onPressed: (_) => _startReply(msg),
                    backgroundColor: AppColors.primary.withValues(alpha: 0.15),
                    foregroundColor: AppColors.primary,
                    icon: Icons.reply,
                    borderRadius: const BorderRadius.horizontal(
                      left: Radius.circular(AppDimensions.radiusMd),
                    ),
                  ),
                ],
              ),
              child: MessageBubble(
                message: msg,
                isMine: isMine,
                showTail: _shouldShowTail(messages, index),
                replyToContent: msg.replyToId != null ? 'Reply content' : null,
                replyToSenderName: msg.replyToId != null ? 'Sender' : null,
                onDoubleTap: () {
                  // Heart reaction
                  HapticFeedback.mediumImpact();
                },
                onLongPress: () => _showContextMenu(msg),
                onTap: () {
                  // Toggle timestamp
                },
              ),
            );
          },
        ),

        // Scroll to bottom FAB
        if (_isScrollToBottomVisible)
          Positioned(
            right: 16,
            bottom: 16,
            child: SizedBox(
              width: 40,
              height: 40,
              child: FloatingActionButton(
                mini: true,
                onPressed: _scrollToBottom,
                backgroundColor: context.isDarkMode
                    ? AppColors.surfaceVariant
                    : AppColors.lightSurfaceVariant,
                elevation: 2,
                child: Icon(
                  Icons.keyboard_arrow_down,
                  color: context.isDarkMode
                      ? AppColors.textPrimary
                      : AppColors.lightTextPrimary,
                ),
              ),
            ),
          )
                .animate()
                .fadeIn(duration: AppAnimations.durationFast)
                .scale(
                  begin: const Offset(0.5, 0.5),
                  end: const Offset(1, 1),
                  duration: AppAnimations.durationFast,
                ),
      ],
    );
  }

  // ── Reply Preview ────────────────────────────────────────

  Widget _buildReplyPreview() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.paddingLg,
        vertical: AppDimensions.paddingSm,
      ),
      color: context.isDarkMode
          ? AppColors.surfaceVariant.withValues(alpha: 0.5)
          : AppColors.lightSurfaceVariant.withValues(alpha: 0.5),
      child: IntrinsicHeight(
        child: Row(
          children: [
            Container(
              width: 3,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _replyingTo!.senderId.isNotEmpty ? 'You' : widget.contactName,
                    style: TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _replyingTo!.content,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.close, size: 18),
              onPressed: _cancelReply,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              color: AppColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }

  // ── Input Bar ────────────────────────────────────────────

  Widget _buildInputBar() {
    return Container(
      padding: EdgeInsets.only(
        left: AppDimensions.paddingSm,
        right: AppDimensions.paddingSm,
        top: AppDimensions.paddingXs,
        bottom: AppDimensions.paddingSm +
            (context.viewPadding.bottom > 0 ? 0 : AppDimensions.paddingXs),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppDimensions.radiusXxl),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            decoration: BoxDecoration(
              color: context.isDarkMode
                  ? AppColors.surfaceVariant.withValues(alpha: 0.9)
                  : AppColors.lightSurfaceVariant.withValues(alpha: 0.9),
              borderRadius: BorderRadius.circular(AppDimensions.radiusXxl),
              border: Border.all(
                color: AppColors.outline.withValues(alpha: 0.1),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                // Attachment button
                IconButton(
                  icon: Icon(
                    Icons.add_circle_outline,
                    color: AppColors.textSecondary,
                    size: AppDimensions.chatInputIconSize,
                  ),
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    _showAttachmentSheet();
                  },
                  padding: const EdgeInsets.all(AppDimensions.paddingSm),
                ),

                // Text input
                Flexible(
                  child: TextField(
                    controller: _inputController,
                    focusNode: _inputFocusNode,
                    maxLines: 5,
                    minLines: 1,
                    textInputAction: TextInputAction.newline,
                    style: TextStyle(
                      fontSize: 15,
                      color: context.isDarkMode
                          ? AppColors.textPrimary
                          : AppColors.lightTextPrimary,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Message',
                      hintStyle: TextStyle(
                        color: AppColors.textSecondary.withValues(alpha: 0.5),
                      ),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: AppDimensions.paddingMd,
                      ),
                    ),
                  ),
                ),

                // Emoji button
                IconButton(
                  icon: Icon(
                    _isEmojiVisible
                        ? Icons.keyboard
                        : Icons.emoji_emotions_outlined,
                    color: AppColors.textSecondary,
                    size: AppDimensions.chatInputIconSize,
                  ),
                  onPressed: _toggleEmoji,
                  padding: const EdgeInsets.all(AppDimensions.paddingSm),
                ),

                // Send / Voice button
                AnimatedSwitcher(
                  duration: AppAnimations.durationFast,
                  transitionBuilder: (child, animation) {
                    return ScaleTransition(
                      scale: animation,
                      child: child,
                    );
                  },
                  child: _hasText
                      ? IconButton(
                          key: const ValueKey('send'),
                          icon: Container(
                            width: 36,
                            height: 36,
                            decoration: const BoxDecoration(
                              gradient: AppColors.primaryGradient,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.send,
                              color: Colors.white,
                              size: 18,
                            ),
                          ),
                          onPressed: _sendMessage,
                          padding: const EdgeInsets.all(AppDimensions.paddingXs),
                        )
                      : GestureDetector(
                          key: const ValueKey('mic'),
                          onLongPressStart: (_) {
                            setState(() => _isRecordingVoice = true);
                            HapticFeedback.mediumImpact();
                          },
                          onLongPressEnd: (_) {
                            setState(() => _isRecordingVoice = false);
                            HapticFeedback.lightImpact();
                            // TODO: Send voice note
                          },
                          child: IconButton(
                            icon: Icon(
                              _isRecordingVoice ? Icons.mic : Icons.mic_none,
                              color: _isRecordingVoice
                                  ? AppColors.error
                                  : AppColors.textSecondary,
                              size: AppDimensions.chatInputIconSize,
                            ),
                            onPressed: null,
                            padding:
                                const EdgeInsets.all(AppDimensions.paddingSm),
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Emoji Picker ─────────────────────────────────────────

  Widget _buildEmojiPicker() {
    return SizedBox(
      height: 280,
      child: EmojiPicker(
        onEmojiSelected: _onEmojiSelected,
        onBackspacePressed: _onBackspacePressed,
        config: Config(
          height: 280,
          checkPlatformCompatibility: true,
          skinToneConfig: const SkinToneConfig(),
          categoryViewConfig: CategoryViewConfig(
            iconColor: AppColors.textSecondary,
            iconColorSelected: AppColors.primary,
          ),
          bottomActionBarConfig: const BottomActionBarConfig(),
          searchViewConfig: SearchViewConfig(
            buttonIconColor: AppColors.textSecondary,
            buttonColor: AppColors.primary,
          ),
        ),
      ),
    );
  }

  // ── Context Menu ─────────────────────────────────────────

  void _showContextMenu(Message message) {
    final isDark = context.isDarkMode;

    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? AppColors.surface : AppColors.lightSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppDimensions.radiusXl),
        ),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Drag handle
            Container(
              margin: const EdgeInsets.only(top: 8),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.outline.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.reply),
              title: const Text('Reply'),
              onTap: () {
                Navigator.pop(context);
                _startReply(message);
              },
            ),
            ListTile(
              leading: const Icon(Icons.forward),
              title: const Text('Forward'),
              onTap: () {
                Navigator.pop(context);
                // TODO: Forward
              },
            ),
            ListTile(
              leading: const Icon(Icons.copy),
              title: const Text('Copy'),
              onTap: () {
                Navigator.pop(context);
                Clipboard.setData(ClipboardData(text: message.content));
                this.context.showSnackBar('Message copied');
              },
            ),
            ListTile(
              leading: Icon(
                message.isStarred ? Icons.star : Icons.star_border,
              ),
              title: Text(message.isStarred ? 'Unstar' : 'Star'),
              onTap: () {
                Navigator.pop(context);
                this
                    .context
                    .read<MessageBloc>()
                    .add(MessageStarred(messageId: message.id));
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete, color: AppColors.error),
              title: const Text('Delete',
                  style: TextStyle(color: AppColors.error)),
              onTap: () {
                Navigator.pop(context);
                this
                    .context
                    .read<MessageBloc>()
                    .add(MessageDeleted(messageId: message.id));
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  // ── Attachment Sheet ─────────────────────────────────────

  void _showAttachmentSheet() {
    final isDark = context.isDarkMode;

    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? AppColors.surface : AppColors.lightSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppDimensions.radiusXl),
        ),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.paddingXl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Drag handle
              Container(
                margin: const EdgeInsets.only(bottom: 16),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.outline.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _AttachmentOption(
                    icon: Icons.insert_drive_file,
                    label: 'Document',
                    color: AppColors.primary,
                    onTap: () {
                      Navigator.pop(context);
                      // TODO: Pick document
                    },
                  ),
                  _AttachmentOption(
                    icon: Icons.camera_alt,
                    label: 'Camera',
                    color: AppColors.secondary,
                    onTap: () {
                      Navigator.pop(context);
                      // TODO: Open camera
                    },
                  ),
                  _AttachmentOption(
                    icon: Icons.photo_library,
                    label: 'Gallery',
                    color: AppColors.tertiary,
                    onTap: () {
                      Navigator.pop(context);
                      // TODO: Pick from gallery
                    },
                  ),
                  _AttachmentOption(
                    icon: Icons.headphones,
                    label: 'Audio',
                    color: AppColors.warning,
                    onTap: () {
                      Navigator.pop(context);
                      // TODO: Pick audio
                    },
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _AttachmentOption(
                    icon: Icons.location_on,
                    label: 'Location',
                    color: AppColors.success,
                    onTap: () {
                      Navigator.pop(context);
                      // TODO: Share location
                    },
                  ),
                  _AttachmentOption(
                    icon: Icons.person,
                    label: 'Contact',
                    color: AppColors.primaryLight,
                    onTap: () {
                      Navigator.pop(context);
                      // TODO: Share contact
                    },
                  ),
                  _AttachmentOption(
                    icon: Icons.poll,
                    label: 'Poll',
                    color: AppColors.secondaryLight,
                    onTap: () {
                      Navigator.pop(context);
                      // TODO: Create poll
                    },
                  ),
                  const SizedBox(width: 56), // Balance the row
                ],
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  // ── Helpers ──────────────────────────────────────────────

  /// Group messages with date separators for the inverted list.
  List<_MessageListItem> _groupMessagesByDate(List<Message> messages) {
    final items = <_MessageListItem>[];
    DateTime? lastDate;

    // Iterate in reverse because the list is displayed in reverse
    for (final msg in messages.reversed) {
      final msgDate = DateTime(
        msg.createdAt.year,
        msg.createdAt.month,
        msg.createdAt.day,
      );

      if (lastDate == null || msgDate != lastDate) {
        items.add(_MessageListItem(date: msgDate));
        lastDate = msgDate;
      }

      items.add(_MessageListItem(message: msg));
    }

    // Reverse the whole thing since ListView is reversed
    return items.reversed.toList();
  }

  /// Whether to show the bubble tail for a message at the given index.
  bool _shouldShowTail(List<Message> messages, int displayIndex) {
    // Simplified: show tail on the last message in each sender group
    // Since we have separators mixed in, we use a simplified approach
    return true;
  }
}

// ══════════════════════════════════════════════════════════
//  Date Separator
// ══════════════════════════════════════════════════════════

class _DateSeparator extends StatelessWidget {
  const _DateSeparator({required this.date});

  final DateTime date;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: AppDimensions.paddingSm,
      ),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 4,
          ),
          decoration: BoxDecoration(
            color: context.isDarkMode
                ? AppColors.surfaceVariant.withValues(alpha: 0.7)
                : AppColors.lightSurfaceVariant.withValues(alpha: 0.7),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            DateFormatter.formatDateSeparator(date),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════
//  Message List Item wrapper
// ══════════════════════════════════════════════════════════

class _MessageListItem {
  _MessageListItem({this.message, this.date});

  final Message? message;
  final DateTime? date;

  bool get isSeparator => date != null;
}

// ══════════════════════════════════════════════════════════
//  Attachment Option
// ══════════════════════════════════════════════════════════

class _AttachmentOption extends StatelessWidget {
  const _AttachmentOption({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: context.isDarkMode
                  ? AppColors.textSecondary
                  : AppColors.lightTextSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
