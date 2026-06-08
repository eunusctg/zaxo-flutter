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
import 'package:zaxo/domain/entities/user.dart';
import 'package:zaxo/presentation/blocs/call/call_bloc.dart';
import 'package:zaxo/presentation/blocs/call/call_event.dart';
import 'package:zaxo/presentation/blocs/call/call_state.dart';
import 'package:zaxo/presentation/widgets/profile_avatar.dart';
import 'package:zaxo/presentation/widgets/voice_waveform.dart';

/// Full-screen audio call UI with outgoing, incoming, and active call states.
class AudioCallScreen extends StatefulWidget {
  const AudioCallScreen({super.key});

  @override
  State<AudioCallScreen> createState() => _AudioCallScreenState();
}

class _AudioCallScreenState extends State<AudioCallScreen>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _ringController;
  late AnimationController _breathingController;
  late AnimationController _waveformController;

  bool _controlsVisible = true;
  bool _isMuted = false;
  bool _isSpeaker = false;
  bool _isOnHold = false;

  // Simulated waveform data
  final List<double> _amplitudes = List.generate(40, (i) {
    final random = math.Random(i);
    return 0.3 + random.nextDouble() * 0.7;
  });

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _ringController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat();

    _breathingController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    )..repeat(reverse: true);

    _waveformController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    );

    // Auto-hide controls after 5 seconds
    _startControlsAutoHide();
  }

  void _startControlsAutoHide() {
    Future.delayed(const Duration(seconds: 5), () {
      if (mounted) {
        setState(() => _controlsVisible = false);
      }
    });
  }

  void _showControls() {
    setState(() => _controlsVisible = true);
    _startControlsAutoHide();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _ringController.dispose();
    _breathingController.dispose();
    _waveformController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocBuilder<CallBloc, CallState>(
        builder: (context, state) {
          return GestureDetector(
            onTap: _showControls,
            behavior: HitTestBehavior.opaque,
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Background gradient mesh
                _buildGradientBackground(state),

                // Content based on call state
                if (state is CallOutgoing)
                  _OutgoingCallView(
                    pulseController: _pulseController,
                    ringController: _ringController,
                    state: state,
                  )
                else if (state is CallIncoming)
                  _IncomingCallView(
                    ringController: _ringController,
                    state: state,
                  )
                else if (state is CallOngoing)
                  _ActiveCallView(
                    breathingController: _breathingController,
                    state: state,
                    controlsVisible: _controlsVisible,
                    isMuted: _isMuted,
                    isSpeaker: _isSpeaker,
                    isOnHold: _isOnHold,
                    amplitudes: _amplitudes,
                    onToggleMute: () => setState(() => _isMuted = !_isMuted),
                    onToggleSpeaker: () =>
                        setState(() => _isSpeaker = !_isSpeaker),
                    onToggleHold: () => setState(() => _isOnHold = !_isOnHold),
                  )
                else
                  _buildIdleState(),
              ],
            ),
          );
        },
      ),
    );
  }

  /// Animated gradient mesh background that reacts to voice amplitude.
  Widget _buildGradientBackground(CallState state) {
    final isActive = state is CallOngoing;
    return AnimatedContainer(
      duration: AppAnimations.durationSlow,
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: Alignment.center,
          radius: isActive ? 0.9 : 0.7,
          colors: [
            AppColors.primaryDark.withValues(alpha: 0.6),
            AppColors.background,
            AppColors.background,
          ],
          stops: const [0.0, 0.5, 1.0],
        ),
      ),
    );
  }

  Widget _buildIdleState() {
    return const Center(
      child: CircularProgressIndicator.adaptive(),
    );
  }
}

// ── Outgoing Call View ─────────────────────────────────────

class _OutgoingCallView extends StatelessWidget {
  const _OutgoingCallView({
    required this.pulseController,
    required this.ringController,
    required this.state,
  });

