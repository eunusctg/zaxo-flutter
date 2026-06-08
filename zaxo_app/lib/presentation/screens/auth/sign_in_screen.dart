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
///  SignInScreen — Beautiful sign-in with glassmorphism
/// ────────────────────────────────────────────────────────────────
///
///  Features:
///   • Full-screen animated gradient + 6 floating orbs
///   • Glassmorphism card (frosted glass, slides up with spring)
///   • Neumorphic input fields with floating labels
///   • Email validation, password visibility toggle + strength
///   • Gradient Sign In button (purple → pink)
///   • Sign In with Google (outlined white)
///   • Forgot Password link
///   • Toggle to Sign Up with smooth crossfade
///   • Loading morphs button → circular progress
///   • Error state shows shake animation

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen>
    with TickerProviderStateMixin {
  // ── Form ───────────────────────────────────────────────────
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _obscurePassword = true;
  bool _isLoading = false;
  String? _errorMessage;
  double _shakeOffset = 0;

  // ── Floating orbs ──────────────────────────────────────────
  late final AnimationController _orbController;
  final List<_FloatingOrb> _orbs = [];

  // ── Card entrance ──────────────────────────────────────────
  late final AnimationController _cardEntranceController;
  late final Animation<double> _cardSlideAnimation;
  late final Animation<double> _cardFadeAnimation;

  @override
  void initState() {
    super.initState();

    // ── Orb controller ───────────────────────────────────────
    _orbController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();

    // Generate 6 floating orbs
    final rng = Random(123);
    for (int i = 0; i < 6; i++) {
      _orbs.add(_FloatingOrb(
        xFactor: 0.1 + rng.nextDouble() * 0.8,
        yFactor: 0.1 + rng.nextDouble() * 0.8,
        radius: 40 + rng.nextDouble() * 80,
        speedX: (rng.nextDouble() - 0.5) * 0.02,
        speedY: (rng.nextDouble() - 0.5) * 0.02,
        color: [
          AppColors.primary,
          AppColors.tertiary,
          AppColors.primaryDark,
          AppColors.secondary,
          AppColors.primaryLight,
          AppColors.tertiary,
        ][i],
        alpha: 0.06 + rng.nextDouble() * 0.08,
      ));
    }

    // ── Card entrance controller ─────────────────────────────
    _cardEntranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _cardSlideAnimation = Tween<double>(begin: 60, end: 0).animate(
      CurvedAnimation(
        parent: _cardEntranceController,
        curve: AppAnimations.spring,
      ),
    );

    _cardFadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _cardEntranceController,
        curve: Curves.easeOut,
      ),
    );

    _cardEntranceController.forward();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _orbController.dispose();
    _cardEntranceController.dispose();
    super.dispose();
  }

  // ── Helpers ────────────────────────────────────────────────

  void _togglePasswordVisibility() {
    setState(() => _obscurePassword = !_obscurePassword);
  }

  String? _validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email is required';
    }
    final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!emailRegex.hasMatch(value.trim())) {
      return 'Enter a valid email address';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }

  _PasswordStrength _getPasswordStrength(String password) {
    if (password.isEmpty) return _PasswordStrength.none;
    if (password.length < 6) return _PasswordStrength.weak;
    bool hasUppercase = password.contains(RegExp(r'[A-Z]'));
    bool hasDigits = password.contains(RegExp(r'\d'));
    bool hasSpecial = password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'));
    int score = [hasUppercase, hasDigits, hasSpecial].where((b) => b).length;
    if (score >= 2 && password.length >= 8) return _PasswordStrength.strong;
    if (score >= 1) return _PasswordStrength.medium;
    return _PasswordStrength.weak;
  }

  void _onSignIn() {
    if (!_formKey.currentState!.validate()) {
      _triggerShake();
      return;
    }

    context.read<AuthBloc>().add(
          AuthSignInRequested(
            email: _emailController.text.trim(),
            password: _passwordController.text,
          ),
        );
  }

  void _onGoogleSignIn() {
    context.read<AuthBloc>().add(const AuthGoogleSignInRequested());
  }

  void _triggerShake() {
    const steps = [0, -10, 10, -8, 8, -4, 4, 0];
    int stepIndex = 0;

    Future.doWhile(() async {
      await Future<void>.delayed(const Duration(milliseconds: 40));
      if (!mounted) return false;
      setState(() {
        _shakeOffset = steps[stepIndex].toDouble();
      });
      stepIndex++;
      return stepIndex < steps.length;
    });
  }

  void _navigateToSignUp() {
    context.go('/auth?tab=signup');
  }

  // ── Build ──────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthLoading) {
          setState(() {
            _isLoading = true;
            _errorMessage = null;
          });
        } else if (state is AuthAuthenticated) {
          setState(() => _isLoading = false);
          context.go('/home');
        } else if (state is AuthError) {
          setState(() {
            _isLoading = false;
            _errorMessage = state.message;
          });
          _triggerShake();
        } else {
          setState(() => _isLoading = false);
        }
      },
      child: Scaffold(
        body: Stack(
          fit: StackFit.expand,
          children: [
            // ── Layer 1: Animated gradient + floating orbs ───
            _AnimatedGradientBackground(
              orbController: _orbController,
              orbs: _orbs,
            ),

            // ── Layer 2: Glassmorphism card ─────────────────
            SafeArea(
              child: Center(
                child: AnimatedBuilder(
                  animation: _cardEntranceController,
                  builder: (context, _) {
                    return Transform.translate(
                      offset: Offset(0, _cardSlideAnimation.value),
                      child: Opacity(
                        opacity: _cardFadeAnimation.value,
                        child: _buildGlassCard(),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGlassCard() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(
        horizontal: AppDimensions.paddingLg,
      ),
      padding: const EdgeInsets.all(AppDimensions.paddingXl),
      decoration: AppTheme.glassDecoration(
        context,
        opacity: 0.08,
        radius: AppDimensions.radiusXl,
        blurSigma: 25,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── Title ────────────────────────────────────────
            const Text(
              'Welcome Back',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Outfit',
                fontWeight: FontWeight.w700,
                fontSize: 28,
                color: AppColors.textPrimary,
              ),
            ).animate().fadeIn(duration: 400.ms, delay: 300.ms),

            const SizedBox(height: 4),

            const Text(
              'Sign in to continue',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Inter',
                fontWeight: FontWeight.w400,
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ).animate().fadeIn(duration: 400.ms, delay: 400.ms),

            const SizedBox(height: 32),

            // ── Error banner ─────────────────────────────────
            if (_errorMessage != null)
              Transform.translate(
                offset: Offset(_shakeOffset, 0),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: AppColors.error.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(
                      AppDimensions.radiusMd,
                    ),
                    border: Border.all(
                      color: AppColors.error.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.error_outline,
                        color: AppColors.error,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _errorMessage!,
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontWeight: FontWeight.w400,
                            fontSize: 13,
                            color: AppColors.error,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            // ── Email field ──────────────────────────────────
            _NeumorphicTextField(
              controller: _emailController,
              label: 'Email',
              hint: 'you@example.com',
              keyboardType: TextInputType.emailAddress,
              prefixIcon: Icons.email_outlined,
              validator: _validateEmail,
              enabled: !_isLoading,
            ),

            const SizedBox(height: 16),

            // ── Password field ───────────────────────────────
            _NeumorphicTextField(
              controller: _passwordController,
              label: 'Password',
              hint: 'Enter your password',
              obscureText: _obscurePassword,
              prefixIcon: Icons.lock_outline,
              suffixIcon: IconButton(
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  color: AppColors.textSecondary,
                  size: 20,
                ),
                onPressed: _togglePasswordVisibility,
              ),
              validator: _validatePassword,
              enabled: !_isLoading,
              strengthIndicator: true,
              getStrength: _getPasswordStrength,
            ),

            const SizedBox(height: 8),

            // ── Forgot Password ──────────────────────────────
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: _isLoading ? null : () {
                  // TODO: Navigate to forgot password
                },
                child: const Text(
                  'Forgot Password?',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w500,
                    fontSize: 13,
                    color: AppColors.primaryLight,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 8),

            // ── Sign In button ───────────────────────────────
            _GradientSignInButton(
              isLoading: _isLoading,
              onPressed: _isLoading ? null : _onSignIn,
            ),

            const SizedBox(height: 16),

            // ── Divider ─────────────────────────────────────
            Row(
              children: [
                Expanded(
                  child: Container(
                    height: 1,
                    color: AppColors.outline.withValues(alpha: 0.3),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    'OR',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w500,
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                Expanded(
                  child: Container(
                    height: 1,
                    color: AppColors.outline.withValues(alpha: 0.3),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // ── Google Sign In ───────────────────────────────
            _GoogleSignInButton(
              isLoading: _isLoading,
              onPressed: _isLoading ? null : _onGoogleSignIn,
            ),

            const SizedBox(height: 24),

            // ── Toggle to Sign Up ────────────────────────────
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  "Don't have an account? ",
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w400,
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
                GestureDetector(
                  onTap: _isLoading ? null : _navigateToSignUp,
                  child: const Text(
                    'Sign Up',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: AppColors.primaryLight,
                    ),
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
//  Animated Gradient Background with Floating Orbs
// ══════════════════════════════════════════════════════════════════

class _FloatingOrb {
  _FloatingOrb({
    required this.xFactor,
    required this.yFactor,
    required this.radius,
    required this.speedX,
    required this.speedY,
    required this.color,
    required this.alpha,
  });

  double xFactor;
  double yFactor;
  final double radius;
  final double speedX;
  final double speedY;
  final Color color;
  final double alpha;
}

class _AnimatedGradientBackground extends StatelessWidget {
  const _AnimatedGradientBackground({
    required this.orbController,
    required this.orbs,
  });

  final AnimationController orbController;
  final List<_FloatingOrb> orbs;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: orbController,
      builder: (context, _) {
        return CustomPaint(
          painter: _GradientOrbsPainter(
            progress: orbController.value,
            orbs: orbs,
          ),
          size: Size.infinite,
        );
      },
    );
  }
}

class _GradientOrbsPainter extends CustomPainter {
  _GradientOrbsPainter({
    required this.progress,
    required this.orbs,
  });

  final double progress;
  final List<_FloatingOrb> orbs;

  @override
  void paint(Canvas canvas, Size size) {
    // Base gradient
    final basePaint = Paint()
      ..shader = const LinearGradient(
        colors: [AppColors.background, Color(0xFF1A0A2E)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, basePaint);

    // Floating orbs with smooth random motion
    for (final orb in orbs) {
      final xOffset = sin(progress * pi * 2 * 2 + orb.speedX * 100) * 0.05;
      final yOffset = cos(progress * pi * 2 * 2 + orb.speedY * 100) * 0.05;
      final cx = size.width * (orb.xFactor + xOffset);
      final cy = size.height * (orb.yFactor + yOffset);

      final paint = Paint()
        ..shader = RadialGradient(
          colors: [
            orb.color.withValues(alpha: orb.alpha),
            orb.color.withValues(alpha: 0),
          ],
        ).createShader(
          Rect.fromCircle(center: Offset(cx, cy), radius: orb.radius),
        );

      canvas.drawCircle(Offset(cx, cy), orb.radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _GradientOrbsPainter oldDelegate) => true;
}

// ══════════════════════════════════════════════════════════════════
//  Neumorphic Text Field with Floating Label
// ══════════════════════════════════════════════════════════════════

enum _PasswordStrength { none, weak, medium, strong }

class _NeumorphicTextField extends StatelessWidget {
  const _NeumorphicTextField({
    required this.controller,
    required this.label,
    required this.hint,
    this.keyboardType = TextInputType.text,
    this.obscureText = false,
    this.prefixIcon,
    this.suffixIcon,
    this.validator,
    this.enabled = true,
    this.strengthIndicator = false,
    this.getStrength,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final TextInputType keyboardType;
  final bool obscureText;
  final IconData? prefixIcon;
  final Widget? suffixIcon;
  final FormFieldValidator<String>? validator;
  final bool enabled;
  final bool strengthIndicator;
  final _PasswordStrength Function(String)? getStrength;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Label ──────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.only(bottom: 6, left: 4),
          child: Text(
            label,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontWeight: FontWeight.w500,
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
        ),

        // ── Input field ────────────────────────────────────
        Container(
          decoration: AppTheme.neumorphismDecoration(
            radius: AppDimensions.radiusMd,
            distance: 3,
            blur: 6,
          ),
          child: TextFormField(
            controller: controller,
            keyboardType: keyboardType,
            obscureText: obscureText,
            validator: validator,
            enabled: enabled,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontWeight: FontWeight.w400,
              fontSize: 15,
              color: AppColors.textPrimary,
            ),
            decoration: InputDecoration(
              hintText: hint,
              prefixIcon: prefixIcon != null
                  ? Icon(prefixIcon, color: AppColors.textSecondary, size: 20)
                  : null,
              suffixIcon: suffixIcon,
            ),
          ),
        ),

        // ── Password strength indicator ───────────────────
        if (strengthIndicator && getStrength != null)
          _PasswordStrengthBar(
            strength: getStrength!(controller.text),
          ),
      ],
    );
  }
}

// ══════════════════════════════════════════════════════════════════
//  Password Strength Indicator Bar
// ══════════════════════════════════════════════════════════════════

class _PasswordStrengthBar extends StatelessWidget {
  const _PasswordStrengthBar({required this.strength});

  final _PasswordStrength strength;

  Color get _color {
    switch (strength) {
      case _PasswordStrength.none:
        return Colors.transparent;
      case _PasswordStrength.weak:
        return AppColors.error;
      case _PasswordStrength.medium:
        return AppColors.warning;
      case _PasswordStrength.strong:
        return AppColors.success;
    }
  }

  double get _width {
    switch (strength) {
      case _PasswordStrength.none:
        return 0;
      case _PasswordStrength.weak:
        return 0.33;
      case _PasswordStrength.medium:
        return 0.66;
      case _PasswordStrength.strong:
        return 1.0;
    }
  }

  String get _label {
    switch (strength) {
      case _PasswordStrength.none:
        return '';
      case _PasswordStrength.weak:
        return 'Weak';
      case _PasswordStrength.medium:
        return 'Medium';
      case _PasswordStrength.strong:
        return 'Strong';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              return ClipRRect(
                borderRadius: BorderRadius.circular(2),
                child: Stack(
                  children: [
                    // Background track
                    Container(
                      height: 3,
                      width: double.infinity,
                      color: AppColors.outline.withValues(alpha: 0.2),
                    ),
                    // Filled portion
                    AnimatedContainer(
                      duration: AppAnimations.durationNormal,
                      height: 3,
                      width: constraints.maxWidth * _width,
                      decoration: BoxDecoration(
                        color: _color,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          if (_label.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                _label,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w500,
                  fontSize: 11,
                  color: _color,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════
//  Gradient Sign In Button (purple → pink)
// ══════════════════════════════════════════════════════════════════

class _GradientSignInButton extends StatefulWidget {
  const _GradientSignInButton({
    required this.isLoading,
    required this.onPressed,
  });

  final bool isLoading;
  final VoidCallback? onPressed;

  @override
  State<_GradientSignInButton> createState() => _GradientSignInButtonState();
}

class _GradientSignInButtonState extends State<_GradientSignInButton> {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: AppDimensions.buttonHeightLg,
      child: DecoratedBox(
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
            onTap: widget.onPressed,
            borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
            child: Center(
              child: AnimatedSwitcher(
                duration: AppAnimations.durationNormal,
                child: widget.isLoading
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        ),
                      )
                    : const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Sign In',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(width: 8),
                          Icon(
                            Icons.arrow_forward,
                            color: Colors.white,
                            size: 18,
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════
//  Google Sign In Button (outlined white)
// ══════════════════════════════════════════════════════════════════

class _GoogleSignInButton extends StatelessWidget {
  const _GoogleSignInButton({
    required this.isLoading,
    required this.onPressed,
  });

  final bool isLoading;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: AppDimensions.buttonHeightLg,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.25),
          ),
          color: Colors.white.withValues(alpha: 0.05),
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
          child: InkWell(
            onTap: onPressed,
            borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
            child: Center(
              child: AnimatedSwitcher(
                duration: AppAnimations.durationNormal,
                child: isLoading
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            AppColors.textSecondary,
                          ),
                        ),
                      )
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Google "G" icon
                          Container(
                            width: 20,
                            height: 20,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                            ),
                            child: const Text(
                              'G',
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontWeight: FontWeight.w700,
                                fontSize: 16,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Text(
                            'Sign In with Google',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontWeight: FontWeight.w500,
                              fontSize: 15,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
