import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';

import 'package:zaxo/core/constants/app_colors.dart';
import 'package:zaxo/core/constants/app_dimensions.dart';
import 'package:zaxo/core/constants/app_animations.dart';
import 'package:zaxo/core/theme/app_theme.dart';
import 'package:zaxo/core/extensions/context_extensions.dart';
import 'package:zaxo/presentation/widgets/profile_avatar.dart';

/// Profile editing screen with gradient header, info cards,
/// animated stats, QR code, and action buttons.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with TickerProviderStateMixin {
  late AnimationController _statsController;
  late AnimationController _tiltController;

  // 3D tilt effect state
  double _tiltX = 0;
  double _tiltY = 0;

  // Stats values
  final int _messagesSent = 12458;
  final int _callsMade = 342;
  final int _mediaShared = 1893;

  // Editing state
  final TextEditingController _nameController =
      TextEditingController(text: 'Your Name');
  final TextEditingController _bioController =
      TextEditingController(text: 'Hey there! I am using Zaxo');
  final TextEditingController _usernameController =
      TextEditingController(text: '@yourname');

  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _statsController = AnimationController(
      vsync: this,
      duration: AppAnimations.durationVerySlow,
    )..forward();

    _tiltController = AnimationController(
      vsync: this,
      duration: AppAnimations.durationNormal,
    );
  }

  @override
  void dispose() {
    _statsController.dispose();
    _tiltController.dispose();
    _nameController.dispose();
    _bioController.dispose();
    _usernameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Gradient header with 3D tilt avatar
          SliverToBoxAdapter(
            child: _buildGradientHeader(),
          ),

          // Info cards
          SliverToBoxAdapter(
            child: _buildInfoCards(),
          ),

          // Stats section
          SliverToBoxAdapter(
            child: _buildStatsSection(),
          ),

          // QR Code display
          SliverToBoxAdapter(
            child: _buildQRCode(),
          ),

          // Action buttons
          SliverToBoxAdapter(
            child: _buildActionButtons(),
          ),

          // Bottom padding
          const SliverToBoxAdapter(
            child: SizedBox(height: AppDimensions.paddingXxl),
          ),
        ],
      ),
    );
  }

  // ── Gradient Header ──────────────────────────────────────

  Widget _buildGradientHeader() {
    return Container(
      height: 280,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primaryDark, AppColors.primary, AppColors.tertiary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        children: [
          // Back button
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.paddingMd,
                ),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => context.pop(),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.arrow_back,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ),
                    const Spacer(),
                    // Edit button
                    GestureDetector(
                      onTap: () =>
                          setState(() => _isEditing = !_isEditing),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          _isEditing ? Icons.check : Icons.edit,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Avatar with 3D tilt effect
          Positioned(
            left: 0,
            right: 0,
            bottom: 40,
            child: Center(
              child: GestureDetector(
                onPanUpdate: (details) {
                  setState(() {
                    final dx = details.localPosition.dx - 60;
                    final dy = details.localPosition.dy - 60;
                    _tiltX = (dy / 60).clamp(-0.3, 0.3);
                    _tiltY = (-dx / 60).clamp(-0.3, 0.3);
                  });
                },
                onPanEnd: (_) {
                  setState(() {
                    _tiltX = 0;
                    _tiltY = 0;
                  });
                },
                child: Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.identity()
                    ..setEntry(3, 2, 0.002) // Perspective
                    ..rotateX(_tiltX)
                    ..rotateY(_tiltY),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      const ProfileAvatar(
                        name: 'Me',
                        size: AvatarSize.xl,
                        borderColor: Colors.white,
                      ),
                      // Camera overlay
                      Positioned(
                        right: -4,
                        bottom: -4,
                        child: Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: AppColors.secondary,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white,
                              width: 2,
                            ),
                          ),
                          child: const Icon(
                            Icons.camera_alt,
                            color: Colors.white,
                            size: 16,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Info Cards ───────────────────────────────────────────

  Widget _buildInfoCards() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppDimensions.paddingLg,
        AppDimensions.paddingMd,
        AppDimensions.paddingLg,
        0,
      ),
      child: Column(
        children: [
          // Name card
          _InfoCard(
            icon: Icons.person_outline,
            label: 'Name',
            controller: _nameController,
            isEditing: _isEditing,
          ),

          const SizedBox(height: AppDimensions.paddingSm),

          // Phone card (read-only)
          _ReadOnlyInfoCard(
            icon: Icons.phone_outlined,
            label: 'Phone',
            value: '+1 (555) 123-4567',
          ),

          const SizedBox(height: AppDimensions.paddingSm),

          // Email card (read-only)
          _ReadOnlyInfoCard(
            icon: Icons.email_outlined,
            label: 'Email',
            value: 'your@email.com',
          ),

          const SizedBox(height: AppDimensions.paddingSm),

          // Username card
          _InfoCard(
            icon: Icons.alternate_email,
            label: 'Username',
            controller: _usernameController,
            isEditing: _isEditing,
          ),

          const SizedBox(height: AppDimensions.paddingSm),

          // Bio card
          _InfoCard(
            icon: Icons.info_outline,
            label: 'Bio',
            controller: _bioController,
            isEditing: _isEditing,
            maxLines: 3,
          ),
        ],
      ),
    );
  }

  // ── Stats Section ────────────────────────────────────────

  Widget _buildStatsSection() {
    return Padding(
      padding: const EdgeInsets.all(AppDimensions.paddingLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Your Activity',
            style: context.textTheme.titleSmall?.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppDimensions.paddingMd),
          Row(
            children: [
              Expanded(
                child: _AnimatedStatCard(
                  icon: Icons.chat_bubble_outline,
                  label: 'Messages',
                  value: _messagesSent,
                  animation: _statsController,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: AppDimensions.paddingSm),
              Expanded(
                child: _AnimatedStatCard(
                  icon: Icons.call_outlined,
                  label: 'Calls',
                  value: _callsMade,
                  animation: _statsController,
                  color: AppColors.secondary,
                ),
              ),
              const SizedBox(width: AppDimensions.paddingSm),
              Expanded(
                child: _AnimatedStatCard(
                  icon: Icons.photo_outlined,
                  label: 'Media',
                  value: _mediaShared,
                  animation: _statsController,
                  color: AppColors.tertiary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── QR Code ──────────────────────────────────────────────

  Widget _buildQRCode() {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.paddingLg,
      ),
      child: Container(
        padding: const EdgeInsets.all(AppDimensions.paddingXl),
        decoration: AppTheme.glassDecoration(
          context,
          opacity: 0.08,
          radius: AppDimensions.radiusLg,
        ),
        child: Column(
          children: [
            Text(
              'Your QR Code',
              style: context.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppDimensions.paddingLg),

            // QR code placeholder
            Container(
              width: 180,
              height: 180,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
              ),
              child: CustomPaint(
                size: const Size(156, 156),
                painter: _QRCodePainter(),
              ),
            ),

            const SizedBox(height: AppDimensions.paddingLg),

            Text(
              'Scan to add me on Zaxo',
              style: context.textTheme.bodySmall?.copyWith(
                color: context.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    )
        .animate()
        .fadeIn(duration: AppAnimations.durationSlow)
        .scale(
          begin: const Offset(0.95, 0.95),
          end: const Offset(1.0, 1.0),
          duration: AppAnimations.durationSlow,
        );
  }

  // ── Action Buttons ───────────────────────────────────────

  Widget _buildActionButtons() {
    return Padding(
      padding: const EdgeInsets.all(AppDimensions.paddingLg),
      child: Row(
        children: [
          Expanded(
            child: _ActionButton(
              icon: Icons.share_outlined,
              label: 'Share Profile',
              color: AppColors.primary,
              onTap: () {
                // TODO: Share profile
              },
            ),
          ),
          const SizedBox(width: AppDimensions.paddingSm),
          Expanded(
            child: _ActionButton(
              icon: Icons.block_outlined,
              label: 'Block',
              color: AppColors.error,
              onTap: () {
                // TODO: Block user
              },
            ),
          ),
          const SizedBox(width: AppDimensions.paddingSm),
          Expanded(
            child: _ActionButton(
              icon: Icons.flag_outlined,
              label: 'Report',
              color: AppColors.warning,
              onTap: () {
                // TODO: Report user
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ── Info Card (editable) ───────────────────────────────────

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.icon,
    required this.label,
    required this.controller,
    required this.isEditing,
    this.maxLines = 1,
  });

  final IconData icon;
  final String label;
  final TextEditingController controller;
  final bool isEditing;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.paddingMd),
      decoration: AppTheme.glassDecoration(
        context,
        opacity: 0.06,
        radius: AppDimensions.radiusMd,
      ),
      child: Row(
        children: [
          Icon(
            icon,
            size: AppDimensions.iconLg,
            color: AppColors.primary,
          ),
          const SizedBox(width: AppDimensions.paddingMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: context.textTheme.labelSmall?.copyWith(
                    color: context.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 2),
                isEditing
                    ? TextField(
                        controller: controller,
                        style: context.textTheme.bodyMedium,
                        maxLines: maxLines,
                        decoration: InputDecoration(
                          isDense: true,
                          contentPadding: EdgeInsets.zero,
                          border: InputBorder.none,
                          enabledBorder: UnderlineInputBorder(
                            borderSide: BorderSide(
                              color: AppColors.primary.withValues(alpha: 0.3),
                            ),
                          ),
                          focusedBorder: UnderlineInputBorder(
                            borderSide: BorderSide(
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      )
                    : Text(
                        controller.text,
                        style: context.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                        maxLines: maxLines,
                        overflow: TextOverflow.ellipsis,
                      ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Read-Only Info Card ────────────────────────────────────

class _ReadOnlyInfoCard extends StatelessWidget {
  const _ReadOnlyInfoCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.paddingMd),
      decoration: AppTheme.glassDecoration(
        context,
        opacity: 0.06,
        radius: AppDimensions.radiusMd,
      ),
      child: Row(
        children: [
          Icon(
            icon,
            size: AppDimensions.iconLg,
            color: AppColors.primary,
          ),
          const SizedBox(width: AppDimensions.paddingMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: context.textTheme.labelSmall?.copyWith(
                    color: context.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: context.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            Icons.verified,
            size: AppDimensions.iconSm,
            color: AppColors.secondary,
          ),
        ],
      ),
    );
  }
}

// ── Animated Stat Card ─────────────────────────────────────

class _AnimatedStatCard extends StatelessWidget {
  const _AnimatedStatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.animation,
    required this.color,
  });

  final IconData icon;
  final String label;
  final int value;
  final Animation<double> animation;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        final animatedValue = (value * animation.value).round();
        return Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.paddingMd,
            vertical: AppDimensions.paddingLg,
          ),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
            border: Border.all(
              color: color.withValues(alpha: 0.15),
            ),
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: AppDimensions.iconLg),
              const SizedBox(height: AppDimensions.paddingSm),
              Text(
                _formatNumber(animatedValue),
                style: context.textTheme.titleLarge?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w700,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: context.textTheme.labelSmall?.copyWith(
                  color: context.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _formatNumber(int n) {
    if (n >= 1000) {
      final k = n / 1000;
      return '${k.toStringAsFixed(k >= 10 ? 0 : 1)}k';
    }
    return n.toString();
  }
}

// ── QR Code Painter ────────────────────────────────────────

class _QRCodePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.background
      ..style = PaintingStyle.fill;

    const moduleCount = 21;
    final moduleSize = size.width / moduleCount;

    // Generate a deterministic QR-like pattern
    final random = math.Random(42);

    // Draw finder patterns (corners)
    _drawFinderPattern(canvas, paint, 0, 0, moduleSize);
    _drawFinderPattern(canvas, paint, (moduleCount - 7) * moduleSize, 0, moduleSize);
    _drawFinderPattern(canvas, paint, 0, (moduleCount - 7) * moduleSize, moduleSize);

    // Draw data modules
    for (int row = 0; row < moduleCount; row++) {
      for (int col = 0; col < moduleCount; col++) {
        // Skip finder pattern areas
        if (_isFinderArea(row, col, moduleCount)) continue;

        if (random.nextBool()) {
          canvas.drawRect(
            Rect.fromLTWH(
              col * moduleSize,
              row * moduleSize,
              moduleSize,
              moduleSize,
            ),
            paint,
          );
        }
      }
    }
  }

  void _drawFinderPattern(Canvas canvas, Paint paint, double x, double y, double size) {
    // Outer border
    canvas.drawRect(Rect.fromLTWH(x, y, size * 7, size * 7), paint);
    // White inner
    canvas.drawRect(
      Rect.fromLTWH(x + size, y + size, size * 5, size * 5),
      Paint()..color = Colors.white,
    );
    // Inner black
    canvas.drawRect(
      Rect.fromLTWH(x + size * 2, y + size * 2, size * 3, size * 3),
      paint,
    );
  }

  bool _isFinderArea(int row, int col, int moduleCount) {
    // Top-left
    if (row < 8 && col < 8) return true;
    // Top-right
    if (row < 8 && col >= moduleCount - 8) return true;
    // Bottom-left
    if (row >= moduleCount - 8 && col < 8) return true;
    return false;
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ── Action Button ──────────────────────────────────────────

class _ActionButton extends StatelessWidget {
  const _ActionButton({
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
      child: Container(
        padding: const EdgeInsets.symmetric(
          vertical: AppDimensions.paddingMd,
        ),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
          border: Border.all(
            color: color.withValues(alpha: 0.2),
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: AppDimensions.iconLg),
            const SizedBox(height: 4),
            Text(
              label,
              style: context.textTheme.labelSmall?.copyWith(
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
