import 'dart:math';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';

import 'package:zaxo/core/constants/app_colors.dart';
import 'package:zaxo/core/constants/app_dimensions.dart';
import 'package:zaxo/core/constants/app_animations.dart';
import 'package:zaxo/core/theme/app_theme.dart';

/// ────────────────────────────────────────────────────────────────
///  OnboardingScreen — 3-page onboarding with PageView
/// ────────────────────────────────────────────────────────────────
///
///  Page 1: "Free Messaging Forever"  — Floating chat bubbles
///  Page 2: "Crystal Clear Calls"     — Rotating phone illustration
///  Page 3: "Your Privacy Matters"    — Lock with encryption visual
///
///  Navigation: Next / Skip / Get Started
///  After completion → /auth

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with TickerProviderStateMixin {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  late final AnimationController _pageIllustrationController;

  @override
  void initState() {
    super.initState();
    _pageIllustrationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _pageIllustrationController.repeat(reverse: true);
  }

  @override
  void dispose() {
    _pageController.dispose();
    _pageIllustrationController.dispose();
    super.dispose();
  }

  void _goToNext() {
    if (_currentPage < 2) {
      _pageController.nextPage(
        duration: AppAnimations.durationSlow,
        curve: AppAnimations.defaultCurve,
      );
    } else {
      context.go('/auth');
    }
  }

  void _skip() {
    context.go('/auth');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.background, AppColors.surface],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // ── Skip button ──────────────────────────────
              Align(
                alignment: Alignment.topRight,
                child: Padding(
                  padding: const EdgeInsets.only(
                    top: AppDimensions.paddingLg,
                    right: AppDimensions.paddingLg,
                  ),
                  child: AnimatedOpacity(
                    opacity: _currentPage < 2 ? 1.0 : 0.0,
                    duration: AppAnimations.durationNormal,
                    child: TextButton(
                      onPressed: _currentPage < 2 ? _skip : null,
                      child: const Text(
                        'Skip',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.w500,
                          fontSize: 15,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // ── Page content ─────────────────────────────
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  physics: const BouncingScrollPhysics(),
                  onPageChanged: (index) {
                    setState(() => _currentPage = index);
                  },
                  itemCount: 3,
                  itemBuilder: (context, index) {
                    return _OnboardingPage(
                      pageIndex: index,
                      animationController: _pageIllustrationController,
                    );
                  },
                ),
              ),

              // ── Page indicator ───────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: AppDimensions.paddingLg,
                ),
                child: _MorphingPageIndicator(
                  count: 3,
                  currentIndex: _currentPage,
                ),
              ),

              // ── Navigation button ────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppDimensions.paddingXl,
                  0,
                  AppDimensions.paddingXl,
                  AppDimensions.paddingXxl,
                ),
                child: _NavigationButton(
                  isLastPage: _currentPage == 2,
                  onPressed: _goToNext,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════
//  Onboarding Page Content
// ══════════════════════════════════════════════════════════════════

class _OnboardingPage extends StatelessWidget {
  const _OnboardingPage({
    required this.pageIndex,
    required this.animationController,
  });

  final int pageIndex;
  final AnimationController animationController;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.paddingXl,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // ── Illustration area ────────────────────────────
          Expanded(
            flex: 3,
            child: _buildIllustration(),
          ),

          const SizedBox(height: 32),

          // ── Title ────────────────────────────────────────
          Text(
            _titles[pageIndex],
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'Outfit',
              fontWeight: FontWeight.w700,
              fontSize: 28,
              color: AppColors.textPrimary,
              height: 1.2,
            ),
          ).animate().fadeIn(
                duration: 500.ms,
                delay: 200.ms,
              ).slideY(
                begin: 0.15,
                end: 0,
                duration: 500.ms,
                delay: 200.ms,
                curve: Curves.easeOutCubic,
              ),

          const SizedBox(height: 16),

          // ── Description ──────────────────────────────────
          Text(
            _descriptions[pageIndex],
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontWeight: FontWeight.w400,
              fontSize: 15,
              color: AppColors.textSecondary,
              height: 1.5,
            ),
          ).animate().fadeIn(
                duration: 500.ms,
                delay: 400.ms,
              ),

          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildIllustration() {
    switch (pageIndex) {
      case 0:
        return _ChatBubblesIllustration(controller: animationController);
      case 1:
        return _PhoneCallIllustration(controller: animationController);
      case 2:
        return _PrivacyLockIllustration(controller: animationController);
      default:
        return const SizedBox.shrink();
    }
  }
}

// ── Page data ──────────────────────────────────────────────────

