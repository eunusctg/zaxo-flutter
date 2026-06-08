import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:get_it/get_it.dart';

import 'core/constants/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'routes/app_router.dart';

/// Global service locator instance.
final GetIt sl = GetIt.instance;

void main() async {
  // Ensure Flutter bindings are available before any async work.
  WidgetsFlutterBinding.ensureInitialized();

  // ── Firebase initialization ─────────────────────────────
  await Firebase.initializeApp();

  // Pass all uncaught Flutter errors to Crashlytics.
  if (!kDebugMode) {
    FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;
    // Pass all uncaught async errors to Crashlytics.
    PlatformDispatcher.instance.onError = (error, stack) {
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
      return true;
    };
  }

  // ── Analytics ───────────────────────────────────────────
  final analytics = FirebaseAnalytics.instance;
  sl.registerSingleton<FirebaseAnalytics>(analytics);

  // ── Hive initialization ─────────────────────────────────
  await Hive.initFlutter();

  // Open common boxes
  await Hive.openBox('settings');
  await Hive.openBox('auth');
  await Hive.openBox('cache');

  // ── Dependency injection setup ──────────────────────────
  // Repositories, data sources, and blocs will be registered
  // in their respective feature modules. The core registrations
  // are made here.
  await _setupDependencies();

  // ── System UI configuration ─────────────────────────────
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
      systemNavigationBarColor: AppColors.surface,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // ── Run app with BlocObserver ───────────────────────────
  runZonedGuarded(
    () => runApp(const ZaxoApp()),
    (error, stackTrace) {
      if (!kDebugMode) {
        FirebaseCrashlytics.instance.recordError(error, stackTrace, fatal: true);
      }
    },
  );
}

/// ── Dependency injection registration ────────────────────
Future<void> _setupDependencies() async {
  // Core services
  // sl.registerLazySingleton<ConnectivityService>(() => ConnectivityService());
  // sl.registerLazySingleton<WebSocketService>(() => WebSocketService());

  // Repositories
  // sl.registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl());
  // sl.registerLazySingleton<ChatRepository>(() => ChatRepositoryImpl());
  // sl.registerLazySingleton<MessageRepository>(() => MessageRepositoryImpl());
  // sl.registerLazySingleton<CallRepository>(() => CallRepositoryImpl());
  // sl.registerLazySingleton<StatusRepository>(() => StatusRepositoryImpl());
  // sl.registerLazySingleton<ContactRepository>(() => ContactRepositoryImpl());

  // External
  // sl.registerLazySingleton<Dio>(() => _createDio());
}

// ══════════════════════════════════════════════════════════
//  ZaxoApp — Root widget
// ══════════════════════════════════════════════════════════

class ZaxoApp extends StatelessWidget {
  const ZaxoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      // ── App metadata ───────────────────────────────────
      title: 'Zaxo',
      debugShowCheckedModeBanner: false,

      // ── Theme (dark by default) ────────────────────────
      theme: AppTheme.lightTheme(),
      darkTheme: AppTheme.darkTheme(),
      themeMode: ThemeMode.dark,

      // ── Router ─────────────────────────────────────────
      routerConfig: AppRouter.router,

      // ── Builder for global overlays ────────────────────
      builder: (context, child) {
        return BlocOverlay(
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }
}

// ══════════════════════════════════════════════════════════
//  BlocObserver — Logging and error tracking
// ══════════════════════════════════════════════════════════

class _ZaxoBlocObserver extends BlocObserver {
  @override
  void onChange(BlocBase<dynamic> bloc, Change<dynamic> change) {
    super.onChange(bloc, change);
    if (kDebugMode) {
      debugPrint('📝 ${bloc.runtimeType} $change');
    }
  }

  @override
  void onError(BlocBase<dynamic> bloc, Object error, StackTrace stackTrace) {
    super.onError(bloc, error, stackTrace);
    if (kDebugMode) {
      debugPrint('❌ ${bloc.runtimeType} $error');
    }
    if (!kDebugMode) {
      FirebaseCrashlytics.instance.recordError(
        error,
        stackTrace,
        reason: 'Bloc error in ${bloc.runtimeType}',
      );
    }
  }

  @override
  void onTransition(
    Bloc<dynamic, dynamic> bloc,
    Transition<dynamic, dynamic> transition,
  ) {
    super.onTransition(bloc, transition);
    if (kDebugMode) {
      debugPrint('🔄 ${bloc.runtimeType} ${transition.event.runtimeType}');
    }
  }
}

/// Wrapper that installs the [BlocObserver] for the widget subtree.
class BlocOverlay extends StatelessWidget {
  const BlocOverlay({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    // Initialize BlocObserver as a side-effect during first build.
    // Using a simple approach: set it once.
    Bloc.observer = _ZaxoBlocObserver();
    return child;
  }
}
