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
import 'package:zaxo/presentation/widgets/status_ring.dart';
import 'package:zaxo/presentation/widgets/shimmer_loading.dart';

/// Status screen showing "My Status" section and recent contact updates.
class StatusListScreen extends StatefulWidget {
  const StatusListScreen({super.key});

  @override
  State<StatusListScreen> createState() => _StatusListScreenState();
}

class _StatusListScreenState extends State<StatusListScreen> {
  @override
  void initState() {
    super.initState();
    context.read<StatusBloc>().add(const StatusLoadRequested());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Status'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              // TODO: Search
            },
          ),
          IconButton(
            icon: const Icon(Icons.more_vert),
            onPressed: () {
              // TODO: More options
            },
          ),
        ],
      ),
      body: BlocBuilder<StatusBloc, StatusState>(
        builder: (context, state) {
          if (state is StatusLoading) {
            return const ListItemShimmer(itemCount: 6);
          }

          if (state is StatusError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 48,
                    color: context.colorScheme.error,
                  ),
                  const SizedBox(height: AppDimensions.paddingMd),
                  Text(
                    'Failed to load statuses',
                    style: context.textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppDimensions.paddingLg),
                  FilledButton(
                    onPressed: () {
                      context
                          .read<StatusBloc>()
                          .add(const StatusLoadRequested());
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (state is StatusLoaded) {
            final statusesByUser = state.statusesByUser;
            final userIds = state.userIds;

            return RefreshIndicator(
              onRefresh: () async {
                context.read<StatusBloc>().add(const StatusLoadRequested());
              },
              child: CustomScrollView(
                slivers: [
                  // My Status section
                  SliverToBoxAdapter(child: _MyStatusSection()),

                  // Divider
                  const SliverToBoxAdapter(
                    child: Divider(height: 1),
                  ),

                  // Recent updates header
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppDimensions.paddingLg,
                        AppDimensions.paddingLg,
                        AppDimensions.paddingLg,
                        AppDimensions.paddingSm,
                      ),
                      child: Text(
                        'Recent updates',
                        style: context.textTheme.titleSmall?.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),

                  // Horizontal scrollable list of contacts with status rings
                  SliverToBoxAdapter(
                    child: _HorizontalStatusList(
                      userIds: userIds,
                      statusesByUser: statusesByUser,
                    ),
                  ),

                  // Vertical list of status updates
                  SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final userId = userIds[index];
                        final userStatuses = statusesByUser[userId] ?? [];
                        if (userStatuses.isEmpty) return const SizedBox.shrink();
                        final latestStatus = userStatuses.last;
                        final hasUnviewed =
                            userStatuses.any((s) => !s.isViewedByMe);

                        return _StatusListItem(
                          status: latestStatus,
                          statusCount: userStatuses.length,
                          hasUnviewed: hasUnviewed,
                          onTap: () {
                            context.read<StatusBloc>().add(
                                  StatusSelected(userId: userId),
                                );
                            // Navigate to status viewer
                            context.push('/status/view/$userId');
                          },
                        )
                            .animate()
                            .fadeIn(
                              duration: AppAnimations.durationNormal,
                              delay: AppAnimations.staggerAt(index),
                            )
                            .slideX(
                              begin: 0.05,
                              end: 0,
                              duration: AppAnimations.durationNormal,
                              delay: AppAnimations.staggerAt(index),
                            );
                      },
                      childCount: userIds.length,
                    ),
                  ),

                  // Bottom padding for FAB
                  const SliverToBoxAdapter(
                    child: SizedBox(height: 80),
                  ),
                ],
              ),
            );
          }

          return const SizedBox.shrink();
        },
      ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Text status FAB
          FloatingActionButton.small(
            heroTag: 'text_status',
            onPressed: () {
              context.push('/status/create');
            },
            backgroundColor: AppColors.surfaceVariant,
            child: Icon(
              Icons.edit,
              color: AppColors.primary,
              size: AppDimensions.iconLg,
            ),
          ),
          const SizedBox(height: AppDimensions.paddingSm),
          // Camera status FAB
          FloatingActionButton(
            heroTag: 'camera_status',
            onPressed: () {
              context.push('/status/create');
            },
            child: const Icon(Icons.camera_alt),
          ),
        ],
      ),
    );
  }
}

