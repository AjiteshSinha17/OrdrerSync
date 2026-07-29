import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:hive/hive.dart';
import 'package:test_app/core/constants/api_constants.dart';
import 'package:test_app/core/constants/storage_constants.dart';
import 'package:test_app/core/database/hive_service.dart';
import 'package:test_app/core/network/api_client.dart';
import 'package:test_app/core/services/connectivity_service.dart';
import 'package:test_app/core/services/network_manager.dart';
import 'package:test_app/core/services/theme_service.dart';
import 'package:test_app/features/orders/data/datasources/order_local_data_source.dart';
import 'package:test_app/features/orders/data/datasources/order_remote_data_source.dart';
import 'package:test_app/features/orders/data/repositories/order_repository_impl.dart';
import 'package:test_app/features/orders/domain/repositories/order_repository.dart';
import 'package:test_app/features/orders/domain/usecases/get_order_details.dart';
import 'package:test_app/features/orders/domain/usecases/get_orders.dart';
import 'package:test_app/features/orders/domain/usecases/update_order_status.dart';
import 'package:test_app/features/orders/presentation/bloc/order_details_bloc.dart';
import 'package:test_app/features/orders/presentation/bloc/order_status_bloc.dart';
import 'package:test_app/features/orders/presentation/bloc/orders_bloc.dart';
import 'package:test_app/features/profile/data/datasources/profile_local_data_source.dart';
import 'package:test_app/features/profile/data/repositories/profile_repository_impl.dart';
import 'package:test_app/features/profile/domain/repositories/profile_repository.dart';
import 'package:test_app/features/profile/presentation/bloc/developer_bloc.dart';
import 'package:test_app/features/profile/presentation/bloc/notification_bloc.dart';
import 'package:test_app/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:test_app/features/profile/presentation/bloc/settings_bloc.dart';
import 'package:test_app/features/sync/conflict/data/repositories/conflict_repository_impl.dart';
import 'package:test_app/features/sync/conflict/domain/repositories/conflict_repository.dart';
import 'package:test_app/features/sync/conflict/presentation/bloc/conflict_bloc.dart';
import 'package:test_app/features/sync/conflict/services/conflict_detector.dart';
import 'package:test_app/features/sync/conflict/services/conflict_logger.dart';
import 'package:test_app/features/sync/data/datasources/queue_local_data_source.dart';
import 'package:test_app/features/sync/data/repositories/sync_repository_impl.dart';
import 'package:test_app/features/sync/data/services/queue_processor.dart';
import 'package:test_app/features/sync/data/services/retry_manager.dart';
import 'package:test_app/features/sync/data/services/sync_logger.dart';
import 'package:test_app/features/sync/data/services/sync_scheduler.dart';
import 'package:test_app/features/sync/domain/repositories/sync_repository.dart';

/// Global Service Locator instance.
final GetIt sl = GetIt.instance;

/// Configures and registers all global dependencies.
Future<void> initDI() async {
  // 1. Hive Database Service
  final hiveService = HiveService();
  await hiveService.init();
  await hiveService.openBoxes();
  sl.registerLazySingleton<HiveService>(() => hiveService);

  // Register open box references for DI convenience
  final settingsBox = Hive.box<dynamic>(StorageConstants.boxSettings);
  sl.registerLazySingleton<Box<dynamic>>(() => settingsBox);

  // 2. Theme Service (requires Settings Box)
  sl.registerLazySingleton<ThemeService>(() => ThemeService(sl()));

  // 3. Connectivity Service
  sl.registerLazySingleton<ConnectivityService>(ConnectivityService.new);

  // 4. Network Layer (Dio & ApiClient)
  sl.registerLazySingleton<Dio>(
    () => Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: const Duration(
          milliseconds: ApiConstants.connectTimeout,
        ),
        receiveTimeout: const Duration(
          milliseconds: ApiConstants.receiveTimeout,
        ),
      ),
    ),
  );
  sl.registerLazySingleton<ApiClient>(() => ApiClient(dio: sl()));

  // 5. Network Manager
  sl.registerLazySingleton<NetworkManager>(() => NetworkManager(sl()));

  // 6. DataSources
  sl.registerLazySingleton<OrderRemoteDataSource>(
    () => OrderRemoteDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<OrderLocalDataSource>(OrderLocalDataSourceImpl.new);
  sl.registerLazySingleton<QueueLocalDataSource>(QueueLocalDataSourceImpl.new);
  sl.registerLazySingleton<ProfileLocalDataSource>(
    () => ProfileLocalDataSourceImpl(settingsBox: sl()),
  );

  // 7. Repositories
  sl.registerLazySingleton<OrderRepository>(
    () => OrderRepositoryImpl(
      remoteDataSource: sl(),
      localDataSource: sl(),
      queueLocalDataSource: sl(),
      networkManager: sl(),
    ),
  );
  sl.registerLazySingleton<ProfileRepository>(
    () => ProfileRepositoryImpl(localDataSource: sl()),
  );

  // 8. Use Cases
  sl.registerLazySingleton<GetOrders>(() => GetOrders(sl()));
  sl.registerLazySingleton<GetOrderDetails>(() => GetOrderDetails(sl()));
  sl.registerLazySingleton<UpdateOrderStatus>(() => UpdateOrderStatus(sl()));

  // 9. Blocs
  sl.registerFactory<OrdersBloc>(() => OrdersBloc(getOrders: sl()));
  sl.registerFactory<OrderDetailsBloc>(
    () => OrderDetailsBloc(getOrderDetails: sl()),
  );
  sl.registerFactory<OrderStatusBloc>(
    () => OrderStatusBloc(updateOrderStatus: sl()),
  );
  sl.registerFactory<ProfileBloc>(() => ProfileBloc(repository: sl()));
  sl.registerFactory<SettingsBloc>(
    () => SettingsBloc(repository: sl(), themeService: sl()),
  );
  sl.registerFactory<DeveloperBloc>(DeveloperBloc.new);
  sl.registerFactory<NotificationBloc>(
    () => NotificationBloc(repository: sl()),
  );

  // 10. Sync engine components
  sl.registerLazySingleton<SyncLogger>(() => const SyncLogger());
  sl.registerLazySingleton<SyncRepository>(
    () => SyncRepositoryImpl(
      remoteDataSource: sl(),
      localDataSource: sl(),
      queueLocalDataSource: sl(),
    ),
  );
  sl.registerLazySingleton<RetryManager>(() => const RetryManager());

  sl.registerLazySingleton<QueueProcessor>(
    () => QueueProcessor(
      queueLocalDataSource: sl(),
      syncRepository: sl(),
      retryManager: sl(),
      syncLogger: sl(),
    ),
  );

  sl.registerLazySingleton<SyncScheduler>(
    () => SyncScheduler(networkManager: sl(), queueProcessor: sl()),
  );

  // 11. Conflict resolution components
  sl.registerLazySingleton<ConflictLogger>(() => const ConflictLogger());
  sl.registerLazySingleton<ConflictDetector>(() => const ConflictDetector());
  sl.registerLazySingleton<ConflictRepository>(
    () => ConflictRepositoryImpl(
      remoteDataSource: sl(),
      localDataSource: sl(),
      queueLocalDataSource: sl(),
      conflictLogger: sl(),
    ),
  );
  sl.registerFactory<ConflictBloc>(() => ConflictBloc(repository: sl()));

  // Start Sync Scheduler background connection listeners
  sl<SyncScheduler>().start();
}