  final AnimationController pulseController;
  final AnimationController ringController;
  final CallOutgoing state;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          const SizedBox(height: 60),
          // Large avatar with pulsing scale and concentric rings
          SizedBox(
            width: 180,
            height: 180,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Concentric rings expanding from avatar
                ...List.generate(3, (index) {
                  return AnimatedBuilder(
                    animation: ringController,
                    builder: (context, _) {
                      final progress =
                          (ringController.value + index * 0.33) % 1.0;
                      final scale = 1.0 + progress * 0.8;
                      final opacity = 1.0 - progress;
                      return Transform.scale(
                        scale: scale,
                        child: Opacity(
                          opacity: opacity * 0.2,
                          child: Container(
                            width: 140,
                            height: 140,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.primary,
                                width: 2,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  );
                }),

                // Avatar with pulsing scale
                AnimatedBuilder(
                  animation: pulseController,
                  builder: (context, _) {
                    final scaleValue =
                        1.0 + pulseController.value * 0.05; // 1.0→1.05→1.0
                    return Transform.scale(
                      scale: scaleValue,
                      child: ProfileAvatar(
                        name: state.receiver.name,
                        imageUrl: state.receiver.avatarUrl,
                        size: AvatarSize.xl,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: AppDimensions.paddingXl),

          // Name
          Text(
            state.receiver.name,
            style: context.textTheme.headlineSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: AppDimensions.paddingSm),

          // "Calling..." text
          _CallingDotsText(),

          const Spacer(),

          // Cancel button (red gradient)
          Padding(
            padding: const EdgeInsets.only(
              bottom: AppDimensions.paddingXxl * 2,
            ),
            child: GestureDetector(
              onTap: () {
                // TODO: Cancel call
                context.pop();
              },
              child: Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFEF4444), Color(0xFFDC2626)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.error.withValues(alpha: 0.4),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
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
          ),
        ],
      ),
    );
  }
}

/// "Calling..." text with animated dots.
class _CallingDotsText extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Calling',
          style: context.textTheme.bodyLarge?.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        _dot(0),
        _dot(1),
        _dot(2),
      ],
    );
  }

  Widget _dot(int index) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 1),
      child: '.'
          .animate(onPlay: (c) => c.repeat())
          .fadeIn(
            duration: 400.ms,
            delay: Duration(milliseconds: index * 300),
          )
          .then()
          .fadeOut(duration: 400.ms),
    );
  }
}

// ── Incoming Call View ──────────────────────────────────────

class _IncomingCallView extends StatelessWidget {
  const _IncomingCallView({
    required this.ringController,
    required this.state,
  });

  final AnimationController ringController;
  final CallIncoming state;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          const SizedBox(height: 80),
          // Full-screen avatar with ring animation
          SizedBox(
            width: 160,
            height: 160,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Expanding rings
                ...List.generate(2, (index) {
                  return AnimatedBuilder(
                    animation: ringController,
                    builder: (context, _) {
                      final progress =
                          (ringController.value + index * 0.5) % 1.0;
                      final scale = 1.0 + progress * 0.6;
                      final opacity = 1.0 - progress;
                      return Transform.scale(
                        scale: scale,
                        child: Opacity(
                          opacity: opacity * 0.15,
                          child: Container(
                            width: 160,
                            height: 160,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.primaryLight,
                                width: 2,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  );
                }),
                ProfileAvatar(
                  name: state.caller.name,
                  imageUrl: state.caller.avatarUrl,
                  size: AvatarSize.xl,
                ),
              ],
            ),
          ),

          const SizedBox(height: AppDimensions.paddingXl),

          Text(
            state.caller.name,
            style: context.textTheme.headlineSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppDimensions.paddingXs),
          Text(
            state.type == CallType.video
                ? 'Video call'
                : 'Audio call',
            style: context.textTheme.bodyLarge?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),

          const Spacer(),

          // Decline with message quick replies
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.paddingXl,
            ),
            child: Column(
              children: [
                Text(
                  'Decline with message',
                  style: context.textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: AppDimensions.paddingSm),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _QuickReplyChip(
                        text: "I'll call you back",
                        onTap: () {
                          // TODO: Decline with message
                        },
                      ),
                      const SizedBox(width: AppDimensions.paddingSm),
                      _QuickReplyChip(
                        text: "Can't talk right now",
                        onTap: () {
                          // TODO: Decline with message
                        },
                      ),
                      const SizedBox(width: AppDimensions.paddingSm),
                      _QuickReplyChip(
                        text: 'In a meeting',
                        onTap: () {
                          // TODO: Decline with message
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppDimensions.paddingXl),

          // Slide to answer / decline
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.paddingXl,
            ),
            child: _SlideToAnswer(
              onAnswer: () {
                // TODO: Accept call
              },
              onDecline: () {
                // TODO: Reject call
                context.pop();
              },
            ),
          ),

          const SizedBox(height: AppDimensions.paddingXxl),
        ],
      ),
    );
  }
}

