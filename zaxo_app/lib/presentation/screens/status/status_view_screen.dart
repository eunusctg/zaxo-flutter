import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';

import 'package:zaxo/core/constants/app_colors.dart';
import 'package:zaxo/core/constants/app_dimensions.dart';
import 'package:zaxo/core/constants/app_animations.dart';
import 'package:zaxo/core/theme/app_theme.dart';
import 'package:zaxo/core/extensions/context_extensions.dart';
import 'package:zaxo/core/utils/date_formatter.dart';
import 'package:zaxo/data/models/status_model.dart';
import 'package:zaxo/domain/entities/status.dart';
import 'package:zaxo/presentation/blocs/status/status_bloc.dart';
import 'package:zaxo/presentation/blocs/status/status_event.dart';
import 'package:zaxo/presentation/blocs/status/status_state.dart';
import 'package:zaxo/presentation/widgets/profile_avatar.dart';

/// Full-screen status viewer with progress bars, auto-advance,
/// pause on touch, swipe navigation, and reply gesture.
class StatusViewScreen extends StatefulWidget {
  const StatusViewScreen({super.key});

  @override
  State<StatusViewScreen> createState() => _StatusViewScreenState();
}

class _StatusViewScreenState extends State<StatusViewScreen>
    with TickerProviderStateMixin {
  late AnimationController _progressController;
  bool _isPaused = false;
  bool _showReplyInput = false;
  final TextEditingController _replyController = TextEditingController();

  /// Duration per status segment.
  static const _segmentDuration = Duration(seconds: 5);

  @override
  void initState() {
    super.initState();
    _progressController = AnimationController(
      vsync: this,
      duration: _segmentDuration,
    );

    _progressController.addStatusListener((status) {
      if (status == AnimationStatus.completed && !_isPaused) {
        _advanceToNext();
      }
    });

    // Start animation after first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startProgressAnimation();
    });
  }

  void _startProgressAnimation() {
    if (!_isPaused) {
      _progressController.forward(from: 0);
    }
  }

  void _advanceToNext() {
    final state = context.read<StatusBloc>().state;
    if (state is StatusViewing && state.hasNext) {
      context.read<StatusBloc>().add(const StatusDismissed());
      // Trigger next via the bloc auto-advance or manual
      setState(() {});
      _startProgressAnimation();
    } else {
      // No more statuses — dismiss
      _dismiss();
    }
  }

  void _goToPrevious() {
    final state = context.read<StatusBloc>().state;
    if (state is StatusViewing && state.hasPrevious) {
      // Re-emit with previous index
      context.read<StatusBloc>().add(
            StatusSelected(userId: state.userId),
          );
      _startProgressAnimation();
    }
  }

  void _dismiss() {
    context.read<StatusBloc>().add(const StatusDismissed());
    context.pop();
  }

  @override
  void dispose() {
    _progressController.dispose();
    _replyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<StatusBloc, StatusState>(
      builder: (context, state) {
        if (state is! StatusViewing) {
          return const SizedBox.shrink();
        }

        final currentStatus = state.currentStatus;
        final totalStatuses = state.statuses.length;
        final currentIndex = state.currentIndex;

        return Scaffold(
          backgroundColor: Colors.black,
          body: GestureDetector(
            // Pause on touch down, resume on release
            onPanDown: (_) {
              setState(() {
                _isPaused = true;
                _progressController.stop();
              });
            },
            onPanEnd: (_) {
              setState(() {
                _isPaused = false;
                _progressController.forward();
              });
            },
            // Swipe left/right to navigate
            onHorizontalDragEnd: (details) {
              if (details.primaryVelocity == null) return;
              if (details.primaryVelocity! < -300) {
                // Swipe left → next
                _advanceToNext();
              } else if (details.primaryVelocity! > 300) {
                // Swipe right → previous
                _goToPrevious();
              }
            },
            // Swipe up reveals reply input
            onVerticalDragEnd: (details) {
              if (details.primaryVelocity != null &&
                  details.primaryVelocity! < -200) {
                setState(() => _showReplyInput = true);
              }
            },
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Background: image/video with gradient overlay
                _buildStatusContent(currentStatus),

                // Gradient overlay for readability
                _buildGradientOverlay(),

                // Progress bars at top
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: _ProgressBars(
                    totalSegments: totalStatuses,
                    currentIndex: currentIndex,
                    progressAnimation: _progressController,
                  ),
                ),

                // Top bar with close and user info
                Positioned(
                  top: 28,
                  left: 0,
                  right: 0,
                  child: _TopBar(
                    status: currentStatus,
                    onClose: _dismiss,
                  ),
                ),

                // Caption text at bottom
                if (currentStatus.caption != null &&
                    currentStatus.caption!.isNotEmpty)
                  Positioned(
                    bottom: _showReplyInput ? 140 : 60,
                    left: AppDimensions.paddingLg,
                    right: AppDimensions.paddingLg,
                    child: _CaptionText(caption: currentStatus.caption!),
                  ),

                // Reply input
                if (_showReplyInput)
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: _ReplyInput(
                      controller: _replyController,
                      onSend: () {
                        // TODO: Send reply
                        _replyController.clear();
                        setState(() => _showReplyInput = false);
                      },
                      onClose: () {
                        setState(() => _showReplyInput = false);
                      },
                    ),
                  ),

                // Navigation tap zones
                if (!_showReplyInput)
                  Positioned(
                    top: 80,
                    bottom: 80,
                    left: 0,
                    right: 0,
                    child: Row(
                      children: [
                        // Tap left → previous
                        Expanded(
                          flex: 1,
                          child: GestureDetector(
                            onTap: _goToPrevious,
                          ),
                        ),
                        // Tap right → next
                        Expanded(
                          flex: 2,
                          child: GestureDetector(
                            onTap: _advanceToNext,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatusContent(Status status) {
    if (status.type == StatusMediaType.image && status.mediaUrl != null) {
      return Image.network(
        status.mediaUrl!,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (_, __, ___) => _buildTextBackground(status),
      );
    }

    if (status.type == StatusMediaType.video && status.mediaUrl != null) {
      // Video placeholder
      return Container(
        color: Colors.black,
        child: const Center(
          child: Icon(
            Icons.play_circle_outline,
            color: Colors.white54,
            size: 64,
          ),
        ),
      );
    }

    return _buildTextBackground(status);
  }

  Widget _buildTextBackground(Status status) {
    final bgColor = status.bgColor != null
        ? _parseHexColor(status.bgColor!)
        : null;

    return Container(
      decoration: BoxDecoration(
        gradient: bgColor != null
            ? null
            : const LinearGradient(
                colors: [AppColors.primaryDark, AppColors.tertiary],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
        color: bgColor,
      ),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.paddingXxl),
          child: Text(
            status.text ?? status.caption ?? '',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.w500,
              fontFamily: 'Outfit',
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }

  Widget _buildGradientOverlay() {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.center,
          colors: [
            Colors.black54,
            Colors.transparent,
          ],
          stops: [0.0, 0.3],
        ),
      ),
    );
  }

  Color? _parseHexColor(String hex) {
    try {
      return Color(int.parse(hex.replaceFirst('#', '0xFF')));
    } catch (_) {
      return null;
    }
  }
}

/// Segmented progress bars at the top of the status viewer.
class _ProgressBars extends StatelessWidget {
  const _ProgressBars({
    required this.totalSegments,
    required this.currentIndex,
    required this.progressAnimation,
  });

  final int totalSegments;
  final int currentIndex;
  final Animation<double> progressAnimation;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.paddingSm,
          vertical: AppDimensions.paddingXs,
        ),
        child: Row(
          children: List.generate(totalSegments, (index) {
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 1.5),
                child: _SegmentProgressBar(
                  isCompleted: index < currentIndex,
                  isCurrent: index == currentIndex,
                  progress: index == currentIndex ? progressAnimation : null,
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}

/// A single progress bar segment.
class _SegmentProgressBar extends StatelessWidget {
  const _SegmentProgressBar({
    required this.isCompleted,
    required this.isCurrent,
    this.progress,
  });

  final bool isCompleted;
  final bool isCurrent;
  final Animation<double>? progress;

  @override
  Widget build(BuildContext context) {
    if (isCompleted) {
      return Container(
        height: 3,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(1.5),
        ),
      );
    }

    if (isCurrent && progress != null) {
      return AnimatedBuilder(
        animation: progress!,
        builder: (context, _) {
          return Stack(
            children: [
              // Background track
              Container(
                height: 3,
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(1.5),
                ),
              ),
              // Filled portion
              FractionallySizedBox(
                widthFactor: progress!.value.clamp(0.0, 1.0),
                child: Container(
                  height: 3,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(1.5),
                  ),
                ),
              ),
            ],
          );
        },
      );
    }

    // Future segment
    return Container(
      height: 3,
      decoration: BoxDecoration(
        color: Colors.white24,
        borderRadius: BorderRadius.circular(1.5),
      ),
    );
  }
}

/// Top bar with close button and user info.
class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.status,
    required this.onClose,
  });

  final Status status;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.paddingMd,
      ),
      child: Row(
        children: [
          // Close button
          GestureDetector(
            onTap: onClose,
            child: const Icon(
              Icons.close,
              color: Colors.white,
              size: 28,
            ),
          ),

          const SizedBox(width: AppDimensions.paddingSm),

          // Avatar
          ProfileAvatar(
            name: status.userName ?? 'User',
            imageUrl: status.userPhotoUrl,
            size: AvatarSize.sm,
          ),

          const SizedBox(width: AppDimensions.paddingSm),

          // Name and time
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  status.userName ?? 'User',
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  DateFormatter.formatRelativeTime(status.createdAt),
                  style: context.textTheme.bodySmall?.copyWith(
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),

          // More options
          IconButton(
            icon: const Icon(Icons.more_vert, color: Colors.white),
            onPressed: () {
              // TODO: More options
            },
          ),
        ],
      ),
    );
  }
}

