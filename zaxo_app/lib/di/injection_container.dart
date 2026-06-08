/// Dependency Injection container for the Zaxo app.
///
/// Uses [GetIt] as a service locator to register and resolve dependencies.
/// Call [setup()] in main.dart before running the app.
///
/// Registration order matters:
///   1. External packages (Dio, Firebase, Hive)
///   2. Data sources
///   3. Repositories
///   4. BLoCs (factories – new instance per request)
library;

import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:get_it/get_it.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:hive/hive.dart';

import 'package:zaxo/data/datasources/local/hive_datasource.dart';
import 'package:zaxo/data/datasources/remote/api_datasource.dart';
import 'package:zaxo/data/datasources/remote/firebase_datasource.dart';
import 'package:zaxo/data/repositories/chat_repository_impl.dart';
import 'package:zaxo/data/repositories/message_repository_impl.dart';
import 'package:zaxo/domain/repositories/call_repository.dart';
import 'package:zaxo/domain/repositories/chat_repository.dart';
import 'package:zaxo/domain/repositories/message_repository.dart';
import 'package:zaxo/domain/repositories/status_repository.dart';
import 'package:zaxo/domain/repositories/user_repository.dart';
import 'package:zaxo/presentation/blocs/auth/auth_bloc.dart';
import 'package:zaxo/presentation/blocs/call/call_bloc.dart';
import 'package:zaxo/presentation/blocs/chat/chat_bloc.dart';
import 'package:zaxo/presentation/blocs/message/message_bloc.dart';
import 'package:zaxo/presentation/blocs/status/status_bloc.dart';

/// Global service locator instance.
final sl = GetIt.instance;

