import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';

import 'package:zaxo/core/constants/app_colors.dart';
import 'package:zaxo/core/constants/app_dimensions.dart';
import 'package:zaxo/core/constants/app_animations.dart';
import 'package:zaxo/core/theme/app_theme.dart';
import 'package:zaxo/core/extensions/context_extensions.dart';
import 'package:zaxo/presentation/widgets/profile_avatar.dart';

/// Settings screen with profile section, grouped settings in
/// Glassmorphism cards, and animated neumorphism toggles.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  // Theme preference
  String _themeMode = 'System'; // Light, Dark, AMOLED, System
  double _fontSize = 14.0;

  // Notification toggles
  bool _messageTone = true;
  bool _callRingtone = true;
  bool _vibration = true;
  bool _ledColor = false;

  // Storage toggles
  bool _autoDownloadWifi = true;
  bool _autoDownloadMobile = false;

  // Animated storage values
  final double _storageUsed = 2.4; // GB
  final double _storageTotal = 8.0; // GB

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.only(
          bottom: AppDimensions.paddingXxl,
        ),
        children: [
          // Profile section
          _ProfileSection(
            onProfileTap: () => context.push('/profile'),
          )
              .animate()
              .fadeIn(duration: AppAnimations.durationNormal)
              .slideY(
                begin: 0.05,
                end: 0,
                duration: AppAnimations.durationNormal,
              ),

          const SizedBox(height: AppDimensions.paddingLg),

          // Account group
          _SettingsGroup(
            title: 'Account',
            icon: Icons.person_outline,
            children: [
              _SettingsItem(
                icon: Icons.lock_outline,
                label: 'Privacy',
                description: 'Last seen, profile photo, about',
                onTap: () {},
              ),
              _SettingsItem(
                icon: Icons.security_outlined,
                label: 'Security',
                description: 'Encryption, app lock',
                onTap: () {},
              ),
              _SettingsItem(
                icon: Icons.verified_user_outlined,
                label: 'Two-step verification',
                description: 'Add extra security to your account',
                onTap: () {},
              ),
            ],
          ),

          // Appearance group
          _SettingsGroup(
            title: 'Appearance',
            icon: Icons.palette_outlined,
            children: [
              _SettingsItem(
                icon: Icons.dark_mode_outlined,
                label: 'Theme',
                description: _themeMode,
                trailing: _ThemeDropdown(
                  value: _themeMode,
                  onChanged: (val) => setState(() => _themeMode = val),
                ),
                onTap: () {},
              ),
              _SettingsItem(
                icon: Icons.wallpaper_outlined,
                label: 'Chat wallpaper',
                description: 'Customize chat background',
                onTap: () {},
              ),
              _SettingsItem(
                icon: Icons.text_fields,
                label: 'Font size',
                description: '${_fontSize.round()}px',
                trailing: SizedBox(
                  width: 120,
                  child: SliderTheme(
                    data: SliderThemeData(
                      activeTrackColor: AppColors.primary,
                      inactiveTrackColor: AppColors.outline.withValues(alpha: 0.3),
                      thumbColor: AppColors.primary,
                      trackHeight: 2,
                    ),
                    child: Slider(
                      value: _fontSize,
                      min: 12,
                      max: 20,
                      divisions: 4,
                      onChanged: (val) => setState(() => _fontSize = val),
                    ),
                  ),
                ),
                onTap: () {},
              ),
            ],
          ),

          // Notifications group
          _SettingsGroup(
            title: 'Notifications',
            icon: Icons.notifications_outlined,
            children: [
              _SettingsItem(
                icon: Icons.notifications_active_outlined,
                label: 'Message tone',
                description: 'Default',
                trailing: _NeumorphicToggle(
                  value: _messageTone,
                  onChanged: (val) => setState(() => _messageTone = val),
                ),
                onTap: () {},
              ),
              _SettingsItem(
                icon: Icons.ring_volume_outlined,
                label: 'Call ringtone',
                description: 'Default',
                trailing: _NeumorphicToggle(
                  value: _callRingtone,
                  onChanged: (val) => setState(() => _callRingtone = val),
                ),
                onTap: () {},
              ),
              _SettingsItem(
                icon: Icons.vibration,
                label: 'Vibration',
                description: 'Default',
                trailing: _NeumorphicToggle(
                  value: _vibration,
                  onChanged: (val) => setState(() => _vibration = val),
                ),
                onTap: () {},
              ),
              _SettingsItem(
                icon: Icons.lightbulb_outline,
                label: 'LED color',
                description: 'Disabled',
                trailing: _NeumorphicToggle(
                  value: _ledColor,
                  onChanged: (val) => setState(() => _ledColor = val),
                ),
                onTap: () {},
              ),
            ],
          ),

          // Storage group
          _SettingsGroup(
            title: 'Storage',
            icon: Icons.storage_outlined,
            children: [
              _StorageUsageItem(
                used: _storageUsed,
                total: _storageTotal,
              ),
              _SettingsItem(
                icon: Icons.delete_outline,
                label: 'Clear cache',
                description: '${_storageUsed.toStringAsFixed(1)} GB used',
                onTap: () {
                  // TODO: Clear cache
                },
              ),
              _SettingsItem(
                icon: Icons.download_outlined,
                label: 'Auto-download media',
                description: 'Wi-Fi only',
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _AutoDownloadChip(
                      label: 'Wi-Fi',
                      isActive: _autoDownloadWifi,
                      onTap: () => setState(
                        () => _autoDownloadWifi = !_autoDownloadWifi,
                      ),
                    ),
                    const SizedBox(width: 4),
                    _AutoDownloadChip(
                      label: 'Mobile',
                      isActive: _autoDownloadMobile,
                      onTap: () => setState(
                        () => _autoDownloadMobile = !_autoDownloadMobile,
                      ),
                    ),
                  ],
                ),
                onTap: () {},
              ),
            ],
          ),

          // Help group
          _SettingsGroup(
            title: 'Help',
            icon: Icons.help_outline,
            children: [
              _SettingsItem(
                icon: Icons.quiz_outlined,
                label: 'FAQ',
                description: 'Find answers to common questions',
                onTap: () {},
              ),
              _SettingsItem(
                icon: Icons.support_agent_outlined,
                label: 'Contact support',
                description: 'Get help from our team',
                onTap: () {},
              ),
              _SettingsItem(
                icon: Icons.bug_report_outlined,
                label: 'Report problem',
                description: 'Tell us about an issue',
                onTap: () {},
              ),
            ],
          ),

          // About group
          _SettingsGroup(
            title: 'About',
            icon: Icons.info_outline,
            children: [
              _SettingsItem(
                icon: Icons.info_outline,
                label: 'Version',
                description: '1.0.0',
                onTap: () {},
              ),
              _SettingsItem(
                icon: Icons.description_outlined,
                label: 'Terms of Service',
                description: '',
                onTap: () {},
              ),
              _SettingsItem(
                icon: Icons.privacy_tip_outlined,
                label: 'Privacy Policy',
                description: '',
                onTap: () {},
              ),
              _SettingsItem(
                icon: Icons.gavel_outlined,
                label: 'Licenses',
                description: 'Open source licenses',
                onTap: () {
                  showLicensePage(
                    context: context,
                    applicationName: 'Zaxo',
                    applicationVersion: '1.0.0',
                  );
                },
              ),
            ],
          ),

          const SizedBox(height: AppDimensions.paddingXl),

          // Log out button
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.paddingLg,
            ),
            child: _LogoutButton(
              onTap: () {
                // TODO: Log out
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ── Profile Section ────────────────────────────────────────

class _ProfileSection extends StatelessWidget {
  const _ProfileSection({required this.onProfileTap});

  final VoidCallback onProfileTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onProfileTap,
      child: Container(
        margin: const EdgeInsets.symmetric(
          horizontal: AppDimensions.paddingLg,
        ),
        padding: const EdgeInsets.all(AppDimensions.paddingLg),
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradient,
          borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
        ),
        child: Row(
          children: [
            // Large avatar with camera overlay
            Stack(
              clipBehavior: Clip.none,
              children: [
                const ProfileAvatar(
                  name: 'Me',
                  size: AvatarSize.lg,
                  borderColor: Colors.white,
                ),
                Positioned(
                  right: -4,
                  bottom: -4,
                  child: Container(
                    width: 28,
                    height: 28,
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
                      size: 14,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(width: AppDimensions.paddingLg),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Your Name',
                    style: context.textTheme.titleMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Hey there! I am using Zaxo',
                    style: context.textTheme.bodySmall?.copyWith(
                      color: Colors.white70,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),

            // QR code icon
            Container(
              padding: const EdgeInsets.all(AppDimensions.paddingSm),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
              ),
              child: const Icon(
                Icons.qr_code,
                color: Colors.white,
                size: 20,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Settings Group (Glassmorphism card) ────────────────────

class _SettingsGroup extends StatelessWidget {
  const _SettingsGroup({
    required this.title,
    required this.icon,
    required this.children,
  });

  final String title;
  final IconData icon;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.paddingLg,
        vertical: AppDimensions.paddingSm,
      ),
      child: Container(
        decoration: AppTheme.glassDecoration(
          context,
          opacity: 0.08,
          radius: AppDimensions.radiusLg,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Group header
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppDimensions.paddingLg,
                AppDimensions.paddingMd,
                AppDimensions.paddingLg,
                AppDimensions.paddingSm,
              ),
              child: Row(
                children: [
                  Icon(
                    icon,
                    size: AppDimensions.iconMd,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: AppDimensions.paddingSm),
                  Text(
                    title,
                    style: context.textTheme.titleSmall?.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),

            // Items
            ...children,

            const SizedBox(height: AppDimensions.paddingXs),
          ],
        ),
      ),
    );
  }
}

// ── Settings Item ──────────────────────────────────────────

class _SettingsItem extends StatelessWidget {
  const _SettingsItem({
    required this.icon,
    required this.label,
    required this.description,
    this.trailing,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String description;
  final Widget? trailing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.paddingLg,
          vertical: AppDimensions.paddingMd,
        ),
        child: Row(
          children: [
            // Icon
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
              ),
              child: Icon(
                icon,
                size: AppDimensions.iconMd,
                color: AppColors.primary,
              ),
            ),

            const SizedBox(width: AppDimensions.paddingMd),

            // Label and description
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: context.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (description.isNotEmpty) ...[
                    const SizedBox(height: 1),
                    Text(
                      description,
                      style: context.textTheme.bodySmall?.copyWith(
                        color: context.colorScheme.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),

            // Trailing widget
            if (trailing != null) ...[
              const SizedBox(width: AppDimensions.paddingSm),
              trailing!,
            ] else
              Icon(
                Icons.chevron_right,
                size: AppDimensions.iconLg,
                color: context.colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
              ),
          ],
        ),
      ),
    );
  }
}

// ── Neumorphic Toggle ──────────────────────────────────────

class _NeumorphicToggle extends StatelessWidget {
  const _NeumorphicToggle({
    required this.value,
    required this.onChanged,
  });

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: AppAnimations.durationNormal,
        curve: AppAnimations.defaultCurve,
        width: 48,
        height: 28,
        decoration: value
            ? BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.primary, AppColors.primaryDark],
                ),
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              )
            : AppTheme.neumorphismDecoration(
                radius: 14,
                distance: 2,
                blur: 4,
              ),
        child: AnimatedAlign(
          duration: AppAnimations.durationNormal,
          curve: AppAnimations.defaultCurve,
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 22,
            height: 22,
            margin: const EdgeInsets.symmetric(horizontal: 3),
            decoration: BoxDecoration(
              color: value ? Colors.white : AppColors.outline,
              shape: BoxShape.circle,
              boxShadow: value
                  ? [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ]
                  : [],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Theme Dropdown ─────────────────────────────────────────

class _ThemeDropdown extends StatelessWidget {
  const _ThemeDropdown({
    required this.value,
    required this.onChanged,
  });

  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
      ),
      child: DropdownButton<String>(
        value: value,
        isDense: true,
        underline: const SizedBox.shrink(),
        icon: const Icon(Icons.arrow_drop_down, size: 18),
        style: context.textTheme.bodySmall?.copyWith(
          color: AppColors.textPrimary,
        ),
        items: ['Light', 'Dark', 'AMOLED', 'System']
            .map((mode) => DropdownMenuItem(
                  value: mode,
                  child: Text(mode),
                ))
            .toList(),
        onChanged: (val) {
          if (val != null) onChanged(val);
        },
      ),
    );
  }
}

// ── Storage Usage Item ─────────────────────────────────────

class _StorageUsageItem extends StatefulWidget {
  const _StorageUsageItem({
    required this.used,
    required this.total,
  });

  final double used;
  final double total;

  @override
  State<_StorageUsageItem> createState() => _StorageUsageItemState();
}

class _StorageUsageItemState extends State<_StorageUsageItem>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppAnimations.durationSlow,
    )..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final percentage = (widget.used / widget.total).clamp(0.0, 1.0);

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.paddingLg,
        vertical: AppDimensions.paddingMd,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Storage usage',
                style: context.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                '${widget.used.toStringAsFixed(1)} / ${widget.total.toStringAsFixed(0)} GB',
                style: context.textTheme.bodySmall?.copyWith(
                  color: context.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.paddingSm),
          // Animated bar chart
          AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              return ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: SizedBox(
                  height: 8,
                  child: Stack(
                    children: [
                      // Background track
                      Container(
                        decoration: BoxDecoration(
                          color: AppColors.outline.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      // Filled portion
                      FractionallySizedBox(
                        widthFactor: percentage * _controller.value,
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [AppColors.primary, AppColors.secondary],
                            ),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

// ── Auto Download Chip ─────────────────────────────────────

class _AutoDownloadChip extends StatelessWidget {
  const _AutoDownloadChip({
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  final String label;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppAnimations.durationFast,
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.paddingSm,
          vertical: 2,
        ),
        decoration: BoxDecoration(
          color: isActive
              ? AppColors.primary.withValues(alpha: 0.15)
              : AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(AppDimensions.radiusXxl),
          border: Border.all(
            color: isActive
                ? AppColors.primary
                : AppColors.outline.withValues(alpha: 0.3),
          ),
        ),
        child: Text(
          label,
          style: context.textTheme.labelSmall?.copyWith(
            color: isActive ? AppColors.primary : AppColors.textSecondary,
            fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }
}

// ── Logout Button ──────────────────────────────────────────

class _LogoutButton extends StatelessWidget {
  const _LogoutButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: AppDimensions.buttonHeightMd,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFEF4444), Color(0xFFDC2626)],
          ),
          borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
          boxShadow: [
            BoxShadow(
              color: AppColors.error.withValues(alpha: 0.2),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.logout,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: AppDimensions.paddingSm),
            Text(
              'Log out',
              style: context.textTheme.labelLarge?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    )
        .animate(onPlay: (c) => c.forward())
        .shimmer(
          duration: 2000.ms,
          color: Colors.white.withValues(alpha: 0.1),
        );
  }
}