/// Quick reply chip for declining with a message.
class _QuickReplyChip extends StatelessWidget {
  const _QuickReplyChip({required this.text, this.onTap});

  final String text;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.paddingMd,
          vertical: AppDimensions.paddingXs,
        ),
        decoration: BoxDecoration(
          color: AppColors.surfaceVariant.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(AppDimensions.radiusXxl),
          border: Border.all(
            color: AppColors.outline.withValues(alpha: 0.3),
          ),
        ),
        child: Text(
          text,
          style: context.textTheme.bodySmall?.copyWith(
            color: AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}

/// Slide-to-answer / decline widget.
class _SlideToAnswer extends StatefulWidget {
  const _SlideToAnswer({required this.onAnswer, required this.onDecline});

  final VoidCallback onAnswer;
  final VoidCallback onDecline;

  @override
  State<_SlideToAnswer> createState() => _SlideToAnswerState();
}

class _SlideToAnswerState extends State<_SlideToAnswer> {
  double _declineDragX = 0;
  double _answerDragX = 0;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Decline button
        GestureDetector(
          onHorizontalDragUpdate: (details) {
            setState(() {
              _declineDragX += details.delta.dx;
              if (_declineDragX > 60) {
                widget.onDecline();
              }
            });
          },
          onHorizontalDragEnd: (_) {
            setState(() => _declineDragX = 0);
          },
          child: AnimatedContainer(
            duration: AppAnimations.durationFast,
            transform: Matrix4.translationValues(
              _declineDragX.clamp(0, 60).toDouble(),
              0,
              0,
            ),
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
        ),

        // Swipe hint text
        Text(
          'Slide to answer',
          style: context.textTheme.bodySmall?.copyWith(
            color: AppColors.textSecondary,
          ),
        ),

        // Answer button
        GestureDetector(
          onHorizontalDragUpdate: (details) {
            setState(() {
              _answerDragX += details.delta.dx;
              if (_answerDragX < -60) {
                widget.onAnswer();
              }
            });
          },
          onHorizontalDragEnd: (_) {
            setState(() => _answerDragX = 0);
          },
          child: AnimatedContainer(
            duration: AppAnimations.durationFast,
            transform: Matrix4.translationValues(
              _answerDragX.clamp(-60, 0).toDouble(),
              0,
              0,
            ),
            child: Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.secondary, AppColors.secondaryLight],
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.secondary.withValues(alpha: 0.3),
                    blurRadius: 12,
                  ),
                ],
              ),
              child: const Icon(
                Icons.call,
                color: Colors.white,
                size: 28,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ── Active Call View ────────────────────────────────────────

class _ActiveCallView extends StatelessWidget {
  const _ActiveCallView({
    required this.breathingController,
    required this.state,
    required this.controlsVisible,
    required this.isMuted,
    required this.isSpeaker,
    required this.isOnHold,
    required this.amplitudes,
    required this.onToggleMute,
    required this.onToggleSpeaker,
    required this.onToggleHold,
  });

  final AnimationController breathingController;
  final CallOngoing state;
  final bool controlsVisible;
  final bool isMuted;
  final bool isSpeaker;
  final bool isOnHold;
  final List<double> amplitudes;
  final VoidCallback onToggleMute;
  final VoidCallback onToggleSpeaker;
  final VoidCallback onToggleHold;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          const SizedBox(height: 60),

          // Avatar with breathing animation
          AnimatedBuilder(
            animation: breathingController,
            builder: (context, _) {
              final scale = 1.0 + breathingController.value * 0.03;
              return Transform.scale(
                scale: scale,
                child: ProfileAvatar(
                  name: 'Contact',
                  size: AvatarSize.xl,
                ),
              );
            },
          ),

          const SizedBox(height: AppDimensions.paddingXl),

          // Contact name
          Text(
            'Contact Name',
            style: context.textTheme.headlineSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: AppDimensions.paddingXs),

          // Call duration timer
          Text(
            DateFormatter.formatCallDuration(state.duration),
            style: context.textTheme.bodyLarge?.copyWith(
              color: AppColors.textSecondary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),

          if (isOnHold) ...[
            const SizedBox(height: AppDimensions.paddingXs),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.paddingMd,
                vertical: AppDimensions.paddingXs,
              ),
              decoration: BoxDecoration(
                color: AppColors.warning.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(AppDimensions.radiusXxl),
              ),
              child: Text(
                'ON HOLD',
                style: context.textTheme.labelSmall?.copyWith(
                  color: AppColors.warning,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],

          const Spacer(),

          // Voice waveform visualization
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.paddingXl,
            ),
            child: VoiceWaveform(
              barCount: 40,
              maxBarHeight: 36,
              isPlaying: true,
              progress: 0.6,
              amplitudeData: amplitudes,
              showControls: false,
              showProgressSlider: false,
            ),
          ),

          const Spacer(),

          // Controls bar
          AnimatedOpacity(
            opacity: controlsVisible ? 1.0 : 0.0,
            duration: AppAnimations.durationNormal,
            child: AnimatedSlide(
              offset: controlsVisible ? Offset.zero : const Offset(0, 0.3),
              duration: AppAnimations.durationNormal,
              child: _CallControlsBar(
                isMuted: isMuted,
                isSpeaker: isSpeaker,
                isOnHold: isOnHold,
                onToggleMute: onToggleMute,
                onToggleSpeaker: onToggleSpeaker,
                onToggleHold: onToggleHold,
                onEndCall: () {
                  context.read<CallBloc>().add(
                        CallEnded(callId: state.callId),
                      );
                  context.pop();
                },
                onAddCall: () {
                  // TODO: Add call
                },
              ),
            ),
          ),

          const SizedBox(height: AppDimensions.paddingXxl),
        ],
      ),
    );
  }
}

