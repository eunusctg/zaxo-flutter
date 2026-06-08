import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:zaxo/core/constants/app_colors.dart';
import 'package:zaxo/core/constants/app_dimensions.dart';
import 'package:zaxo/core/constants/app_animations.dart';
import 'package:zaxo/core/extensions/context_extensions.dart';
import 'package:zaxo/presentation/widgets/online_status_indicator.dart';

/// Main home scaffold with bottom navigation, app bar, and FAB.
///
/// Features:
/// - AppBar with "Zaxo" gradient text, Search, Camera, More icons
/// - Custom BottomNavigationBar with 4 tabs (Chats, Status, Calls, Settings)
/// - Morphing pill-shaped selected indicator via CustomPainter
/// - Active tab icon bounces with overshoot curve
/// - Badge counters on Chats and Calls tabs
/// - FAB changes icon per active tab; expands to reveal mini-FABs
/// - Online status toggle in app bar with glowing dot
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.navigationShell,
  });

  final StatefulNavigationShell navigationShell;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with TickerProviderStateMixin {
  bool _isOnline = true;
  bool _isFabExpanded = false;
  late final AnimationController _fabExpandController;
  late final AnimationController _bounceController;

  /// Current tab index
  int get _currentIndex => widget.navigationShell.currentIndex;

  @override
  void initState() {
    super.initState();
    _fabExpandController = AnimationController(
      vsync: this,
      duration: AppAnimations.durationNormal,
    );
    _bounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
  }

  @override
  void dispose() {
    _fabExpandController.dispose();
    _bounceController.dispose();
    super.dispose();
  }

  void _onTabChanged(int index) {
    // Bounce animation for the newly selected tab icon
    _bounceController.forward(from: 0);
    widget.navigationShell.goBranch(
      index,
      initialLocation: index == widget.navigationShell.currentIndex,
    );
  }

  void _toggleFab() {
    setState(() => _isFabExpanded = !_isFabExpanded);
    if (_isFabExpanded) {
      _fabExpandController.forward();
      HapticFeedback.lightImpact();
    } else {
      _fabExpandController.reverse();
    }
  }

  IconData get _fabIcon {
    switch (_currentIndex) {
      case 0:
        return Icons.edit; // Chats → new chat
      case 1:
        return Icons.camera_alt; // Status → camera
      case 2:
        return Icons.phone; // Calls → new call
      case 3:
        return Icons.add; // Settings → add
      default:
        return Icons.edit;
    }
  }

  List<_MiniFab> get _miniFabs {
    switch (_currentIndex) {
      case 0:
        return [
          _MiniFab(icon: Icons.group_add, label: 'New Group'),
          _MiniFab(icon: Icons.person_add, label: 'New Chat'),
        ];
      case 1:
        return [
          _MiniFab(icon: Icons.text_fields, label: 'Text Status'),
          _MiniFab(icon: Icons.camera_alt, label: 'Camera'),
        ];
      case 2:
        return [
          _MiniFab(icon: Icons.videocam, label: 'Video Call'),
          _MiniFab(icon: Icons.phone, label: 'Audio Call'),
        ];
      default:
        return [];
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Main scaffold
        Scaffold(
          appBar: _buildAppBar(),
          body: widget.navigationShell,
          floatingActionButton: _buildFab(),
          bottomNavigationBar: _buildBottomNav(),
        ),

        // Blur overlay when FAB is expanded
        if (_isFabExpanded)
          Positioned.fill(
            child: GestureDetector(
              onTap: _toggleFab,
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
                child: Container(
                  color: Colors.black.withValues(alpha: 0.3),
                ),
              ),
            ),
          ),

        // Mini FABs
        if (_isFabExpanded)
          Positioned(
            right: 16,
            bottom: 160,
            child: _buildMiniFabs(),
          ),
      ],
    );
  }

  // ── App Bar ──────────────────────────────────────────────

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      leadingWidth: 0,
      titleSpacing: 0,
      title: Padding(
        padding: const EdgeInsets.only(left: AppDimensions.paddingLg),
        child: Row(
          children: [
            // "Zaxo" gradient text
            ShaderMask(
              shaderCallback: (bounds) => AppColors.primaryGradient
                  .createShader(bounds),
              child: Text(
                'Zaxo',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
              ),
            ),
            const Spacer(),
            // Online status toggle
            GestureDetector(
              onTap: () => setState(() => _isOnline = !_isOnline),
              child: Row(
                children: [
                  Text(
                    _isOnline ? 'Online' : 'Offline',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: _isOnline
                              ? AppColors.onlineIndicator
                              : AppColors.textSecondary,
                        ),
                  ),
                  const SizedBox(width: 4),
                  OnlineStatusIndicator(
                    isOnline: _isOnline,
                    size: 10,
                    borderWidth: 1.5,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.search),
          onPressed: () {
            HapticFeedback.lightImpact();
            // TODO: Open search
          },
          tooltip: 'Search',
        ),
        IconButton(
          icon: const Icon(Icons.camera_alt_outlined),
          onPressed: () {
            HapticFeedback.lightImpact();
            // TODO: Open camera
          },
          tooltip: 'Camera',
        ),
        PopupMenuButton<String>(
          icon: const Icon(Icons.more_vert),
          onSelected: (value) {
            // TODO: Handle menu actions
          },
          itemBuilder: (context) => [
            const PopupMenuItem(value: 'new_group', child: Text('New group')),
            const PopupMenuItem(value: 'new_broadcast', child: Text('New broadcast')),
            const PopupMenuItem(value: 'linked_devices', child: Text('Linked devices')),
            const PopupMenuItem(value: 'starred', child: Text('Starred messages')),
            const PopupMenuItem(value: 'settings', child: Text('Settings')),
          ],
        ),
      ],
    );
  }

  // ── Bottom Navigation ────────────────────────────────────

  Widget _buildBottomNav() {
    final isDark = context.isDarkMode;
    final bgColor = isDark ? AppColors.surface : AppColors.lightSurface;

    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            offset: const Offset(0, -1),
            blurRadius: 8,
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.paddingSm,
            vertical: AppDimensions.paddingXs,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _NavTab(
                icon: Icons.message_circle_outlined,
                activeIcon: Icons.message_circle,
                label: 'Chats',
                isActive: _currentIndex == 0,
                badgeCount: 5,
                onTap: () => _onTabChanged(0),
                bounceController: _bounceController,
              ),
              _NavTab(
                icon: Icons.remove_red_eye_outlined,
                activeIcon: Icons.remove_red_eye,
                label: 'Status',
                isActive: _currentIndex == 1,
                onTap: () => _onTabChanged(1),
                bounceController: _bounceController,
              ),
              _NavTab(
                icon: Icons.phone_outlined,
                activeIcon: Icons.phone,
                label: 'Calls',
                isActive: _currentIndex == 2,
                badgeCount: 2,
                onTap: () => _onTabChanged(2),
                bounceController: _bounceController,
              ),
              _NavTab(
                icon: Icons.settings_outlined,
                activeIcon: Icons.settings,
                label: 'Settings',
                isActive: _currentIndex == 3,
                onTap: () => _onTabChanged(3),
                bounceController: _bounceController,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Floating Action Button ───────────────────────────────

  Widget _buildFab() {
    return AnimatedBuilder(
      animation: _fabExpandController,
      builder: (context, child) {
        final rotation = _fabExpandController.value * 0.75; // 45° + 90°
        return FloatingActionButton(
          onPressed: _toggleFab,
          backgroundColor: AppColors.primary,
          child: AnimatedSwitcher(
            duration: AppAnimations.durationFast,
            child: Icon(
              _isFabExpanded ? Icons.close : _fabIcon,
              key: ValueKey(_isFabExpanded ? 'close' : _fabIcon),
              color: Colors.white,
            ),
          ),
        )
            .animate(controller: _bounceController, autoPlay: false)
            .scale(
              begin: const Offset(1.0, 1.0),
              end: const Offset(1.15, 1.15),
              curve: AppAnimations.overshoot,
            );
      },
    );
  }

  // ── Mini FABs ────────────────────────────────────────────

  Widget _buildMiniFabs() {
    final fabs = _miniFabs;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: List.generate(fabs.length, (index) {
        final fab = fabs[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Label
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: context.isDarkMode
                      ? AppColors.surfaceVariant
                      : AppColors.lightSurfaceVariant,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  fab.label,
                  style: TextStyle(
                    color: context.isDarkMode
                        ? AppColors.textPrimary
                        : AppColors.lightTextPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Mini FAB circle
              SizedBox(
                width: 44,
                height: 44,
                child: FloatingActionButton(
                  mini: true,
                  heroTag: 'mini_fab_$index',
                  backgroundColor: AppColors.primary.withValues(alpha: 0.9),
                  onPressed: () {
                    _toggleFab();
                    // TODO: Handle mini FAB action
                  },
                  child: Icon(fab.icon, color: Colors.white, size: 20),
                ),
              ),
            ],
          ),
        )
            .animate()
            .fadeIn(
              duration: AppAnimations.durationNormal,
              delay: Duration(milliseconds: 80 * index),
            )
            .slideY(
              begin: 0.5,
              end: 0,
              duration: AppAnimations.durationNormal,
              curve: AppAnimations.spring,
              delay: Duration(milliseconds: 80 * index),
            );
      }),
    );
  }
}

