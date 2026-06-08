import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:zaxo/core/constants/app_colors.dart';
import 'package:zaxo/core/theme/app_theme.dart';
import 'package:zaxo/presentation/blocs/auth/auth_bloc.dart';
import 'package:zaxo/presentation/blocs/auth/auth_event.dart';
import 'package:zaxo/presentation/blocs/chat/chat_bloc.dart';
import 'package:zaxo/presentation/blocs/chat/chat_event.dart';
import 'package:zaxo/presentation/blocs/message/message_bloc.dart';
import 'package:zaxo/presentation/blocs/call/call_bloc.dart';
import 'package:zaxo/presentation/blocs/call/call_event.dart';
import 'package:zaxo/presentation/blocs/status/status_bloc.dart';
import 'package:zaxo/presentation/blocs/status/status_event.dart';
import 'package:zaxo/routes/app_router.dart';

class ZaxoApp extends StatelessWidget {
  const ZaxoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => AuthBloc()..add(const AuthStarted())),
        BlocProvider(create: (_) => ChatBloc()..add(const ChatStarted())),
        BlocProvider(create: (_) => MessageBloc()),
        BlocProvider(create: (_) => CallBloc()..add(const CallHistoryLoaded())),
        BlocProvider(create: (_) => StatusBloc()..add(const StatusLoadRequested())),
      ],
      child: MaterialApp.router(
        title: 'Zaxo',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme(),
        darkTheme: AppTheme.darkTheme(),
        themeMode: ThemeMode.dark,
        routerConfig: AppRouter.appRouter,
        builder: (context, child) {
          return MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.noScaling,
            ),
            child: child ?? const SizedBox.shrink(),
          );
        },
      ),
    );
  }
}
