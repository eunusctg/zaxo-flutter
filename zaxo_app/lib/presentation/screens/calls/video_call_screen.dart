import 'dart:math' as math;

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
import 'package:zaxo/data/models/call_model.dart';
import 'package:zaxo/domain/entities/call_types.dart';
import 'package:zaxo/presentation/blocs/call/call_bloc.dart';
import 'package:zaxo/presentation/blocs/call/call_event.dart';
import 'package:zaxo/presentation/blocs/call/call_state.dart';
import 'package:zaxo/presentation/widgets/profile_avatar.dart';

/// Video call layout with remote video, self-view PiP, controls overlay,
/// effects panel, and minimized PiP mode.
class VideoCallScreen extends StatefulWidget {
  const VideoCallScreen({super.key});

  @override
  State<VideoCallScreen> createState() => _VideoCallScreenState();
}

class _VideoCallScreenState extends State<VideoCallScreen>
    with TickerProviderStateMixin {
  // Self-view PiP state
  Offset _pipOffset = const Offset(16, 80);
  Size _pipSize = const Size(120, 170);
  bool _isPipSmall = true;
  bool _isVideoMuted = false;
  bool _isAudioMuted = false;
  bool _isFlashOn = false;
  bool _isScreenSharing = false;
  bool _isFrontCamera = true;
  bool _controlsVisible = true;
  bool _effectsPanelVisible = false;
  bool _isMinimized = false;

  // Network quality (0-4 bars)
  int _networkQuality = 3;

  late AnimationController _controlsTimer;

  @override
  void initState() {
    super.initState();
    _controlsTimer = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    );
    _startControlsAutoHide();
  }

  void _startControlsAutoHide() {
    Future.delayed(const Duration(seconds: 5), () {
      if (mounted && !_effectsPanelVisible) {
        setState(() => _controlsVisible = false);
      }
    });
  }

  void _showControls() {
    setState(() => _controlsVisible = true);
    _startControlsAutoHide();
  }

  void _togglePipSize() {
    setState(() {
      _isPipSmall = !_isPipSmall;
      _pipSize = _isPipSmall
          ? const Size(120, 170)
          : const Size(200, 280);
    });
  }

  @override
  void dispose() {
    _controlsTimer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isMinimized) {
      return _buildMinimizedPip();
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: BlocBuilder<CallBloc, CallState>(
        builder: (context, state) {
          return GestureDetector(
            onTap: _showControls,
            behavior: HitTestBehavior.opaque,
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Remote video (full screen)
                _buildRemoteVideo(state),

                // Self-view PiP (draggable)
                _buildSelfViewPip(),

                // Top bar with network indicator
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: _buildTopBar(state),
                ),

                // Controls overlay (auto-hide)
                if (_controlsVisible)
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: _buildControlsOverlay(state),
                  ),

                // Effects panel
                if (_effectsPanelVisible)
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: _buildEffectsPanel(),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// Remote video — full screen placeholder.
  Widget _buildRemoteVideo(CallState state) {
    return Container(
      color: AppColors.background,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ProfileAvatar(
              name: 'Contact',
              size: AvatarSize.xl,
            ),
            const SizedBox(height: AppDimensions.paddingLg),
            Text(
              'Contact Name',
              style: context.textTheme.headlineSmall?.copyWith(
                color: Colors.white,
              ),
            ),
            if (state is CallOngoing) ...[
              const SizedBox(height: AppDimensions.paddingXs),
              Text(
                DateFormatter.formatCallDuration(state.duration),
                style: context.textTheme.bodyLarge?.copyWith(
                  color: AppColors.textSecondary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// Self-view Picture-in-Picture draggable window.
  Widget _buildSelfViewPip() {
    return Positioned(
      left: _pipOffset.dx,
      top: _pipOffset.dy,
      child: GestureDetector(
        onPanUpdate: (details) {
          setState(() {
            _pipOffset = Offset(
              (_pipOffset.dx + details.delta.dx)
                  .clamp(0, context.screenWidth - _pipSize.width),
              (_pipOffset.dy + details.delta.dy)
                  .clamp(0, context.screenHeight - _pipSize.height),
            );
          });
        },
        onDoubleTap: _togglePipSize,
        onTap: () {
          // Tap to swap main/self view
        },
        child: AnimatedContainer(
          duration: AppAnimations.durationNormal,
          curve: AppAnimations.defaultCurve,
          width: _pipSize.width,
          height: _pipSize.height,
          decoration: BoxDecoration(
            color: AppColors.surfaceVariant,
            borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.2),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.3),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppDimensions.radiusLg - 1),
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Camera preview placeholder
                Container(
                  color: AppColors.surface,
                  child: Center(
                    child: _isVideoMuted
                        ? Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.videocam_off,
                                color: AppColors.textSecondary,
                                size: 24,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Camera off',
                                style: context.textTheme.labelSmall?.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          )
                        : const Icon(
                            Icons.person,
                            color: AppColors.textSecondary,
                            size: 40,
                          ),
                  ),
                ),
                // Swap icon overlay
                if (!_isVideoMuted)
                  Positioned(
                    right: 4,
                    bottom: 4,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Icon(
                        Icons.swap_horiz,
                        color: Colors.white70,
                        size: 14,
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

  /// Top bar with back button and network quality indicator.
  Widget _buildTopBar(CallState state) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.paddingMd,
          vertical: AppDimensions.paddingSm,
        ),
        child: Row(
          children: [
            // Minimize button
            GestureDetector(
              onTap: () => setState(() => _isMinimized = true),
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.black38,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                ),
                child: const Icon(
                  Icons.minimize,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),

            const Spacer(),

            // Network quality indicator
            _NetworkQualityIndicator(quality: _networkQuality),

            const SizedBox(width: AppDimensions.paddingSm),

            // Call duration
            if (state is CallOngoing)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.paddingSm,
                  vertical: AppDimensions.paddingXs,
                ),
                decoration: BoxDecoration(
                  color: Colors.black38,
                  borderRadius:
                      BorderRadius.circular(AppDimensions.radiusSm),
                ),
                child: Text(
                  DateFormatter.formatCallDuration(state.duration),
                  style: context.textTheme.labelSmall?.copyWith(
                    color: Colors.white,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// Controls overlay bar (auto-hide after 5s).
  Widget _buildControlsOverlay(CallState state) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.transparent,
            Colors.black.withValues(alpha: 0.7),
          ],
        ),
      ),
      padding: const EdgeInsets.only(
        left: AppDimensions.paddingLg,
        right: AppDimensions.paddingLg,
        bottom: AppDimensions.paddingXl,
        top: AppDimensions.paddingXxl,
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Main control buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _VideoControlButton(
                  icon: _isAudioMuted ? Icons.mic_off : Icons.mic,
                  label: _isAudioMuted ? 'Unmute' : 'Mute',
                  isActive: _isAudioMuted,
                  onTap: () => setState(() => _isAudioMuted = !_isAudioMuted),
                ),
                _VideoControlButton(
                  icon: _isVideoMuted ? Icons.videocam_off : Icons.videocam,
                  label: _isVideoMuted ? 'Video off' : 'Video',
                  isActive: _isVideoMuted,
                  onTap: () => setState(() => _isVideoMuted = !_isVideoMuted),
                ),
                _VideoControlButton(
                  icon: _isFrontCamera
                      ? Icons.camera_rear
                      : Icons.camera_front,
                  label: 'Flip',
                  isActive: false,
                  onTap: () =>
                      setState(() => _isFrontCamera = !_isFrontCamera),
                ),
                _VideoControlButton(
                  icon: _isFlashOn ? Icons.flash_on : Icons.flash_off,
                  label: 'Flash',
                  isActive: _isFlashOn,
                  activeColor: AppColors.warning,
                  onTap: () => setState(() => _isFlashOn = !_isFlashOn),
                ),
              ],
            ),

            const SizedBox(height: AppDimensions.paddingLg),

            // Secondary row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _VideoControlButton(
                  icon: Icons.screen_share,
                  label: 'Share',
                  isActive: _isScreenSharing,
                  onTap: () =>
                      setState(() => _isScreenSharing = !_isScreenSharing),
                ),
                _VideoControlButton(
                  icon: Icons.auto_awesome,
                  label: 'Effects',
                  isActive: _effectsPanelVisible,
                  activeColor: AppColors.tertiary,
                  onTap: () => setState(
                    () => _effectsPanelVisible = !_effectsPanelVisible,
                  ),
                ),
                // End call
                GestureDetector(
                  onTap: () {
                    if (state is CallOngoing) {
                      context.read<CallBloc>().add(
                            CallEnded(callId: state.callId),
                          );
                    }
                    context.pop();
                  },
                  child: Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFEF4444), Color(0xFFDC2626)],
                      ),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.error.withValues(alpha: 0.3),
                          blurRadius: 12,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.call_end,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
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

  /// Effects panel slides up from bottom.
  Widget _buildEffectsPanel() {
    final filters = [
      _FilterItem(name: 'None', color: Colors.transparent),
      _FilterItem(name: 'Warm', color: const Color(0xFFFFB347).withValues(alpha: 0.3)),
      _FilterItem(name: 'Cool', color: const Color(0xFF47B3FF).withValues(alpha: 0.3)),
      _FilterItem(name: 'Vintage', color: const Color(0xFFD4A574).withValues(alpha: 0.3)),
      _FilterItem(name: 'B&W', color: Colors.grey.withValues(alpha: 0.5)),
      _FilterItem(name: 'Neon', color: AppColors.tertiary.withValues(alpha: 0.3)),
      _FilterItem(name: 'Dreamy', color: AppColors.primary.withValues(alpha: 0.2)),
      _FilterItem(name: 'Sunset', color: const Color(0xFFFF6B6B).withValues(alpha: 0.3)),
    ];

    return Container(
      height: 160,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppDimensions.radiusXl),
        ),
      ),
      child: Column(
        children: [
          // Drag handle
          Center(
            child: Container(
              margin: const EdgeInsets.only(top: 8),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.outline,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.paddingLg,
              vertical: AppDimensions.paddingMd,
            ),
            child: Text(
              'Effects',
              style: context.textTheme.titleSmall?.copyWith(
                color: Colors.white,
              ),
            ),
          ),
          // Horizontal filter list
          Expanded(
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.paddingLg,
              ),
              itemCount: filters.length,
              separatorBuilder: (_, __) =>
                  const SizedBox(width: AppDimensions.paddingMd),
              itemBuilder: (context, index) {
                final filter = filters[index];
                return GestureDetector(
                  onTap: () {
                    // TODO: Apply filter
                  },
                  child: Column(
                    children: [
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          color: AppColors.surfaceVariant,
                          borderRadius: BorderRadius.circular(
                            AppDimensions.radiusMd,
                          ),
                          border: Border.all(
                            color: AppColors.outline.withValues(alpha: 0.3),
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(
                            AppDimensions.radiusMd,
                          ),
                          child: Container(
                            color: filter.color,
                            child: const Icon(
                              Icons.person,
                              color: AppColors.textSecondary,
                              size: 28,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        filter.name,
                        style: context.textTheme.labelSmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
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

  /// Minimized PiP floating window.
  Widget _buildMinimizedPip() {
    return Positioned(
      left: _pipOffset.dx,
      top: _pipOffset.dy,
      child: GestureDetector(
        onPanUpdate: (details) {
          setState(() {
            _pipOffset = Offset(
              (_pipOffset.dx + details.delta.dx)
                  .clamp(0, context.screenWidth - 160),
              (_pipOffset.dy + details.delta.dy)
                  .clamp(40, context.screenHeight - 120),
            );
          });
        },
        onTap: () => setState(() => _isMinimized = false),
        child: Container(
          width: 160,
          height: 110,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
            border: Border.all(
              color: AppColors.outline.withValues(alpha: 0.3),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.4),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Video placeholder
                Container(
                  color: AppColors.background,
                  child: const Center(
                    child: Icon(
                      Icons.person,
                      color: AppColors.textSecondary,
                      size: 32,
                    ),
                  ),
                ),
                // Expand button
                Positioned(
                  top: 4,
                  right: 4,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Icon(
                      Icons.open_in_full,
                      color: Colors.white,
                      size: 14,
                    ),
                  ),
                ),
                // End call button
                Positioned(
                  bottom: 4,
                  right: 4,
                  child: GestureDetector(
                    onTap: () => context.pop(),
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: const BoxDecoration(
                        color: AppColors.error,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.call_end,
                        color: Colors.white,
                        size: 14,
                      ),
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
}

/// Video control button.
class _VideoControlButton extends StatelessWidget {
  const _VideoControlButton({
    required this.icon,
    required this.label,
    required this.isActive,
    this.activeColor = AppColors.primary,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool isActive;
  final Color activeColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: isActive
                  ? activeColor.withValues(alpha: 0.25)
                  : Colors.white.withValues(alpha: 0.1),
              shape: BoxShape.circle,
              border: isActive
                  ? Border.all(color: activeColor.withValues(alpha: 0.5))
                  : null,
            ),
            child: Icon(
              icon,
              color: isActive ? activeColor : Colors.white70,
              size: AppDimensions.iconLg,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: context.textTheme.labelSmall?.copyWith(
              color: isActive ? activeColor : Colors.white70,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}

/// Network quality indicator showing signal bars.
class _NetworkQualityIndicator extends StatelessWidget {
  const _NetworkQualityIndicator({required this.quality});

  /// Quality level 0-4.
  final int quality;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.paddingSm,
        vertical: AppDimensions.paddingXs,
      ),
      decoration: BoxDecoration(
        color: Colors.black38,
        borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Signal bars
          ...List.generate(4, (index) {
            final isFilled = index < quality;
            final height = 6.0 + index * 3.0;
            return Container(
              width: 3,
              height: height,
              margin: const EdgeInsets.symmetric(horizontal: 1),
              decoration: BoxDecoration(
                color: isFilled
                    ? (quality >= 3
                        ? AppColors.success
                        : quality >= 2
                            ? AppColors.warning
                            : AppColors.error)
                    : Colors.white24,
                borderRadius: BorderRadius.circular(1),
              ),
            );
          }),
          const SizedBox(width: 4),
          Text(
            _qualityLabel,
            style: context.textTheme.labelSmall?.copyWith(
              color: _qualityColor,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  String get _qualityLabel {
    switch (quality) {
      case 4:
        return 'Excellent';
      case 3:
        return 'Good';
      case 2:
        return 'Fair';
      case 1:
        return 'Poor';
      default:
        return 'No signal';
    }
  }

  Color get _qualityColor {
    switch (quality) {
      case 4:
      case 3:
        return AppColors.success;
      case 2:
        return AppColors.warning;
      default:
        return AppColors.error;
    }
  }
}

/// Data class for filter items in the effects panel.
class _FilterItem {
  const _FilterItem({required this.name, required this.color});

  final String name;
  final Color color;
}
