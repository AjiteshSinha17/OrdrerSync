import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test_app/features/orders/data/datasources/order_local_data_source.dart';
import 'package:test_app/features/orders/data/datasources/order_remote_data_source.dart';
import 'package:test_app/features/orders/data/models/order_model.dart';
import 'package:test_app/features/sync/conflict/data/models/conflict_item_model.dart';
import 'package:test_app/features/sync/conflict/data/repositories/conflict_repository_impl.dart';
import 'package:test_app/features/sync/conflict/services/conflict_detector.dart';
import 'package:test_app/features/sync/conflict/services/conflict_logger.dart';
import 'package:test_app/features/sync/data/datasources/queue_local_data_source.dart';
import 'package:test_app/features/sync/data/models/queue_item_model.dart';

class MockOrderRemoteDataSource extends Mock implements OrderRemoteDataSource {}

class MockOrderLocalDataSource extends Mock implements OrderLocalDataSource {}

class MockQueueLocalDataSource extends Mock implements QueueLocalDataSource {}

class MockConflictLogger extends Mock implements ConflictLogger {}

class MockBox extends Mock implements Box<dynamic> {}

class MockOrderModel extends Fake implements OrderModel {
  MockOrderModel({
    required this.status,
    required this.version,
    required this.updatedAt,
  });
  @override
  final String status;
  @override
  final int version;
  @override
  final DateTime updatedAt;
}

void main() {
  setUpAll(() {
    registerFallbackValue(
      QueueItemModel(
        id: '1',
        entityId: 'ord-123',
        entityType: 'ORDER',
        operation: 'UPDATE',
        payload: const {},
        createdAt: DateTime.now(),
      ),
    );
    final dummyOrder = MockOrderModel(
      status: 'Delivered',
      version: 1,
      updatedAt: DateTime.now(),
    );
    registerFallbackValue(dummyOrder);
    registerFallbackValue(
      ConflictItemModel(
        id: '1',
        orderId: 'ord-123',
        localOrder: dummyOrder,
        serverOrder: dummyOrder,
        localVersion: 1,
        serverVersion: 1,
        localUpdatedAt: DateTime.now(),
        serverUpdatedAt: DateTime.now(),
        detectedAt: DateTime.now(),
        status: 'PENDING',
      ),
    );
  });

  group('ConflictDetector Tests', () {
    const detector = ConflictDetector();

    test(
      'should detect conflict when versions mismatch and server is updated after local',
      () {
        final local = MockOrderModel(
          status: 'Packed',
          version: 1,
          updatedAt: DateTime.now().subtract(const Duration(hours: 2)),
        );
        final server = MockOrderModel(
          status: 'OutForDelivery',
          version: 2,
          updatedAt: DateTime.now().subtract(const Duration(hours: 1)),
        );

        final hasConflict = detector.detectConflict(local, server);
        expect(hasConflict, true);
      },
    );

    test('should NOT detect conflict if server is NOT updated after local', () {
      final local = MockOrderModel(
        status: 'Delivered',
        version: 2,
        updatedAt: DateTime.now(),
      );
      final server = MockOrderModel(
        status: 'Packed',
        version: 1,
        updatedAt: DateTime.now().subtract(const Duration(hours: 1)),
      );

      final hasConflict = detector.detectConflict(local, server);
      expect(hasConflict, false);
    });
  });

  group('ConflictRepositoryImpl Tests', () {
    late MockOrderRemoteDataSource mockRemoteDataSource;
    late MockOrderLocalDataSource mockLocalDataSource;
    late MockQueueLocalDataSource mockQueueLocalDataSource;
    late MockConflictLogger mockConflictLogger;
    late MockBox mockConflictsBox;
    late ConflictRepositoryImpl repository;

    setUp(() {
      mockRemoteDataSource = MockOrderRemoteDataSource();
      mockLocalDataSource = MockOrderLocalDataSource();
      mockQueueLocalDataSource = MockQueueLocalDataSource();
      mockConflictLogger = MockConflictLogger();
      mockConflictsBox = MockBox();

      repository = ConflictRepositoryImpl(
        remoteDataSource: mockRemoteDataSource,
        localDataSource: mockLocalDataSource,
        queueLocalDataSource: mockQueueLocalDataSource,
        conflictLogger: mockConflictLogger,
        conflictsBox: mockConflictsBox,
      );
    });

    test(
      'resolveKeepServer should save server order to local database, clear queue items, and log action',
      () async {
        // Arrange
        final localOrder = MockOrderModel(
          status: 'Delivered',
          version: 1,
          updatedAt: DateTime.now(),
        );
        final serverOrder = MockOrderModel(
          status: 'Packed',
          version: 2,
          updatedAt: DateTime.now(),
        );

        final conflict = ConflictItemModel(
          id: 'conf-123',
          orderId: 'ord-123',
          localOrder: localOrder,
          serverOrder: serverOrder,
          localVersion: 1,
          serverVersion: 2,
          localUpdatedAt: localOrder.updatedAt,
          serverUpdatedAt: serverOrder.updatedAt,
          detectedAt: DateTime.now(),
          status: 'PENDING',
        );

        when(
          () => mockLocalDataSource.saveOrder(serverOrder),
        ).thenAnswer((_) async => {});
        when(() => mockQueueLocalDataSource.getPending()).thenAnswer(
          (_) async => [
            QueueItemModel(
              id: 'q-1',
              entityId: 'ord-123',
              entityType: 'ORDER',
              operation: 'UPDATE',
              payload: const {},
              createdAt: DateTime.now(),
            ),
          ],
        );
        when(
          () => mockQueueLocalDataSource.remove('q-1'),
        ).thenAnswer((_) async => {});
        when(
          () => mockConflictsBox.put(any<dynamic>(), any()),
        ).thenAnswer((_) async => {});
        when(
          () => mockConflictLogger.logConflict(
            orderId: any(named: 'orderId'),
            action: any(named: 'action'),
            oldVersion: any(named: 'oldVersion'),
            newVersion: any(named: 'newVersion'),
            decision: any(named: 'decision'),
            durationMs: any(named: 'durationMs'),
          ),
        ).thenAnswer((_) async => {});

        // Act
        await repository.resolveKeepServer(conflict);

        // Assert
        verify(() => mockLocalDataSource.saveOrder(serverOrder)).called(1);
        verify(() => mockQueueLocalDataSource.remove('q-1')).called(1);
        verify(() => mockConflictsBox.put('conf-123', any())).called(1);
        verify(
          () => mockConflictLogger.logConflict(
            orderId: 'ord-123',
            action: 'KEEP_SERVER',
            oldVersion: 1,
            newVersion: 2,
            decision: 'Keep Server',
            durationMs: any(named: 'durationMs'),
          ),
        ).called(1);
      },
    );
  });
}
