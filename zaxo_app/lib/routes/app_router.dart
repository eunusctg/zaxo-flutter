import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/constants/app_animations.dart';

/// Zaxo app router built with [GoRouter].
///
/// Routes:
/// - `/splash`          → SplashScreen
/// - `/onboarding`      → OnboardingScreen
/// - `/auth`            → AuthScreen (sign in / sign up)
/// - `/home`            → HomeScreen (bottom nav: Chats, Status, Calls, Settings)
/// - `/chat/:chatId`    → ChatScreen
/// - `/call/audio/:chatId` → AudioCallScreen
/// - `/call/video/:chatId` → VideoCallScreen
/// - `/status/view/:userId` → StatusViewScreen
/// - `/settings`        → SettingsScreen
/// - `/profile`         → ProfileScreen
class AppRouter {
  AppRouter._();

  /// Global navigator keys used for shell routing (bottom nav).
  static final _rootNavigatorKey = GlobalKey<NavigatorState>();

  static final GoRouter router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/splash',
    debugLogDiagnostics: true,
    routes: [
      // ── Splash ────────────────────────────────────────
      GoRoute(
        path: '/splash',
        name: 'splash',
        pageBuilder: (context, state) => _slideFadePage(
          state: state,
          child: const _PlaceholderScreen(title: 'Splash Screen'),
        ),
      ),

      // ── Onboarding ────────────────────────────────────
      GoRoute(
        path: '/onboarding',
        name: 'onboarding',
        pageBuilder: (context, state) => _slideFadePage(
          state: state,
          child: const _PlaceholderScreen(title: 'Onboarding Screen'),
        ),
      ),

      // ── Auth ──────────────────────────────────────────
      GoRoute(
        path: '/auth',
        name: 'auth',
        pageBuilder: (context, state) => _slideFadePage(
          state: state,
          child: const _PlaceholderScreen(title: 'Auth Screen'),
        ),
      ),

      // ── Home (with bottom navigation) ─────────────────
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return _PlaceholderScreen(
            title: 'Home Screen',
            navigationShell: navigationShell,
          );
        },
        branches: [
          // Chats tab
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                name: 'chats',
                builder: (context, state) => const _PlaceholderScreen(
                  title: 'Chats',
                  tabIndex: 0,
                ),
              ),
            ],
          ),
          // Status tab
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/status',
                name: 'status',
                builder: (context, state) => const _PlaceholderScreen(
                  title: 'Status',
                  tabIndex: 1,
                ),
              ),
            ],
          ),
          // Calls tab
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/calls',
                name: 'calls',
                builder: (context, state) => const _PlaceholderScreen(
                  title: 'Calls',
                  tabIndex: 2,
                ),
              ),
            ],
          ),
          // Settings tab
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/settings',
                name: 'settings',
                builder: (context, state) => const _PlaceholderScreen(
                  title: 'Settings',
                  tabIndex: 3,
                ),
              ),
            ],
          ),
        ],
      ),

      // ── Chat detail ───────────────────────────────────
      GoRoute(
        path: '/chat/:chatId',
        name: 'chat',
        pageBuilder: (context, state) {
          final chatId = state.pathParameters['chatId'] ?? '';
          return _slideFadePage(
            state: state,
            child: _PlaceholderScreen(title: 'Chat $chatId'),
          );
        },
      ),

      // ── Audio call ────────────────────────────────────
      GoRoute(
        path: '/call/audio/:chatId',
        name: 'audioCall',
        pageBuilder: (context, state) {
          final chatId = state.pathParameters['chatId'] ?? '';
          return _slideFadePage(
            state: state,
            child: _PlaceholderScreen(title: 'Audio Call $chatId'),
          );
        },
      ),

      // ── Video call ────────────────────────────────────
      GoRoute(
        path: '/call/video/:chatId',
        name: 'videoCall',
        pageBuilder: (context, state) {
          final chatId = state.pathParameters['chatId'] ?? '';
          return _slideFadePage(
            state: state,
            child: _PlaceholderScreen(title: 'Video Call $chatId'),
          );
        },
      ),

      // ── Status view ───────────────────────────────────
      GoRoute(
        path: '/status/view/:userId',
        name: 'statusView',
        pageBuilder: (context, state) {
          final userId = state.pathParameters['userId'] ?? '';
          return _slideFadePage(
            state: state,
            child: _PlaceholderScreen(title: 'Status View $userId'),
          );
        },
      ),

      // ── Profile ───────────────────────────────────────
      GoRoute(
        path: '/profile',
        name: 'profile',
        pageBuilder: (context, state) => _slideFadePage(
          state: state,
          child: const _PlaceholderScreen(title: 'Profile Screen'),
        ),
      ),
    ],

    // ── Error page ──────────────────────────────────────
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Color(0xFFEF4444)),
            const SizedBox(height: 16),
            Text(
              'Page not found',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Text(
              state.error?.toString() ?? 'Unknown error',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () => context.go('/home'),
              child: const Text('Go Home'),
            ),
          ],
        ),
      ),
    ),
  );

  // ── Custom page transition (slide + fade) ──────────────

  static CustomTransitionPage<void> _slideFadePage({
    required GoRouterState state,
    required Widget child,
  }) {
    return CustomTransitionPage<void>(
      key: state.pageKey,
      child: child,
      transitionDuration: AppAnimations.pageTransitionDuration,
      reverseTransitionDuration: AppAnimations.pageTransitionDuration,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final curvedAnimation = CurvedAnimation(
          parent: animation,
          curve: AppAnimations.pageTransitionCurve,
          reverseCurve: AppAnimations.pageTransitionCurve,
        );

        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0.08, 0),
            end: Offset.zero,
          ).animate(curvedAnimation),
          child: FadeTransition(
            opacity: CurvedAnimation(
              parent: animation,
              curve: AppAnimations.defaultCurve,
            ),
            child: child,
          ),
        );
      },
    );
  }
}

// ── Placeholder screen (will be replaced by actual screens) ──

/// Temporary placeholder screen used until real screens are implemented.
/// Each real screen will be swapped in when its feature branch is ready.
class _PlaceholderScreen extends StatelessWidget {
  const _PlaceholderScreen({
    required this.title,
    this.tabIndex,
    this.navigationShell,
  });

  final String title;
  final int? tabIndex;
  final StatefulNavigationShell? navigationShell;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // If this is a shell route (bottom nav), wrap with the navigation shell
    if (navigationShell != null) {
      return Scaffold(
        body: navigationShell,
        bottomNavigationBar: NavigationBar(
          selectedIndex: navigationShell!.currentIndex,
          onDestinationSelected: (index) {
            navigationShell!.goBranch(
              index,
              initialLocation: index == navigationShell!.currentIndex,
            );
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.chat_bubble_outline),
              selectedIcon: Icon(Icons.chat_bubble),
              label: 'Chats',
            ),
            NavigationDestination(
              icon: Icon(Icons.circle_outlined),
              selectedIcon: Icon(Icons.circle),
              label: 'Status',
            ),
            NavigationDestination(
              icon: Icon(Icons.call_outlined),
              selectedIcon: Icon(Icons.call),
              label: 'Calls',
            ),
            NavigationDestination(
              icon: Icon(Icons.settings_outlined),
              selectedIcon: Icon(Icons.settings),
              label: 'Settings',
            ),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        leading: Navigator.canPop(context)
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => context.pop(),
              )
            : null,
      ),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.construction,
              size: 48,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: theme.textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Screen coming soon',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
