import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:go_router/go_router.dart';

import 'package:zaxo/core/constants/app_colors.dart';
import 'package:zaxo/core/constants/app_dimensions.dart';
import 'package:zaxo/core/constants/app_animations.dart';
import 'package:zaxo/core/theme/app_theme.dart';
import 'package:zaxo/core/extensions/context_extensions.dart';
import 'package:zaxo/core/utils/date_formatter.dart';
import 'package:zaxo/data/models/call_model.dart';
import 'package:zaxo/domain/entities/call.dart';
import 'package:zaxo/domain/entities/call_types.dart';
import 'package:zaxo/domain/entities/user.dart';
import 'package:zaxo/presentation/blocs/call/call_bloc.dart';
import 'package:zaxo/presentation/blocs/call/call_event.dart';
import 'package:zaxo/presentation/blocs/call/call_state.dart';
import 'package:zaxo/presentation/widgets/profile_avatar.dart';
import 'package:zaxo/presentation/widgets/shimmer_loading.dart';

/// Call history screen with segmented filter control and swipe-to-delete.
class CallHistoryScreen extends StatefulWidget {
  const CallHistoryScreen({super.key});

  @override
  State<CallHistoryScreen> createState() => _CallHistoryScreenState();
}

class _CallHistoryScreenState extends State<CallHistoryScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  CallFilter _currentFilter = CallFilter.all;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: CallFilter.values.length,
      vsync: this,
    );
    _tabController.addListener(_onTabChanged);
    context.read<CallBloc>().add(const CallHistoryLoaded());
  }

  void _onTabChanged() {
    if (_tabController.indexIsChanging) return;
    setState(() {
      _currentFilter = CallFilter.values[_tabController.index];
    });
    context.read<CallBloc>().add(CallFilterChanged(filter: _currentFilter));
  }

  @override
  void dispose() {
    _tabController.removeListener(_onTabChanged);
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Calls'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              // TODO: Implement search
            },
          ),
        ],
        bottom: _buildSegmentedFilter(),
      ),
      body: BlocBuilder<CallBloc, CallState>(
        builder: (context, state) {
          if (state is CallHistoryLoadedState) {
            final filtered = state.filteredCalls;
            return AnimatedSwitcher(
              duration: AppAnimations.durationNormal,
              switchInCurve: AppAnimations.defaultCurve,
              switchOutCurve: AppAnimations.defaultCurve,
              transitionBuilder: (child, animation) {
                return FadeTransition(
                  opacity: animation,
                  child: child,
                );
              },
              child: filtered.isEmpty
                  ? _EmptyCallHistory(key: ValueKey(_currentFilter))
                  : _CallList(
                      key: ValueKey(_currentFilter),
                      calls: filtered,
                      filter: _currentFilter,
                    ),
            );
          }

          if (state is CallError) {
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
                    'Failed to load calls',
                    style: context.textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppDimensions.paddingSm),
                  Text(
                    state.message,
                    style: context.textTheme.bodySmall?.copyWith(
                      color: context.colorScheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppDimensions.paddingLg),
                  FilledButton(
                    onPressed: () {
                      context.read<CallBloc>().add(const CallHistoryLoaded());
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          // Loading state
          return const ListItemShimmer(itemCount: 8);
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // TODO: Open dialer / start new call
        },
        child: const Icon(Icons.dialpad),
      )
          .animate(onPlay: (c) => c.forward())
          .scale(
            begin: const Offset(0.0, 0.0),
            end: const Offset(1.0, 1.0),
            duration: 300.ms,
            curve: Curves.easeOutBack,
          ),
    );
  }

  /// Custom segmented filter control with sliding indicator.
  PreferredSizeWidget _buildSegmentedFilter() {
    const labels = ['All', 'Missed', 'Outgoing', 'Incoming'];
    const icons = [
      Icons.list,
      Icons.call_missed,
      Icons.call_made,
      Icons.call_received,
    ];
    const filterColors = [
      AppColors.primary,
      AppColors.error,
      AppColors.secondary,
      AppColors.primaryLight,
    ];

    return PreferredSize(
      preferredSize: const Size.fromHeight(48),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.paddingLg,
          vertical: AppDimensions.paddingXs,
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final segmentWidth = constraints.maxWidth / labels.length;

            return Stack(
              children: [
                // Sliding indicator
                AnimatedContainer(
                  duration: AppAnimations.durationNormal,
                  curve: AppAnimations.defaultCurve,
                  margin: EdgeInsets.only(
                    left: _tabController.index * segmentWidth,
                  ),
                  width: segmentWidth,
                  height: 40,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        filterColors[_tabController.index],
                        filterColors[_tabController.index]
                            .withValues(alpha: 0.7),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(
                      AppDimensions.radiusMd,
                    ),
                  ),
                ),
                // Tab buttons
                Row(
                  children: List.generate(labels.length, (index) {
                    final isSelected = _tabController.index == index;
                    return Expanded(
                      child: GestureDetector(
                        onTap: () {
                          _tabController.animateTo(index);
                        },
                        behavior: HitTestBehavior.opaque,
                        child: Container(
                          height: 40,
                          alignment: Alignment.center,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                icons[index],
                                size: AppDimensions.iconSm,
                                color: isSelected
                                    ? Colors.white
                                    : context.colorScheme.onSurfaceVariant,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                labels[index],
                                style: TextStyle(
                                  color: isSelected
                                      ? Colors.white
                                      : context
                                          .colorScheme.onSurfaceVariant,
                                  fontWeight: isSelected
                                      ? FontWeight.w600
                                      : FontWeight.w400,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// The filtered call list with swipe-to-delete.
class _CallList extends StatelessWidget {
  const _CallList({
    super.key,
    required this.calls,
    required this.filter,
  });

  final List<Call> calls;
  final CallFilter filter;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.only(
        bottom: AppDimensions.paddingXxl,
      ),
      itemCount: calls.length,
      itemBuilder: (context, index) {
        final call = calls[index];
        return _CallItem(
          call: call,
          filter: filter,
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
    );
  }
}

/// Individual call history item.
class _CallItem extends StatelessWidget {
  const _CallItem({
    required this.call,
    required this.filter,
  });

  final Call call;
  final CallFilter filter;

  bool get _isMissed => call.isMissed;
  bool get _isOutgoing => call.callerId != call.receiverId; // Simplified

  IconData get _callTypeIcon {
    if (_isMissed) return Icons.call_missed;
    if (_isOutgoing) return Icons.call_made;
    return Icons.call_received;
  }

  Color get _callTypeColor {
    if (_isMissed) return AppColors.error;
    if (_isOutgoing) return AppColors.secondary;
    return AppColors.primaryLight;
  }

  @override
  Widget build(BuildContext context) {
    return Slidable(
      endActionPane: ActionPane(
        motion: const ScrollMotion(),
        extentRatio: 0.2,
        children: [
          SlidableAction(
            onPressed: (_) {
              // TODO: Delete call from history
            },
            backgroundColor: AppColors.error,
            foregroundColor: Colors.white,
            icon: Icons.delete,
            label: 'Delete',
            borderRadius: const BorderRadius.horizontal(
              left: Radius.circular(AppDimensions.radiusMd),
            ),
          ),
        ],
      ),
      child: ListTile(
        leading: Stack(
          clipBehavior: Clip.none,
          children: [
            ProfileAvatar(
              name: _isOutgoing ? 'User' : 'Contact',
              size: AvatarSize.md,
              showOnlineIndicator: true,
              isOnline: false,
            ),
            // Call type icon overlay
            Positioned(
              right: -2,
              bottom: -2,
              child: Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: _callTypeColor,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: context.scaffoldBackgroundColor,
                    width: 1.5,
                  ),
                ),
                child: Icon(
                  _callTypeIcon,
                  size: 10,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
        title: Text(
          _isOutgoing ? 'Contact Name' : 'Caller Name',
          style: context.textTheme.bodyMedium?.copyWith(
            color: _isMissed ? AppColors.error : null,
            fontWeight: _isMissed ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
        subtitle: Row(
          children: [
            Icon(
              call.type == CallType.video ? Icons.videocam : Icons.phone,
              size: AppDimensions.iconSm,
              color: _callTypeColor,
            ),
            const SizedBox(width: 4),
            Text(
              call.duration != null
                  ? DateFormatter.formatCallDuration(call.duration!)
                  : (_isMissed ? 'Missed' : 'No answer'),
              style: context.textTheme.bodySmall?.copyWith(
                color: context.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              DateFormatter.formatRelativeTime(call.createdAt),
              style: context.textTheme.bodySmall?.copyWith(
                color: context.colorScheme.onSurfaceVariant,
                fontSize: 11,
              ),
            ),
            const SizedBox(height: 4),
            _QuickCallBackButton(call: call),
          ],
        ),
        onTap: () {
          // TODO: Navigate to call detail or initiate callback
        },
      ),
    );
  }
}

/// Quick call-back button with pulse animation.
class _QuickCallBackButton extends StatelessWidget {
  const _QuickCallBackButton({required this.call});

  final Call call;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // TODO: Initiate call
      },
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.12),
          shape: BoxShape.circle,
        ),
        child: Icon(
          call.type == CallType.video ? Icons.videocam : Icons.phone,
          size: AppDimensions.iconSm,
          color: AppColors.primary,
        ),
      ),
    )
        .animate(onPlay: (c) => c.repeat())
        .scale(
          begin: const Offset(1.0, 1.0),
          end: const Offset(1.15, 1.15),
          duration: 800.ms,
          curve: Curves.easeInOut,
        )
        .then()
        .scale(
          begin: const Offset(1.15, 1.15),
          end: const Offset(1.0, 1.0),
          duration: 800.ms,
          curve: Curves.easeInOut,
        );
  }
}

/// Empty state with phone illustration.
class _EmptyCallHistory extends StatelessWidget {
  const _EmptyCallHistory({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.paddingXxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Phone illustration
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.primary.withValues(alpha: 0.1),
                    AppColors.secondary.withValues(alpha: 0.1),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.phone_android,
                size: 56,
                color: AppColors.primary.withValues(alpha: 0.5),
              ),
            )
                .animate(onPlay: (c) => c.repeat())
                .moveY(
                  begin: 0,
                  end: -8,
                  duration: 2000.ms,
                  curve: Curves.easeInOut,
                )
                .then()
                .moveY(
                  begin: -8,
                  end: 0,
                  duration: 2000.ms,
                  curve: Curves.easeInOut,
                ),
            const SizedBox(height: AppDimensions.paddingXl),
            Text(
              'No calls yet',
              style: context.textTheme.titleMedium?.copyWith(
                color: context.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: AppDimensions.paddingSm),
            Text(
              'Your call history will appear here.\nStart a conversation with a call!',
              style: context.textTheme.bodyMedium?.copyWith(
                color: context.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
