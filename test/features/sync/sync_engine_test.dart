import 'package:dartz/dartz.dart' hide Order;
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test_app/features/orders/data/datasources/order_local_data_source.dart';
import 'package:test_app/features/orders/data/datasources/order_remote_data_source.dart';
import 'package:test_app/features/orders/data/models/order_model.dart';
import 'package:test_app/features/sync/data/datasources/queue_local_data_source.dart';
import 'package:test_app/features/sync/data/models/queue_item_model.dart';
import 'package:test_app/features/sync/data/repositories/sync_repository_impl.dart';
import 'package:test_app/features/sync/data/services/queue_processor.dart';
import 'package:test_app/features/sync/data/services/retry_manager.dart';
import 'package:test_app/features/sync/data/services/sync_logger.dart';

class MockOrderRemoteDataSource extends Mock implements OrderRemoteDataSource {}

class MockOrderLocalDataSource extends Mock implements OrderLocalDataSource {}

class MockQueueLocalDataSource extends Mock implements QueueLocalDataSource {}

class MockSyncRepository extends Mock implements SyncRepositoryImpl {}

class MockSyncLogger extends Mock implements SyncLogger {}

class MockOrderModel extends Fake implements OrderModel {}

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
    registerFallbackValue(MockOrderModel());
  });

  group('RetryManager Tests', () {
    const retryManager = RetryManager();

    test(
      'should return correct Fibonacci-like delays based on retry count',
      () {
        expect(retryManager.getDelay(0), Duration.zero);
        expect(retryManager.getDelay(1), const Duration(seconds: 5));
        expect(retryManager.getDelay(2), const Duration(seconds: 15));
        expect(retryManager.getDelay(3), const Duration(seconds: 60));
        expect(retryManager.getDelay(4), const Duration(seconds: 60));
      },
    );

    test('should return correct retry eligibility threshold', () {
      expect(retryManager.shouldRetry(0), true);
      expect(retryManager.shouldRetry(4), true);
      expect(retryManager.shouldRetry(5), false);
    });
  });

  group('SyncRepositoryImpl Tests', () {
    late MockOrderRemoteDataSource mockRemoteDataSource;
    late MockOrderLocalDataSource mockLocalDataSource;
    late MockQueueLocalDataSource mockQueueLocalDataSource;
    late SyncRepositoryImpl syncRepository;
    late MockOrderModel mockOrderModel;

    setUp(() {
      mockRemoteDataSource = MockOrderRemoteDataSource();
      mockLocalDataSource = MockOrderLocalDataSource();
      mockQueueLocalDataSource = MockQueueLocalDataSource();
      mockOrderModel = MockOrderModel();

      syncRepository = SyncRepositoryImpl(
        remoteDataSource: mockRemoteDataSource,
        localDataSource: mockLocalDataSource,
        queueLocalDataSource: mockQueueLocalDataSource,
      );
    });

    test(
      'should successfully sync, update local cache, and remove item from queue',
      () async {
        // Arrange
        final queueItem = QueueItemModel(
          id: 'q-1',
          entityId: 'ord-123',
          entityType: 'ORDER',
          operation: 'UPDATE',
          payload: const {'id': 'ord-123', 'status': 'Delivered'},
          createdAt: DateTime.now(),
        );

        when(
          () => mockRemoteDataSource.updateOrderStatus('ord-123', 'Delivered'),
        ).thenAnswer((_) async => const {});
        when(
          () => mockRemoteDataSource.getOrderById('ord-123'),
        ).thenAnswer((_) async => mockOrderModel);
        when(
          () => mockLocalDataSource.saveOrder(any()),
        ).thenAnswer((_) async => {});
        when(
          () => mockQueueLocalDataSource.remove('q-1'),
        ).thenAnswer((_) async => {});

        // Act
        final result = await syncRepository.syncSingleItem(queueItem);

        // Assert
        expect(result.isRight(), true);
        verify(
          () => mockRemoteDataSource.updateOrderStatus('ord-123', 'Delivered'),
        ).called(1);
        verify(() => mockRemoteDataSource.getOrderById('ord-123')).called(1);
        verify(() => mockLocalDataSource.saveOrder(any())).called(1);
        verify(() => mockQueueLocalDataSource.remove('q-1')).called(1);
      },
    );

    test('should return ServerFailure when remote update fails', () async {
      // Arrange
      final queueItem = QueueItemModel(
        id: 'q-1',
        entityId: 'ord-123',
        entityType: 'ORDER',
        operation: 'UPDATE',
        payload: const {'id': 'ord-123', 'status': 'Delivered'},
        createdAt: DateTime.now(),
      );

      when(
        () => mockRemoteDataSource.updateOrderStatus('ord-123', 'Delivered'),
      ).thenThrow(Exception('Server error'));

      // Act
      final result = await syncRepository.syncSingleItem(queueItem);

      // Assert
      expect(result.isLeft(), true);
      verify(
        () => mockRemoteDataSource.updateOrderStatus('ord-123', 'Delivered'),
      ).called(1);
      verifyNever(() => mockLocalDataSource.saveOrder(any()));
      verifyNever(() => mockQueueLocalDataSource.remove('q-1'));
    });
  });

  group('QueueProcessor Tests', () {
    late MockQueueLocalDataSource mockQueueLocalDataSource;
    late MockSyncRepository mockSyncRepository;
    late MockSyncLogger mockSyncLogger;
    late QueueProcessor queueProcessor;

    setUp(() {
      mockQueueLocalDataSource = MockQueueLocalDataSource();
      mockSyncRepository = MockSyncRepository();
      mockSyncLogger = MockSyncLogger();

      queueProcessor = QueueProcessor(
        queueLocalDataSource: mockQueueLocalDataSource,
        syncRepository: mockSyncRepository,
        retryManager: const RetryManager(),
        syncLogger: mockSyncLogger,
      );
    });

    test('should do nothing and stay idle when queue is empty', () async {
      // Arrange
      when(
        () => mockQueueLocalDataSource.getPending(),
      ).thenAnswer((_) async => []);

      // Act
      await queueProcessor.processQueue();

      // Assert
      expect(queueProcessor.isProcessing, false);
      expect(queueProcessor.progress.status, SyncStatus.idle);
      verifyNever(() => mockSyncRepository.syncSingleItem(any()));
    });

    test('should sequentially process pending items in FIFO order', () async {
      // Arrange
      final item1 = QueueItemModel(
        id: 'q-1',
        entityId: 'ord-1',
        entityType: 'ORDER',
        operation: 'UPDATE',
        payload: const {'id': 'ord-1', 'status': 'Packed'},
        createdAt: DateTime.now().subtract(const Duration(minutes: 5)),
      );
      final item2 = QueueItemModel(
        id: 'q-2',
        entityId: 'ord-2',
        entityType: 'ORDER',
        operation: 'UPDATE',
        payload: const {'id': 'ord-2', 'status': 'Delivered'},
        createdAt: DateTime.now(),
      );

      when(
        () => mockQueueLocalDataSource.getPending(),
      ).thenAnswer((_) async => [item2, item1]);
      when(
        () => mockQueueLocalDataSource.update(any()),
      ).thenAnswer((_) async => {});
      when(
        () => mockSyncRepository.syncSingleItem(any()),
      ).thenAnswer((_) async => Right(MockOrderModel()));
      when(
        () => mockSyncLogger.logSync(
          startTime: any(named: 'startTime'),
          totalItems: any(named: 'totalItems'),
          completedItems: any(named: 'completedItems'),
          failedItems: any(named: 'failedItems'),
          errors: any(named: 'errors'),
        ),
      ).thenAnswer((_) async => {});

      // Act
      await queueProcessor.processQueue();

      // Assert
      expect(queueProcessor.isProcessing, false);
      expect(queueProcessor.progress.status, SyncStatus.success);

      // Verify FIFO ordering: item1 (earlier createdAt) should be synced before item2
      verifyInOrder([
        () => mockQueueLocalDataSource.update(
          any(that: isA<QueueItemModel>().having((x) => x.id, 'id', 'q-1')),
        ),
        () => mockSyncRepository.syncSingleItem(
          any(that: isA<QueueItemModel>().having((x) => x.id, 'id', 'q-1')),
        ),
        () => mockQueueLocalDataSource.update(
          any(that: isA<QueueItemModel>().having((x) => x.id, 'id', 'q-2')),
        ),
        () => mockSyncRepository.syncSingleItem(
          any(that: isA<QueueItemModel>().having((x) => x.id, 'id', 'q-2')),
        ),
      ]);
    });
  });
}