const List<String> _titles = [
  'Free Messaging Forever',
  'Crystal Clear Calls',
  'Your Privacy Matters',
];

const List<String> _descriptions = [
  'Send unlimited messages to anyone, anywhere in the world. No fees, no limits, just pure connection.',
  'Experience HD voice and video calls that feel like you\'re in the same room. Crystal clear, always.',
  'End-to-end encryption keeps your conversations private. What you share stays between you and your contacts.',
];

// ══════════════════════════════════════════════════════════════════
//  Page 1: Chat Bubbles Illustration (floating bubbles)
// ══════════════════════════════════════════════════════════════════

class _ChatBubblesIllustration extends StatelessWidget {
  const _ChatBubblesIllustration({required this.controller});

  final AnimationController controller;

  @override
  Widget build(BuildContext context) {
    final floatAnim = Tween<double>(begin: -8, end: 8).animate(
      CurvedAnimation(parent: controller, curve: Curves.easeInOut),
    );

    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        return Stack(
          alignment: Alignment.center,
          children: [
            // Background glow
            Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.primary.withValues(alpha: 0.15),
                    AppColors.primary.withValues(alpha: 0),
                  ],
                ),
              ),
            ),

            // Chat bubbles
            _chatBubble(
              top: 80 + floatAnim.value * 0.5,
              left: 40,
              text: 'Hey! 👋',
              isSent: true,
              delay: 0,
            ),
            _chatBubble(
              top: 150 + floatAnim.value * -0.7,
              right: 30,
              text: 'How are you?',
              isSent: false,
              delay: 100,
            ),
            _chatBubble(
              top: 230 + floatAnim.value * 0.4,
              left: 60,
              text: 'Great! 😊',
              isSent: true,
              delay: 200,
            ),
            _chatBubble(
              top: 290 + floatAnim.value * -0.6,
              right: 50,
              text: 'Let\'s catch up!',
              isSent: false,
              delay: 300,
            ),
          ],
        );
      },
    );
  }

  Widget _chatBubble({
    required double top,
    double? left,
    double? right,
    required String text,
    required bool isSent,
    required int delay,
  }) {
    return Positioned(
      top: top,
      left: left,
      right: right,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 10,
        ),
        decoration: BoxDecoration(
          gradient: isSent
              ? AppColors.chatBubbleSent
              : AppColors.chatBubbleReceived,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(isSent ? 16 : 4),
            bottomRight: Radius.circular(isSent ? 4 : 16),
          ),
        ),
        child: Text(
          text,
          style: const TextStyle(
            fontFamily: 'Inter',
            fontWeight: FontWeight.w400,
            fontSize: 14,
            color: AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════
//  Page 2: Phone Call Illustration (rotating 3D effect)
// ══════════════════════════════════════════════════════════════════

class _PhoneCallIllustration extends StatelessWidget {
  const _PhoneCallIllustration({required this.controller});

  final AnimationController controller;

  @override
  Widget build(BuildContext context) {
    final rotateY = Tween<double>(begin: -0.1, end: 0.1).animate(
      CurvedAnimation(parent: controller, curve: Curves.easeInOut),
    );
    final pulseScale = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: controller, curve: Curves.easeInOut),
    );

    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        return Stack(
          alignment: Alignment.center,
          children: [
            // Sound wave rings
            for (int i = 0; i < 3; i++)
              _SoundWaveRing(
                index: i,
                progress: controller.value,
              ),

            // Phone device with 3D rotation
            Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.001) // perspective
                ..rotateY(rotateY.value),
              child: Transform.scale(
                scale: pulseScale.value,
                child: Container(
                  width: 160,
                  height: 260,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.surfaceVariant, AppColors.surface],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(
                      color: AppColors.outline.withValues(alpha: 0.5),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.2),
                        blurRadius: 30,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Caller avatar
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: AppColors.primaryGradient,
                        ),
                        child: const Icon(
                          Icons.person,
                          color: Colors.white,
                          size: 32,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Sarah',
                                        style: TextStyle(
                      fontFamily: 'Outfit',
                      fontWeight: FontWeight.w600,
                      fontSize: 18,
                      color: AppColors.textPrimary,
                    ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Calling...',
                                        style: TextStyle(
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w400,
                      fontSize: 13,
                      color: AppColors.secondary,
                    ),
                      ),
                      const SizedBox(height: 24),
                      // Call action buttons
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _CallActionButton(
                            icon: Icons.call_end,
                            color: AppColors.error,
                          ),
                          const SizedBox(width: 32),
                          _CallActionButton(
                            icon: Icons.call,
                            color: AppColors.secondary,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _SoundWaveRing extends StatelessWidget {
  const _SoundWaveRing({
    required this.index,
    required this.progress,
  });

  final int index;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final baseRadius = 100.0 + index * 40;
    final pulse = sin(progress * pi * 2 + index * 1.2) * 0.5 + 0.5;
    final radius = baseRadius + pulse * 20;
    final opacity = 0.15 * (1 - index * 0.04);

    return Container(
      width: radius * 2,
      height: radius * 2,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: AppColors.secondary.withValues(alpha: opacity),
          width: 1.5,
        ),
      ),
    );
  }
}

class _CallActionButton extends StatelessWidget {
  const _CallActionButton({
    required this.icon,
    required this.color,
  });

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withValues(alpha: 0.15),
      ),
      child: Icon(icon, color: color, size: 22),
    );
  }
}