/// Caption text at bottom of status.
class _CaptionText extends StatelessWidget {
  const _CaptionText({required this.caption});

  final String caption;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.paddingMd,
        vertical: AppDimensions.paddingSm,
      ),
      decoration: BoxDecoration(
        color: Colors.black38,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
      ),
      child: Text(
        caption,
        style: context.textTheme.bodyMedium?.copyWith(
          color: Colors.white,
        ),
        textAlign: TextAlign.center,
        maxLines: 3,
        overflow: TextOverflow.ellipsis,
      ),
    )
        .animate()
        .fadeIn(duration: AppAnimations.durationNormal)
        .slideY(
          begin: 0.2,
          end: 0,
          duration: AppAnimations.durationNormal,
        );
  }
}

/// Reply input that slides up on swipe gesture.
class _ReplyInput extends StatelessWidget {
  const _ReplyInput({
    required this.controller,
    required this.onSend,
    required this.onClose,
  });

  final TextEditingController controller;
  final VoidCallback onSend;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.paddingLg,
          vertical: AppDimensions.paddingSm,
        ),
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border(
            top: BorderSide(
              color: AppColors.outline.withValues(alpha: 0.3),
            ),
          ),
        ),
        child: Row(
          children: [
            // Close
            IconButton(
              icon: const Icon(Icons.keyboard_arrow_down),
              onPressed: onClose,
              color: AppColors.textSecondary,
            ),

            // Input field
            Expanded(
              child: TextField(
                controller: controller,
                autofocus: true,
                style: context.textTheme.bodyMedium?.copyWith(
                  color: AppColors.textPrimary,
                ),
                decoration: InputDecoration(
                  hintText: 'Reply...',
                  hintStyle: context.textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.paddingMd,
                    vertical: AppDimensions.paddingSm,
                  ),
                  filled: true,
                  fillColor: AppColors.surfaceVariant,
                ),
              ),
            ),

            const SizedBox(width: AppDimensions.paddingSm),

            // Send button
            GestureDetector(
              onTap: onSend,
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.send,
                  color: Colors.white,
                  size: 18,
                ),
              ),
            ),
          ],
        ),
      ),
    )
        .animate()
        .slideY(
          begin: 1,
          end: 0,
          duration: AppAnimations.durationNormal,
          curve: AppAnimations.defaultCurve,
        )
        .fadeIn(duration: AppAnimations.durationNormal);
  }
}
