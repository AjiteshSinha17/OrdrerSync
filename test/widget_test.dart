import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test_app/core/config/injection_container.dart';
import 'package:test_app/core/database/hive_service.dart';
import 'package:test_app/core/services/network_manager.dart';
import 'package:test_app/core/services/theme_service.dart';
import 'package:test_app/features/orders/presentation/bloc/orders_bloc.dart';
import 'package:test_app/features/orders/presentation/bloc/orders_event.dart';
import 'package:test_app/features/orders/presentation/bloc/orders_state.dart';
import 'package:test_app/features/sync/data/services/queue_processor.dart';
import 'package:test_app/features/sync/data/services/sync_scheduler.dart';
import 'package:test_app/main.dart';

class MockBox extends Mock implements Box<dynamic> {}

class MockOrdersBloc extends MockBloc<OrdersEvent, OrdersState>
    implements OrdersBloc {}

class MockHiveService extends Mock implements HiveService {}

class MockNetworkManager extends ChangeNotifier implements NetworkManager {
  @override
  NetworkState get state => NetworkState.online;
  @override
  bool get isOnline => true;
  @override
  bool get isOffline => false;
  @override
  bool get isSyncing => false;
  @override
  Stream<NetworkState> get onStateChanged => const Stream.empty();

  @override
  void setSyncing(bool syncing) {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class MockQueueProcessor extends ChangeNotifier implements QueueProcessor {
  @override
  bool get isProcessing => false;
  @override
  SyncProgress get progress => const SyncProgress.idle();

  @override
  Future<void> processQueue() async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class MockSyncScheduler extends Mock implements SyncScheduler {}

void main() {
  late MockBox mockSettingsBox;
  late MockBox mockConflictsBox;
  late MockOrdersBloc mockOrdersBloc;
  late MockNetworkManager mockNetworkManager;
  late MockQueueProcessor mockQueueProcessor;
  late MockSyncScheduler mockSyncScheduler;
  late MockHiveService mockHiveService;

  setUp(() {
    sl.reset();

    mockSettingsBox = MockBox();
    mockConflictsBox = MockBox();
    mockOrdersBloc = MockOrdersBloc();
    mockNetworkManager = MockNetworkManager();
    mockQueueProcessor = MockQueueProcessor();
    mockSyncScheduler = MockSyncScheduler();
    mockHiveService = MockHiveService();

    when(
      () => mockSettingsBox.get(
        any<dynamic>(),
        defaultValue: any<dynamic>(named: 'defaultValue'),
      ),
    ).thenReturn('system');
    when(() => mockHiveService.settingsBox).thenReturn(mockSettingsBox);
    when(() => mockHiveService.conflictsBox).thenReturn(mockConflictsBox);
    when(() => mockConflictsBox.values).thenReturn([]);
    when(
      () => mockConflictsBox.watch(),
    ).thenAnswer((_) => const Stream.empty());

    when(
      () => mockOrdersBloc.state,
    ).thenReturn(const OrdersLoaded(orders: [], hasReachedMax: true));

    sl
      ..registerLazySingleton<Box<dynamic>>(() => mockSettingsBox)
      ..registerLazySingleton<HiveService>(() => mockHiveService)
      ..registerLazySingleton<ThemeService>(() => ThemeService(sl()))
      ..registerLazySingleton<NetworkManager>(() => mockNetworkManager)
      ..registerLazySingleton<QueueProcessor>(() => mockQueueProcessor)
      ..registerLazySingleton<SyncScheduler>(() => mockSyncScheduler)
      ..registerFactory<OrdersBloc>(() => mockOrdersBloc);
  });

  testWidgets('OrderSyncApp smoke test - Splash to Dashboard navigation', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const OrderSyncApp());

    expect(find.text('OrderSync'), findsOneWidget);
    expect(find.text('Enterprise Logistics Engine'), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Enterprise Order Operations'), findsOneWidget);
  });
}