// ══════════════════════════════════════════════════════════════════
//  Page 3: Privacy Lock Illustration
// ══════════════════════════════════════════════════════════════════

class _PrivacyLockIllustration extends StatelessWidget {
  const _PrivacyLockIllustration({required this.controller});

  final AnimationController controller;

  @override
  Widget build(BuildContext context) {
    final lockScale = Tween<double>(begin: 1.0, end: 1.06).animate(
      CurvedAnimation(parent: controller, curve: Curves.easeInOut),
    );
    final encProgress = controller.value;

    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        return Stack(
          alignment: Alignment.center,
          children: [
            // Encryption ring (rotating dashes)
            CustomPaint(
              painter: _EncryptionRingPainter(progress: encProgress),
              size: const Size(240, 240),
            ),

            // Glow
            Container(
              width: 160,
              height: 160,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.secondary.withValues(alpha: 0.12),
                    AppColors.secondary.withValues(alpha: 0),
                  ],
                ),
              ),
            ),

            // Lock icon
            Transform.scale(
              scale: lockScale.value,
              child: Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.surfaceVariant,
                  border: Border.all(
                    color: AppColors.secondary.withValues(alpha: 0.3),
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.secondary.withValues(alpha: 0.2),
                      blurRadius: 20,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.lock_outline,
                  color: AppColors.secondary,
                  size: 44,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _EncryptionRingPainter extends CustomPainter {
  _EncryptionRingPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 10;
    const dashCount = 24;
    final rotationOffset = progress * pi * 2;

    for (int i = 0; i < dashCount; i++) {
      final angle = (i / dashCount) * pi * 2 + rotationOffset;
      final opacity = 0.15 + 0.3 * sin(angle + progress * pi * 4).abs();

      final paint = Paint()
        ..color = AppColors.secondary.withValues(alpha: opacity)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round;

      final startAngle = angle - 0.06;
      final sweepAngle = 0.12;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _EncryptionRingPainter oldDelegate) =>
      progress != oldDelegate.progress;
}

// ══════════════════════════════════════════════════════════════════
//  Morphing Page Indicator (dots → line)
// ══════════════════════════════════════════════════════════════════

class _MorphingPageIndicator extends StatelessWidget {
  const _MorphingPageIndicator({
    required this.count,
    required this.currentIndex,
  });

  final int count;
  final int currentIndex;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (index) {
        final isActive = index == currentIndex;
        return AnimatedContainer(
          duration: AppAnimations.durationNormal,
          curve: AppAnimations.defaultCurve,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: isActive ? 32 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: isActive
                ? AppColors.primary
                : AppColors.outline.withValues(alpha: 0.4),
            borderRadius: BorderRadius.circular(4),
          ),
        );
      }),
    );
  }
}

// ══════════════════════════════════════════════════════════════════
//  Navigation Button (Next / Get Started)
// ══════════════════════════════════════════════════════════════════

class _NavigationButton extends StatelessWidget {
  const _NavigationButton({
    required this.isLastPage,
    required this.onPressed,
  });

  final bool isLastPage;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: AppDimensions.buttonHeightLg,
      child: AnimatedSwitcher(
        duration: AppAnimations.durationNormal,
        child: isLastPage
            ? _GradientButton(
                key: const ValueKey('get_started'),
                label: 'Get Started',
                onPressed: onPressed,
              )
            : _GradientButton(
                key: const ValueKey('next'),
                label: 'Next',
                icon: Icons.arrow_forward,
                onPressed: onPressed,
              ),
      ),
    );
  }
}

class _GradientButton extends StatelessWidget {
  const _GradientButton({
    super.key,
    required this.label,
    this.icon,
    required this.onPressed,
  });

  final String label;
  final IconData? icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.3),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
          child: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                    color: Colors.white,
                  ),
                ),
                if (icon != null) ...[
                  const SizedBox(width: 8),
                  Icon(icon, color: Colors.white, size: 20),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