/// "My Status" section at the top with gradient border ring.
class _MyStatusSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppDimensions.paddingLg),
      child: Row(
        children: [
          // Avatar with gradient border ring
          GestureDetector(
            onTap: () {
              // TODO: View my status or add new
              context.push('/status/create');
            },
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                StatusRing(
                  segmentCount: 1,
                  isViewed: false,
                  size: AppDimensions.avatarLg + AppDimensions.statusRingWidth * 4,
                  ringWidth: AppDimensions.statusRingWidth,
                  gap: AppDimensions.statusRingGap,
                  child: Padding(
                    padding: EdgeInsets.all(
                      AppDimensions.statusRingWidth * 2 + AppDimensions.statusRingGap,
                    ),
                    child: const ProfileAvatar(
                      name: 'Me',
                      size: AvatarSize.lg,
                    ),
                  ),
                ),
                // Add button overlay
                Positioned(
                  right: -2,
                  bottom: -2,
                  child: Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: context.scaffoldBackgroundColor,
                        width: 2,
                      ),
                    ),
                    child: const Icon(
                      Icons.add,
                      color: Colors.white,
                      size: 14,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: AppDimensions.paddingLg),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'My Status',
                  style: context.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Tap to add status update',
                  style: context.textTheme.bodySmall?.copyWith(
                    color: context.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Horizontal scrollable list of contacts with status rings.
class _HorizontalStatusList extends StatelessWidget {
  const _HorizontalStatusList({
    required this.userIds,
    required this.statusesByUser,
  });

  final List<String> userIds;
  final Map<String, List<Status>> statusesByUser;

  @override
  Widget build(BuildContext context) {
    if (userIds.isEmpty) return const SizedBox.shrink();

    return SizedBox(
      height: 110,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.paddingLg,
        ),
        itemCount: userIds.length,
        separatorBuilder: (_, __) =>
            const SizedBox(width: AppDimensions.paddingMd),
        itemBuilder: (context, index) {
          final userId = userIds[index];
          final userStatuses = statusesByUser[userId] ?? [];
          if (userStatuses.isEmpty) return const SizedBox.shrink();
          final latestStatus = userStatuses.last;
          final hasUnviewed = userStatuses.any((s) => !s.isViewedByMe);

          return GestureDetector(
            onTap: () {
              context.read<StatusBloc>().add(
                    StatusSelected(userId: userId),
                  );
              context.push('/status/view/$userId');
            },
            child: Column(
              children: [
                StatusRing(
                  segmentCount: userStatuses.length,
                  isViewed: !hasUnviewed,
                  size: AppDimensions.avatarMd + AppDimensions.statusRingWidth * 4,
                  ringWidth: AppDimensions.statusRingWidth,
                  gap: AppDimensions.statusRingGap,
                  child: Padding(
                    padding: EdgeInsets.all(
                      AppDimensions.statusRingWidth * 2 + AppDimensions.statusRingGap,
                    ),
                    child: ProfileAvatar(
                      name: latestStatus.userName ?? 'User',
                      imageUrl: latestStatus.userPhotoUrl,
                      size: AvatarSize.md,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                SizedBox(
                  width: 72,
                  child: Text(
                    latestStatus.userName ?? 'User',
                    style: context.textTheme.labelSmall?.copyWith(
                      color: context.colorScheme.onSurface,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          )
              .animate()
              .fadeIn(
                duration: AppAnimations.durationNormal,
                delay: AppAnimations.staggerAt(index),
              )
              .scale(
                begin: const Offset(0.8, 0.8),
                end: const Offset(1.0, 1.0),
                duration: AppAnimations.durationNormal,
                delay: AppAnimations.staggerAt(index),
                curve: Curves.easeOutBack,
              );
        },
      ),
    );
  }
}

/// Individual status list item.
class _StatusListItem extends StatelessWidget {
  const _StatusListItem({
    required this.status,
    required this.statusCount,
    required this.hasUnviewed,
    required this.onTap,
  });

  final Status status;
  final int statusCount;
  final bool hasUnviewed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: StatusRing(
        segmentCount: statusCount,
        isViewed: !hasUnviewed,
        size: AppDimensions.avatarMd + AppDimensions.statusRingWidth * 4,
        ringWidth: AppDimensions.statusRingWidth,
        gap: AppDimensions.statusRingGap,
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(
            AppDimensions.statusRingWidth * 2 + AppDimensions.statusRingGap,
          ),
          child: ProfileAvatar(
            name: status.userName ?? 'User',
            imageUrl: status.userPhotoUrl,
            size: AvatarSize.md,
          ),
        ),
      ),
      title: Text(
        status.userName ?? 'User',
        style: context.textTheme.bodyMedium?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Text(
        _statusSubtitle,
        style: context.textTheme.bodySmall?.copyWith(
          color: context.colorScheme.onSurfaceVariant,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      onTap: onTap,
    );
  }

  String get _statusSubtitle {
    if (status.type == StatusMediaType.text && status.text != null) {
      return status.text!;
    }
    final time = DateFormatter.formatRelativeTime(status.createdAt);
    if (status.type == StatusMediaType.image) return 'Photo \u00b7 $time';
    if (status.type == StatusMediaType.video) return 'Video \u00b7 $time';
    return time;
  }
}
