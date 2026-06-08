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
///  SignUpScreen — Sign-up with animated gradient background
/// ────────────────────────────────────────────────────────────────
///
///  Features:
///   • Same animated gradient background as Sign In
///   • Name, Email, Password, Confirm Password fields
///   • Password strength indicator (colored bar)
///   • Terms of service checkbox
///   • "Create Account" gradient button
///   • "Sign Up with Google" button
///   • Toggle to Sign In
///   • Loading state morphs button → circular progress
///   • Error state shows shake animation

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen>
    with TickerProviderStateMixin {
  // ── Form ───────────────────────────────────────────────────
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isLoading = false;
  bool _acceptTerms = false;
  String? _errorMessage;
  double _shakeOffset = 0;

  // ── Floating orbs ──────────────────────────────────────────
  late final AnimationController _orbController;
  final List<_SignUpOrb> _orbs = [];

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
    final rng = Random(456);
    for (int i = 0; i < 6; i++) {
      _orbs.add(_SignUpOrb(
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
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _orbController.dispose();
    _cardEntranceController.dispose();
    super.dispose();
  }

  // ── Helpers ────────────────────────────────────────────────

  String? _validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Name is required';
    }
    if (value.trim().length < 2) {
      return 'Name must be at least 2 characters';
    }
    return null;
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

  String? _validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password';
    }
    if (value != _passwordController.text) {
      return 'Passwords do not match';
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

  void _onSignUp() {
    if (!_formKey.currentState!.validate()) {
      _triggerShake();
      return;
    }

    if (!_acceptTerms) {
      setState(() {
        _errorMessage = 'Please accept the Terms of Service';
      });
      _triggerShake();
      return;
    }

    context.read<AuthBloc>().add(
          AuthSignUpRequested(
            name: _nameController.text.trim(),
            email: _emailController.text.trim(),
            password: _passwordController.text,
          ),
        );
  }

  void _onGoogleSignUp() {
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

  void _navigateToSignIn() {
    context.go('/auth');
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
            _SignUpAnimatedBackground(
              orbController: _orbController,
              orbs: _orbs,
            ),

            // ── Layer 2: Glassmorphism card ─────────────────
            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    vertical: AppDimensions.paddingLg,
                  ),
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
              'Create Account',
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
              'Sign up to get started',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Inter',
                fontWeight: FontWeight.w400,
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ).animate().fadeIn(duration: 400.ms, delay: 400.ms),

            const SizedBox(height: 28),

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

            // ── Name field ───────────────────────────────────
            _SignUpNeumorphicField(
              controller: _nameController,
              label: 'Full Name',
              hint: 'John Doe',
              prefixIcon: Icons.person_outline,
              validator: _validateName,
              enabled: !_isLoading,
            ),

            const SizedBox(height: 16),

            // ── Email field ──────────────────────────────────
            _SignUpNeumorphicField(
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
            _SignUpNeumorphicField(
              controller: _passwordController,
              label: 'Password',
              hint: 'At least 6 characters',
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
                onPressed: () {
                  setState(() => _obscurePassword = !_obscurePassword);
                },
              ),
              validator: _validatePassword,
              enabled: !_isLoading,
              strengthIndicator: true,
              getStrength: _getPasswordStrength,
            ),

            const SizedBox(height: 16),

            // ── Confirm Password field ───────────────────────
            _SignUpNeumorphicField(
              controller: _confirmPasswordController,
              label: 'Confirm Password',
              hint: 'Re-enter your password',
              obscureText: _obscureConfirmPassword,
              prefixIcon: Icons.lock_outline,
              suffixIcon: IconButton(
                icon: Icon(
                  _obscureConfirmPassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  color: AppColors.textSecondary,
                  size: 20,
                ),
                onPressed: () {
                  setState(() =>
                      _obscureConfirmPassword = !_obscureConfirmPassword);
                },
              ),
              validator: _validateConfirmPassword,
              enabled: !_isLoading,
            ),

            const SizedBox(height: 20),

            // ── Terms of Service checkbox ────────────────────
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 24,
                  height: 24,
                  child: Checkbox(
                    value: _acceptTerms,
                    onChanged: _isLoading
                        ? null
                        : (value) {
                            setState(() => _acceptTerms = value ?? false);
                          },
                    activeColor: AppColors.primary,
                    checkColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4),
                    ),
                    side: BorderSide(
                      color: AppColors.outline.withValues(alpha: 0.5),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      setState(() => _acceptTerms = !_acceptTerms);
                    },
                    child: RichText(
                      text: const TextSpan(
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.w400,
                          fontSize: 13,
                          color: AppColors.textSecondary,
                          height: 1.4,
                        ),
                        children: [
                          TextSpan(text: 'I agree to the '),
                          TextSpan(
                            text: 'Terms of Service',
                            style: TextStyle(
                              color: AppColors.primaryLight,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          TextSpan(text: ' and '),
                          TextSpan(
                            text: 'Privacy Policy',
                            style: TextStyle(
                              color: AppColors.primaryLight,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // ── Create Account button ────────────────────────
            _CreateAccountButton(
              isLoading: _isLoading,
              onPressed: _isLoading ? null : _onSignUp,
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

            // ── Google Sign Up ───────────────────────────────
            _GoogleSignUpButton(
              isLoading: _isLoading,
              onPressed: _isLoading ? null : _onGoogleSignUp,
            ),

            const SizedBox(height: 24),

            // ── Toggle to Sign In ────────────────────────────
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'Already have an account? ',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w400,
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
                GestureDetector(
                  onTap: _isLoading ? null : _navigateToSignIn,
                  child: const Text(
                    'Sign In',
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
//  Animated Gradient Background (reused pattern)
// ══════════════════════════════════════════════════════════════════

class _SignUpOrb {
  _SignUpOrb({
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

class _SignUpAnimatedBackground extends StatelessWidget {
  const _SignUpAnimatedBackground({
    required this.orbController,
    required this.orbs,
  });

  final AnimationController orbController;
  final List<_SignUpOrb> orbs;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: orbController,
      builder: (context, _) {
        return CustomPaint(
          painter: _SignUpGradientPainter(
            progress: orbController.value,
            orbs: orbs,
          ),
          size: Size.infinite,
        );
      },
    );
  }
}

class _SignUpGradientPainter extends CustomPainter {
  _SignUpGradientPainter({
    required this.progress,
    required this.orbs,
  });

  final double progress;
  final List<_SignUpOrb> orbs;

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

    // Floating orbs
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
  bool shouldRepaint(covariant _SignUpGradientPainter oldDelegate) => true;
}

// ══════════════════════════════════════════════════════════════════
//  Neumorphic Text Field for Sign Up
// ══════════════════════════════════════════════════════════════════

enum _PasswordStrength { none, weak, medium, strong }

class _SignUpNeumorphicField extends StatelessWidget {
  const _SignUpNeumorphicField({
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
          _SignUpStrengthBar(
            strength: getStrength!(controller.text),
          ),
      ],
    );
  }
}

// ══════════════════════════════════════════════════════════════════
//  Password Strength Bar for Sign Up
// ══════════════════════════════════════════════════════════════════

class _SignUpStrengthBar extends StatelessWidget {
  const _SignUpStrengthBar({required this.strength});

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

  double get _fraction {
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
                      width: constraints.maxWidth * _fraction,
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
//  Create Account Gradient Button
// ══════════════════════════════════════════════════════════════════

class _CreateAccountButton extends StatefulWidget {
  const _CreateAccountButton({
    required this.isLoading,
    required this.onPressed,
  });

  final bool isLoading;
  final VoidCallback? onPressed;

  @override
  State<_CreateAccountButton> createState() => _CreateAccountButtonState();
}

class _CreateAccountButtonState extends State<_CreateAccountButton> {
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
                          Icon(
                            Icons.person_add,
                            color: Colors.white,
                            size: 18,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Create Account',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                              color: Colors.white,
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

// ══════════════════════════════════════════════════════════════════
//  Google Sign Up Button (outlined white)
// ══════════════════════════════════════════════════════════════════

class _GoogleSignUpButton extends StatelessWidget {
  const _GoogleSignUpButton({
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
                            'Sign Up with Google',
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
