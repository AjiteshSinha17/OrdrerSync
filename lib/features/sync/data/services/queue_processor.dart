import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:test_app/core/config/injection_container.dart';
import 'package:test_app/features/orders/data/datasources/order_local_data_source.dart';
import 'package:test_app/features/orders/data/datasources/order_remote_data_source.dart';
import 'package:test_app/features/sync/conflict/data/models/conflict_item_model.dart';
import 'package:test_app/features/sync/conflict/domain/repositories/conflict_repository.dart';
import 'package:test_app/features/sync/conflict/services/conflict_detector.dart';
import 'package:test_app/features/sync/data/datasources/queue_local_data_source.dart';
import 'package:test_app/features/sync/data/services/retry_manager.dart';
import 'package:test_app/features/sync/data/services/sync_logger.dart';
import 'package:test_app/features/sync/domain/repositories/sync_repository.dart';

enum SyncStatus { idle, syncing, success, failed, offline }

class SyncProgress {
  const SyncProgress({
    required this.status,
    required this.totalItems,
    required this.completedItems,
    required this.failedItems,
    required this.percentage,
    this.currentItem,
  });

  const SyncProgress.idle()
    : status = SyncStatus.idle,
      totalItems = 0,
      completedItems = 0,
      failedItems = 0,
      currentItem = null,
      percentage = 0.0;
  final SyncStatus status;
  final int totalItems;
  final int completedItems;
  final int failedItems;
  final String? currentItem;
  final double percentage;
}

class QueueProcessor extends ChangeNotifier {
  QueueProcessor({
    required this.queueLocalDataSource,
    required this.syncRepository,
    required this.retryManager,
    required this.syncLogger,
  });
  final QueueLocalDataSource queueLocalDataSource;
  final SyncRepository syncRepository;
  final RetryManager retryManager;
  final SyncLogger syncLogger;

  bool _isProcessing = false;
  SyncProgress _progress = const SyncProgress.idle();

  bool get isProcessing => _isProcessing;
  SyncProgress get progress => _progress;

  /// Starts processing the queue sequentially (FIFO)
  Future<void> processQueue() async {
    if (_isProcessing) return;
    _isProcessing = true;

    final pendingItems = await queueLocalDataSource.getPending();
    if (pendingItems.isEmpty) {
      _isProcessing = false;
      _progress = const SyncProgress.idle();
      notifyListeners();
      return;
    }

    final startTime = DateTime.now();
    final total = pendingItems.length;
    var completed = 0;
    var failed = 0;
    final errorsList = <String>[];

    // Sort items by creation time to ensure FIFO execution
    pendingItems.sort((a, b) => a.createdAt.compareTo(b.createdAt));

    _progress = SyncProgress(
      status: SyncStatus.syncing,
      totalItems: total,
      completedItems: completed,
      failedItems: failed,
      currentItem: pendingItems.first.entityId,
      percentage: 0,
    );
    notifyListeners();

    for (var i = 0; i < total; i++) {
      final item = pendingItems[i];

      _progress = SyncProgress(
        status: SyncStatus.syncing,
        totalItems: total,
        completedItems: completed,
        failedItems: failed,
        currentItem: 'Syncing Order ID: ${item.entityId}',
        percentage: (i / total) * 100,
      );
      notifyListeners();

      // Check retry status
      if (item.status == 'FAILED') {
        failed++;
        continue;
      }

      // Mark syncing status on item
      await queueLocalDataSource.update(item.copyWith(status: 'SYNCING'));

      // If it has retry backoff, wait before processing
      if (item.retryCount > 0) {
        final delay = retryManager.getDelay(item.retryCount);
        if (delay > Duration.zero) {
          await Future<void>.delayed(delay);
        }
      }

      // Conflict detection block
      try {
        final remoteDS = sl<OrderRemoteDataSource>();
        final localDS = sl<OrderLocalDataSource>();
        final detector = sl<ConflictDetector>();
        final conflictRepo = sl<ConflictRepository>();

        final serverOrder = await remoteDS.getOrderById(item.entityId);
        final localOrder = await localDS.getOrderById(item.entityId);

        if (localOrder != null) {
          final isConflicting = detector.detectConflict(
            localOrder,
            serverOrder,
          );
          if (isConflicting) {
            final conflict = ConflictItemModel(
              id: 'conf-${item.entityId}',
              orderId: item.entityId,
              localOrder: localOrder,
              serverOrder: serverOrder,
              localVersion: localOrder.version,
              serverVersion: serverOrder.version,
              localUpdatedAt: localOrder.updatedAt,
              serverUpdatedAt: serverOrder.updatedAt,
              detectedAt: DateTime.now(),
              status: 'PENDING',
            );
            await conflictRepo.saveConflict(conflict);
            await queueLocalDataSource.update(
              item.copyWith(status: 'CONFLICT'),
            );

            failed++;
            errorsList.add('Conflict detected for Order ID: ${item.entityId}');
            continue;
          }
        }
      } catch (_) {
        // Let normal sync try to execute if getOrderById fails
      }

      final result = await syncRepository.syncSingleItem(item);

      await result.fold(
        (failure) async {
          // Sync failed: increment retry count
          final nextRetryCount = item.retryCount + 1;
          final shouldRetry = retryManager.shouldRetry(nextRetryCount);

          final updatedItem = item.copyWith(
            retryCount: nextRetryCount,
            status: shouldRetry ? 'PENDING' : 'FAILED',
          );
          await queueLocalDataSource.update(updatedItem);

          failed++;
          errorsList.add('Item ${item.entityId} failed: ${failure.message}');
        },
        (order) async {
          completed++;
        },
      );
    }

    // Wrap up sync session
    _isProcessing = false;

    final finalStatus = failed > 0 ? SyncStatus.failed : SyncStatus.success;

    _progress = SyncProgress(
      status: finalStatus,
      totalItems: total,
      completedItems: completed,
      failedItems: failed,
      percentage: 100,
    );

    notifyListeners();

    // Log the sync results
    await syncLogger.logSync(
      startTime: startTime,
      totalItems: total,
      completedItems: completed,
      failedItems: failed,
      errors: errorsList,
    );

    // Reset progress to IDLE after a short delay
    Future<void>.delayed(const Duration(seconds: 4), () {
      if (!_isProcessing && _progress.status != SyncStatus.syncing) {
        _progress = const SyncProgress.idle();
        notifyListeners();
      }
    });
  }
}