/// Controls bar for active call.
class _CallControlsBar extends StatelessWidget {
  const _CallControlsBar({
    required this.isMuted,
    required this.isSpeaker,
    required this.isOnHold,
    required this.onToggleMute,
    required this.onToggleSpeaker,
    required this.onToggleHold,
    required this.onEndCall,
    required this.onAddCall,
  });

  final bool isMuted;
  final bool isSpeaker;
  final bool isOnHold;
  final VoidCallback onToggleMute;
  final VoidCallback onToggleSpeaker;
  final VoidCallback onToggleHold;
  final VoidCallback onEndCall;
  final VoidCallback onAddCall;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.paddingLg,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _ControlButton(
            icon: isMuted ? Icons.mic_off : Icons.mic,
            label: isMuted ? 'Unmute' : 'Mute',
            isActive: isMuted,
            activeColor: AppColors.primary,
            onTap: onToggleMute,
          ),
          _ControlButton(
            icon: isSpeaker ? Icons.volume_up : Icons.volume_up_outlined,
            label: 'Speaker',
            isActive: isSpeaker,
            activeColor: AppColors.secondary,
            onTap: onToggleSpeaker,
          ),
          _ControlButton(
            icon: isOnHold ? Icons.pause_circle : Icons.pause_circle_outline,
            label: 'Hold',
            isActive: isOnHold,
            activeColor: AppColors.warning,
            onTap: onToggleHold,
          ),
          _ControlButton(
            icon: Icons.add_call,
            label: 'Add',
            isActive: false,
            onTap: onAddCall,
          ),
          // End call button
          GestureDetector(
            onTap: onEndCall,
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
    );
  }
}

/// Individual control button with active state.
class _ControlButton extends StatelessWidget {
  const _ControlButton({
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
                  ? activeColor.withValues(alpha: 0.2)
                  : AppColors.surfaceVariant.withValues(alpha: 0.3),
              shape: BoxShape.circle,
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
              color: isActive ? activeColor : AppColors.textSecondary,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}
