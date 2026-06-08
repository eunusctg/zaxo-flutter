/// Dependency Injection container for the Zaxo app.
/// Uses [GetIt] as a service locator.
library;

import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:zaxo/data/datasources/local/hive_datasource.dart';
import 'package:zaxo/data/datasources/remote/api_datasource.dart';

/// Global service locator instance.
final sl = GetIt.instance;

/// Initialize all dependencies.
Future<void> setup() async {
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

  // API data source
  sl.registerLazySingleton<ApiDataSource>(
    () => ApiDataSource(dio: sl<Dio>()),
  );

  // Hive local data source
  final hiveDataSource = HiveDataSource();
  await hiveDataSource.init();
  sl.registerLazySingleton<HiveDataSource>(() => hiveDataSource);
}

/// Dispose all registered singletons.
Future<void> dispose() async {
  await sl<HiveDataSource>().dispose();
  await sl.reset();
}
