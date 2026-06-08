import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';

import 'package:zaxo/core/constants/app_colors.dart';
import 'package:zaxo/core/constants/app_dimensions.dart';
import 'package:zaxo/core/constants/app_animations.dart';
import 'package:zaxo/core/theme/app_theme.dart';
import 'package:zaxo/core/extensions/context_extensions.dart';
import 'package:zaxo/presentation/blocs/auth/auth_bloc.dart';
import 'package:zaxo/presentation/blocs/auth/auth_event.dart';
import 'package:zaxo/presentation/blocs/auth/auth_state.dart';

/// ────────────────────────────────────────────────────────────────
///  SplashScreen — Stunning animated entry point (2.5 s)
/// ────────────────────────────────────────────────────────────────
///
/// Sequence:
///  0.0 s – Gradient mesh background fades in
///  0.2 s – "Z" logo springs from 0 → 1.2 → 1.0
///  0.4 s – 3 glow-ring pulses expand outward (0.6 → 0 opacity)
///  0.5 s – 50-particle burst (CustomPainter)
///  0.7 s – "Zaxo" text fades in + slides up (staggered 200 ms)
///  1.1 s – Tagline typewriter: "Message & Call Freely"
///  1.8 s – Shimmer loading line sweeps across bottom
///  2.5 s – Navigate to /onboarding (or /home if authenticated)

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  // ── Controllers ─────────────────────────────────────────────
  late final AnimationController _logoController;
  late final AnimationController _glowController;
  late final AnimationController _particleController;
  late final AnimationController _shimmerController;

  // ── Logo spring animation ──────────────────────────────────
  late final Animation<double> _logoScale;

  // ── Typewriter state ───────────────────────────────────────
  final String _fullTagline = 'Message & Call Freely';
  String _displayedTagline = '';
  int _taglineIndex = 0;

  // ── Particles ──────────────────────────────────────────────
  final List<_Particle> _particles = [];

  // ── Gradient mesh offset (subtle movement) ─────────────────
  double _meshOffset = 0;

  @override
  void initState() {
    super.initState();

    // ── Logo controller (spring: 0 → 1.2 → 1.0) ────────────
    _logoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _logoScale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 0, end: 1.2)
            .chain(CurveTween(curve: Curves.easeOutCubic)),
        weight: 55,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.2, end: 1.0)
            .chain(CurveTween(curve: Curves.elasticOut)),
        weight: 45,
      ),
    ]).animate(_logoController);

    // ── Glow pulse controller (3 waves) ─────────────────────
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );

    // ── Particle burst controller ───────────────────────────
    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    // ── Shimmer sweep controller ────────────────────────────
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    // Generate 50 particles with random velocities
    final rng = Random(42);
    for (int i = 0; i < 50; i++) {
      _particles.add(_Particle(
        angle: rng.nextDouble() * 2 * pi,
        speed: 40 + rng.nextDouble() * 120,
        size: 1.5 + rng.nextDouble() * 3,
        color: _randomParticleColor(rng),
      ));
    }

    // ── Start the choreography ──────────────────────────────
    _startAnimation();
  }

  Color _randomParticleColor(Random rng) {
    const colors = [
      AppColors.primary,
      AppColors.primaryLight,
      AppColors.tertiary,
      AppColors.secondary,
      Colors.white,
    ];
    return colors[rng.nextInt(colors.length)];
  }

  Future<void> _startAnimation() async {
    // 0 ms – background is already visible via initState build
    await Future<void>.delayed(const Duration(milliseconds: 200));

    if (!mounted) return;
    _logoController.forward();
    _glowController.forward();

    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (!mounted) return;
    _particleController.forward();

    // Animate gradient mesh
    _animateMesh();

    // Staggered text after logo
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;

    // Typewriter
    _startTypewriter();

    // Shimmer
    await Future<void>.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;
    _shimmerController.repeat();

    // Navigate after 2.5 s total
    await Future<void>.delayed(const Duration(milliseconds: 2500));
    if (!mounted) return;
    _navigate();
  }

  void _animateMesh() {
    // Subtle oscillating gradient mesh offset
    Future.doWhile(() async {
      await Future<void>.delayed(const Duration(milliseconds: 16));
      if (!mounted) return false;
      setState(() {
        _meshOffset += 0.003;
      });
      return true;
    });
  }

  void _startTypewriter() {
    Future.doWhile(() async {
      await Future<void>.delayed(const Duration(milliseconds: 60));
      if (!mounted || _taglineIndex >= _fullTagline.length) return false;
      setState(() {
        _taglineIndex++;
        _displayedTagline = _fullTagline.substring(0, _taglineIndex);
      });
      return true;
    });
  }

  void _navigate() {
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      context.go('/home');
    } else {
      context.go('/onboarding');
    }
  }

  @override
  void dispose() {
    _logoController.dispose();
    _glowController.dispose();
    _particleController.dispose();
    _shimmerController.dispose();
    super.dispose();
  }

  // ── Build ──────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        // If auth state resolves during splash, navigate accordingly
        if (state is AuthAuthenticated) {
          context.go('/home');
        }
      },
      child: Scaffold(
        body: Stack(
          fit: StackFit.expand,
          children: [
            // ── Layer 1: Gradient mesh background ────────────
            _GradientMeshBackground(offset: _meshOffset),

            // ── Layer 2: Glow rings ─────────────────────────
            _GlowRingsAnimation(controller: _glowController),

            // ── Layer 3: Particle burst ─────────────────────
            AnimatedBuilder(
              animation: _particleController,
              builder: (context, _) {
                return CustomPaint(
                  painter: _ParticleBurstPainter(
                    progress: _particleController.value,
                    particles: _particles,
                  ),
                  size: Size.infinite,
                );
              },
            ),

            // ── Layer 4: Center content ─────────────────────
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(flex: 3),

                // ── "Z" Logo ────────────────────────────────
                AnimatedBuilder(
                  animation: _logoScale,
                  builder: (context, child) {
                    return Transform.scale(
                      scale: _logoScale.value,
                      child: child,
                    );
                  },
                  child: Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      borderRadius: BorderRadius.circular(
                        AppDimensions.radiusXl,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.4),
                          blurRadius: 30,
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                    child: const Center(
                      child: Text(
                        'Z',
                        style: TextStyle(
                          fontFamily: 'Outfit',
                          fontWeight: FontWeight.w700,
                          fontSize: 56,
                          color: Colors.white,
                          height: 1.0,
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // ── "Zaxo" text (fade + slide-up) ───────────
                _AnimatedLabel(
                  text: 'Zaxo',
                  style: const TextStyle(
                    fontFamily: 'Outfit',
                    fontWeight: FontWeight.w700,
                    fontSize: 40,
                    color: AppColors.textPrimary,
                    letterSpacing: -0.5,
                  ),
                ).animate().fadeIn(
                      duration: 600.ms,
                      delay: 700.ms,
                    ).slideY(
                      begin: 0.3,
                      end: 0,
                      duration: 600.ms,
                      delay: 700.ms,
                      curve: AppAnimations.spring,
                    ),

                const SizedBox(height: 12),

                // ── Tagline typewriter ──────────────────────
                Text(
                  _displayedTagline,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w400,
                    fontSize: 16,
                    color: AppColors.textSecondary,
                    letterSpacing: 0.5,
                  ),
                ),

                const Spacer(flex: 2),

                // ── Shimmer loading line ────────────────────
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 80,
                    vertical: 40,
                  ),
                  child: AnimatedBuilder(
                    animation: _shimmerController,
                    builder: (context, _) {
                      return CustomPaint(
                        painter: _ShimmerLinePainter(
                          progress: _shimmerController.value,
                        ),
                        size: const Size(double.infinity, 3),
                      );
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════
//  Gradient Mesh Background
// ══════════════════════════════════════════════════════════════════

class _GradientMeshBackground extends StatelessWidget {
  const _GradientMeshBackground({required this.offset});

  final double offset;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _GradientMeshPainter(offset: offset),
      size: Size.infinite,
    );
  }
}

class _GradientMeshPainter extends CustomPainter {
  _GradientMeshPainter({required this.offset});

  final double offset;

  @override
  void paint(Canvas canvas, Size size) {
    // Deep navy base
    final basePaint = Paint()..color = const Color(0xFF0F0F1A);
    canvas.drawRect(Offset.zero & size, basePaint);

    // Floating gradient orbs (mesh effect)
    final orbs = [
      _orb(size, 0.3 + offset * 0.2, 0.25, AppColors.primary, 0.12),
      _orb(size, 0.7 - offset * 0.1, 0.6, AppColors.tertiary, 0.08),
      _orb(size, 0.5 + offset * 0.15, 0.8, AppColors.primaryDark, 0.10),
      _orb(size, 0.15 + offset * 0.05, 0.7, AppColors.secondary, 0.06),
    ];

    for (final orb in orbs) {
      canvas.drawCircle(orb.center, orb.radius, orb.paint);
    }
  }

  _OrbData _orb(
    Size size,
    double xFactor,
    double yFactor,
    Color color,
    double alpha,
  ) {
    final center = Offset(size.width * xFactor, size.height * yFactor);
    final radius = size.width * 0.45;
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [
          color.withValues(alpha: alpha),
          color.withValues(alpha: 0),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    return _OrbData(center: center, radius: radius, paint: paint);
  }

  @override
  bool shouldRepaint(covariant _GradientMeshPainter oldDelegate) =>
      offset != oldDelegate.offset;
}

class _OrbData {
  const _OrbData({
    required this.center,
    required this.radius,
    required this.paint,
  });

  final Offset center;
  final double radius;
  final Paint paint;
}

// ══════════════════════════════════════════════════════════════════
//  Glow Ring Animation (3 expanding waves)
// ══════════════════════════════════════════════════════════════════

class _GlowRingsAnimation extends StatelessWidget {
  const _GlowRingsAnimation({required this.controller});

  final AnimationController controller;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        return CustomPaint(
          painter: _GlowRingsPainter(progress: controller.value),
          size: Size.infinite,
        );
      },
    );
  }
}

class _GlowRingsPainter extends CustomPainter {
  _GlowRingsPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2 - 30);
    const waveCount = 3;
    const waveDuration = 1.0 / waveCount;

    for (int i = 0; i < waveCount; i++) {
      final waveStart = i * waveDuration;
      final waveProgress = ((progress - waveStart) / waveDuration).clamp(0, 1);

      if (waveProgress <= 0) continue;

      final radius = 50.0 + waveProgress * 200;
      final opacity = 0.6 * (1 - waveProgress);

      final paint = Paint()
        ..color = AppColors.primaryLight.withValues(alpha: opacity)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2 * (1 - waveProgress);

      canvas.drawCircle(center, radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _GlowRingsPainter oldDelegate) =>
      progress != oldDelegate.progress;
}

// ══════════════════════════════════════════════════════════════════
//  Particle Burst (50 particles with random velocities)
// ══════════════════════════════════════════════════════════════════

class _Particle {
  const _Particle({
    required this.angle,
    required this.speed,
    required this.size,
    required this.color,
  });

  final double angle;
  final double speed;
  final double size;
  final Color color;
}

class _ParticleBurstPainter extends CustomPainter {
  _ParticleBurstPainter({
    required this.progress,
    required this.particles,
  });

  final double progress;
  final List<_Particle> particles;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2 - 30);

    for (final p in particles) {
      final distance = p.speed * progress;
      final dx = center.dx + cos(p.angle) * distance;
      final dy = center.dy + sin(p.angle) * distance;
      final opacity = (1 - progress).clamp(0, 1);

      final paint = Paint()
        ..color = p.color.withValues(alpha: opacity)
        ..style = PaintingStyle.fill;

      canvas.drawCircle(Offset(dx, dy), p.size * (1 - progress * 0.5), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _ParticleBurstPainter oldDelegate) =>
      progress != oldDelegate.progress;
}

// ══════════════════════════════════════════════════════════════════
//  Shimmer Loading Line
// ══════════════════════════════════════════════════════════════════

class _ShimmerLinePainter extends CustomPainter {
  _ShimmerLinePainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    // Base line
    final basePaint = Paint()
      ..color = AppColors.outline.withValues(alpha: 0.3)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 2;
    canvas.drawLine(
      Offset.zero,
      Offset(size.width, 0),
      basePaint,
    );

    // Shimmer sweep
    final sweepWidth = size.width * 0.3;
    final sweepX = -sweepWidth + progress * (size.width + sweepWidth);

    final shimmerPaint = Paint()
      ..shader = LinearGradient(
        colors: [
          AppColors.primary.withValues(alpha: 0),
          AppColors.primary.withValues(alpha: 0.6),
          AppColors.primaryLight.withValues(alpha: 0.8),
          AppColors.primary.withValues(alpha: 0.6),
          AppColors.primary.withValues(alpha: 0),
        ],
        stops: const [0, 0.3, 0.5, 0.7, 1],
      ).createShader(
        Rect.fromLTWH(sweepX, -2, sweepWidth, 4),
      )
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    canvas.drawLine(
      Offset(sweepX, 0),
      Offset(sweepX + sweepWidth, 0),
      shimmerPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _ShimmerLinePainter oldDelegate) =>
      progress != oldDelegate.progress;
}

// ══════════════════════════════════════════════════════════════════
//  Simple animated label (used for "Zaxo" text)
// ══════════════════════════════════════════════════════════════════

class _AnimatedLabel extends StatelessWidget {
  const _AnimatedLabel({
    required this.text,
    required this.style,
  });

  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return Text(text, style: style);
  }
}

// ══════════════════════════════════════════════════════════════════
//  AnimatedBuilder shorthand (Flutter's AnimatedBuilder)
// ══════════════════════════════════════════════════════════════════
// Note: Using Flutter's built-in AnimatedBuilder directly.