/// Initialize all dependencies. Must be called once in main.dart before
/// `runApp()`.
///
/// Example:
/// ```dart
/// void main() async {
///   WidgetsFlutterBinding.ensureInitialized();
///   await Hive.initFlutter();
///   await setup();
///   runApp(const ZaxoApp());
/// }
/// ```
Future<void> setup() async {
  // ─── 1. External Packages ──────────────────────────────────────────────

  // Dio HTTP client
  sl.registerLazySingleton<Dio>(
    () => Dio(
      BaseOptions(
        baseUrl: ApiDataSource.baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        sendTimeout: const Duration(seconds: 30),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    ),
  );

  // Firebase Auth
  sl.registerLazySingleton<firebase_auth.FirebaseAuth>(
    () => firebase_auth.FirebaseAuth.instance,
  );

  // Google Sign-In
  sl.registerLazySingleton<GoogleSignIn>(
    () => GoogleSignIn(),
  );

  // ─── 2. Data Sources ───────────────────────────────────────────────────

  // API data source (REST)
  sl.registerLazySingleton<ApiDataSource>(
    () => ApiDataSource(dio: sl<Dio>()),
  );

  // Firebase data source (real-time)
  // NOTE: FirebaseDataSource is abstract. A concrete implementation
  // (e.g. FirebaseDataSourceImpl) must be provided. Register it here
  // once implemented. For now, we register a placeholder that will be
  // overridden when the concrete implementation is available.
  sl.registerLazySingleton<FirebaseDataSource>(
    () => _PlaceholderFirebaseDataSource(),
  );

  // Hive local data source (cache)
  final hiveDataSource = HiveDataSource();
  await hiveDataSource.init();
  sl.registerLazySingleton<HiveDataSource>(() => hiveDataSource);

  // ─── 3. Repositories ──────────────────────────────────────────────────

  // Chat repository
  sl.registerLazySingleton<ChatRepository>(
    () => ChatRepositoryImpl(
      apiDataSource: sl<ApiDataSource>(),
      firebaseDataSource: sl<FirebaseDataSource>(),
      hiveDataSource: sl<HiveDataSource>(),
    ),
  );

  // Message repository
  sl.registerLazySingleton<MessageRepository>(
    () => MessageRepositoryImpl(
      apiDataSource: sl<ApiDataSource>(),
      firebaseDataSource: sl<FirebaseDataSource>(),
      hiveDataSource: sl<HiveDataSource>(),
    ),
  );

  // NOTE: The following repositories are abstract interfaces that need
  // concrete implementations. Register them here once the impl classes
  // are created. For now, we register placeholder implementations so
  // the DI container is complete and the app can compile.

  // User repository
  sl.registerLazySingleton<UserRepository>(
    () => _PlaceholderUserRepository(),
  );

  // Call repository
  sl.registerLazySingleton<CallRepository>(
    () => _PlaceholderCallRepository(),
  );

  // Status repository
  sl.registerLazySingleton<StatusRepository>(
    () => _PlaceholderStatusRepository(),
  );

  // ─── 4. BLoCs (Factories – new instance per request) ───────────────────

  // Auth BLoC
  sl.registerFactory<AuthBloc>(
    () => AuthBloc(
      firebaseDataSource: sl<FirebaseDataSource>(),
      firebaseAuth: sl<firebase_auth.FirebaseAuth>(),
      googleSignIn: sl<GoogleSignIn>(),
    ),
  );

  // Chat BLoC
  sl.registerFactory<ChatBloc>(
    () => ChatBloc(
      chatRepository: sl<ChatRepository>(),
    ),
  );

  // Message BLoC
  sl.registerFactory<MessageBloc>(
    () => MessageBloc(
      messageRepository: sl<MessageRepository>(),
    ),
  );

  // Call BLoC
  sl.registerFactory<CallBloc>(
    () => CallBloc(
      callRepository: sl<CallRepository>(),
      userRepository: sl<UserRepository>(),
    ),
  );

  // Status BLoC
  sl.registerFactory<StatusBloc>(
    () => StatusBloc(
      statusRepository: sl<StatusRepository>(),
    ),
  );
}

/// Disposes all registered singletons and cleans up resources.
/// Call this when the app is being terminated.
Future<void> dispose() async {
  // Dispose Hive data source
  await sl<HiveDataSource>().dispose();

  // Reset GetIt
  await sl.reset();
}

// ═══════════════════════════════════════════════════════════════════════════
// PLACEHOLDER IMPLEMENTATIONS
//
// These are temporary stubs that allow the DI container to be complete.
// Replace them with real implementations as they are developed.
// ═══════════════════════════════════════════════════════════════════════════

/// Placeholder [FirebaseDataSource] implementation.
///
/// TODO: Replace with a concrete implementation that wraps Firebase
/// Firestore and Firebase Auth operations. The implementation should
/// reside in `lib/data/datasources/remote/firebase_datasource_impl.dart`.
class _PlaceholderFirebaseDataSource implements FirebaseDataSource {
  @override
  firebase_auth.User? get currentUser => null;

  @override
  Future<void> createUserDocument(user) async {
    // TODO: Implement with Firestore
  }

  @override
  Future<void> updateUserOnlineStatus(String userId, {required bool isOnline}) async {
    // TODO: Implement with Firestore
  }

  @override
  Future<dynamic> getUserDocument(String userId) async {
    // TODO: Implement with Firestore
    return null;
  }

  @override
  Future<List> fetchParticipants(List<String> userIds) async {
    // TODO: Implement with Firestore
    return [];
  }

  @override
  Stream<List> chatsStream(String userId) {
    // TODO: Implement with Firestore snapshots
    return Stream.value([]);
  }

  @override
  Future<void> createChat({
    required List<String> participantIds,
    required bool isGroup,
    String? groupName,
  }) async {
    // TODO: Implement with Firestore
  }

  @override
  Future<void> deleteChat(String chatId) async {
    // TODO: Implement with Firestore
  }

  @override
  Future<void> archiveChat(String chatId) async {
    // TODO: Implement with Firestore
  }

  @override
  Future<void> pinChat(String chatId) async {
    // TODO: Implement with Firestore
  }

  @override
  Stream<List> messagesStream(String chatId) {
    // TODO: Implement with Firestore snapshots
    return Stream.value([]);
  }

  @override
  Future<dynamic> sendMessage(String chatId, Map<String, dynamic> messageData) async {
    // TODO: Implement with Firestore
    return null;
  }

  @override
  Future<void> deleteMessage(String chatId, String messageId) async {
    // TODO: Implement with Firestore
  }

  @override
  Future<void> toggleStarMessage(String chatId, String messageId, bool isStarred) async {
    // TODO: Implement with Firestore
  }

  @override
  Future<void> updateMessageStatus(String chatId, String messageId, String status) async {
    // TODO: Implement with Firestore
  }
}

/// Placeholder [UserRepository] implementation.
///
/// TODO: Replace with a concrete implementation that delegates to
/// ApiDataSource and/or FirebaseDataSource.
class _PlaceholderUserRepository implements UserRepository {
  @override
  Future<dynamic> getUserById(String userId) async {
    // TODO: Implement
    throw UnimplementedError('UserRepository.getUserById not implemented');
  }

  @override
  Future<List> getContacts() async {
    // TODO: Implement
    return [];
  }

  @override
  Future<List> searchUsers(String query) async {
    // TODO: Implement
    return [];
  }

  @override
  Future<void> updateProfile(user) async {
    // TODO: Implement
    throw UnimplementedError('UserRepository.updateProfile not implemented');
  }
}

/// Placeholder [CallRepository] implementation.
///
/// TODO: Replace with a concrete implementation that delegates to
/// ApiDataSource and/or FirebaseDataSource for Agora call signaling.
class _PlaceholderCallRepository implements CallRepository {
  @override
  Future<dynamic> createCall({required String receiverId, required type}) async {
    // TODO: Implement
    throw UnimplementedError('CallRepository.createCall not implemented');
  }

  @override
  Future<void> acceptCall({required String callId}) async {
    // TODO: Implement
  }

  @override
  Future<void> rejectCall({required String callId}) async {
    // TODO: Implement
  }

  @override
  Future<void> endCall({required String callId, required int duration}) async {
    // TODO: Implement
  }

  @override
  Future<List> getCallHistory() async {
    // TODO: Implement
    return [];
  }
}

/// Placeholder [StatusRepository] implementation.
///
/// TODO: Replace with a concrete implementation that delegates to
/// ApiDataSource and/or FirebaseDataSource.
class _PlaceholderStatusRepository implements StatusRepository {
  @override
  Future<List> getStatuses() async {
    // TODO: Implement
    return [];
  }

  @override
  Future<List> getStatusesByUserId({required String userId}) async {
    // TODO: Implement
    return [];
  }

  @override
  Future<dynamic> createStatus({
    required type,
    required String content,
    String? mediaUrl,
    String? bgColor,
  }) async {
    // TODO: Implement
    throw UnimplementedError('StatusRepository.createStatus not implemented');
  }

  @override
  Future<void> markAsViewed({required String statusId}) async {
    // TODO: Implement
  }

  @override
  Future<void> deleteStatus({required String statusId}) async {
    // TODO: Implement
  }
}