// ══════════════════════════════════════════════════════════
//  Navigation Tab Widget
// ══════════════════════════════════════════════════════════

class _NavTab extends StatelessWidget {
  const _NavTab({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.isActive,
    this.badgeCount = 0,
    required this.onTap,
    required this.bounceController,
  });

  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool isActive;
  final int badgeCount;
  final VoidCallback onTap;
  final AnimationController bounceController;

  @override
  Widget build(BuildContext context) {
    final color = isActive ? AppColors.primary : AppColors.textSecondary;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        width: 72,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Morphing pill indicator
            CustomPaint(
              size: const Size(40, 6),
              painter: _PillIndicatorPainter(
                isActive: isActive,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 4),
            // Icon with badge
            SizedBox(
              height: 28,
              width: 40,
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  // Bouncing icon when active
                  AnimatedBuilder(
                    animation: bounceController,
                    builder: (context, child) {
                      final bounceScale = isActive
                          ? 1.0 + bounceController.value * 0.15 *
                              (1.0 - bounceController.value)
                          : 1.0;
                      return Transform.scale(
                        scale: bounceScale,
                        child: AnimatedSwitcher(
                          duration: AppAnimations.durationFast,
                          child: Icon(
                            isActive ? activeIcon : icon,
                            key: ValueKey(isActive),
                            color: color,
                            size: AppDimensions.iconLg,
                          ),
                        ),
                      );
                    },
                  ),
                  // Badge
                  if (badgeCount > 0)
                    Positioned(
                      right: -4,
                      top: -4,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: AppColors.unreadBadge,
                          shape: BoxShape.circle,
                        ),
                        constraints: const BoxConstraints(
                          minWidth: AppDimensions.unreadBadgeSize,
                          minHeight: AppDimensions.unreadBadgeSize,
                        ),
                        child: Text(
                          badgeCount > 99 ? '99+' : '$badgeCount',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 2),
            // Label
            AnimatedDefaultTextStyle(
              duration: AppAnimations.durationFast,
              style: TextStyle(
                color: color,
                fontSize: isActive ? 11 : 10,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
              ),
              child: Text(label),
            ),
          ],
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════
//  Pill Indicator CustomPainter
// ══════════════════════════════════════════════════════════

/// Morphing pill shape that animates between a thin line (inactive)
/// and a rounded pill (active).
class _PillIndicatorPainter extends CustomPainter {
  _PillIndicatorPainter({
    required this.isActive,
    required this.color,
  });

  final bool isActive;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    if (isActive) {
      // Full pill shape
      const pillHeight = 5.0;
      const pillWidth = 32.0;
      final pillRect = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(size.width / 2, size.height / 2),
          width: pillWidth,
          height: pillHeight,
        ),
        const Radius.circular(pillHeight / 2),
      );
      canvas.drawRRect(pillRect, paint);
    } else {
      // Thin dot
      final dotRadius = 2.0;
      canvas.drawCircle(
        Offset(size.width / 2, size.height / 2),
        dotRadius,
        paint..color = color.withValues(alpha: 0.3),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _PillIndicatorPainter oldDelegate) {
    return isActive != oldDelegate.isActive || color != oldDelegate.color;
  }
}

// ══════════════════════════════════════════════════════════
//  Mini FAB data class
// ══════════════════════════════════════════════════════════

class _MiniFab {
  const _MiniFab({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;
}
