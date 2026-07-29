import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:test_app/core/config/injection_container.dart';
import 'package:test_app/core/constants/route_constants.dart';
import 'package:test_app/core/database/hive_service.dart';
import 'package:test_app/core/utils/date_utils.dart';
import 'package:test_app/core/utils/extensions.dart';
import 'package:test_app/core/widgets/empty_state.dart';
import 'package:test_app/core/widgets/neumorphic_card.dart';
import 'package:test_app/features/sync/data/models/queue_item_model.dart';
import 'package:test_app/features/sync/data/services/queue_processor.dart';
import 'package:test_app/features/sync/data/services/sync_logger.dart';
import 'package:test_app/features/sync/data/services/sync_scheduler.dart';

class QueuePage extends StatelessWidget {
  const QueuePage({super.key});

  Future<void> _onManualSyncPressed(BuildContext context) async {
    try {
      await sl<SyncScheduler>().triggerManualSync();
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceAll('Exception: ', '')),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _onExportLogsPressed(BuildContext context) {
    final logs = sl<SyncLogger>().getLogs();
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Local Sync Logs'),
        content: SizedBox(
          width: double.maxFinite,
          height: 300,
          child: logs.isEmpty
              ? const Center(child: Text('No synchronization logs saved yet.'))
              : ListView.builder(
                  itemCount: logs.length,
                  itemBuilder: (context, index) {
                    final log = logs[index];
                    final duration = log.endTime
                        .difference(log.startTime)
                        .inMilliseconds;
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Date: ${AppDateUtils.formatDateTime(log.startTime)}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 11,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Completed: ${log.completedItems} / ${log.totalItems} | Failed: ${log.failedItems}',
                              style: const TextStyle(fontSize: 11),
                            ),
                            Text(
                              'Duration: ${duration}ms',
                              style: const TextStyle(
                                fontSize: 10,
                                color: Colors.grey,
                              ),
                            ),
                            if (log.errors.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                'Errors: ${log.errors.join(", ")}',
                                style: const TextStyle(
                                  fontSize: 9,
                                  color: Colors.red,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              sl<SyncLogger>().clearLogs();
              context.pop();
            },
            child: const Text(
              'Clear Logs',
              style: TextStyle(color: Colors.red),
            ),
          ),
          TextButton(
            onPressed: () => context.pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colorScheme.surface,
      appBar: AppBar(
        title: const Text(
          'Sync Debugger',
          style: TextStyle(
            fontFamily: 'Plus Jakarta Sans',
            fontWeight: FontWeight.bold,
          ),
        ),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.gavel),
            tooltip: 'Conflict Resolution Center',
            onPressed: () => context.push(RouteConstants.conflictPath),
          ),
          IconButton(
            icon: const Icon(Icons.receipt_long),
            tooltip: 'View Logs',
            onPressed: () => _onExportLogsPressed(context),
          ),
          IconButton(
            icon: const Icon(Icons.delete_sweep),
            tooltip: 'Clear Queue',
            onPressed: () {
              showDialog<void>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Clear Queue'),
                  content: const Text(
                    'Are you sure you want to clear all offline sync requests?',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => context.pop(),
                      child: const Text('Cancel'),
                    ),
                    TextButton(
                      onPressed: () {
                        sl<HiveService>().pendingQueueBox.clear();
                        context.pop();
                      },
                      child: const Text(
                        'Clear',
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: ValueListenableBuilder<Box<dynamic>>(
        valueListenable: sl<HiveService>().pendingQueueBox.listenable(),
        builder: (context, box, _) {
          final items = box.values.cast<QueueItemModel>().toList();
          final failedCount = items.where((i) => i.status == 'FAILED').length;
          final totalRetries = items.fold<int>(
            0,
            (sum, i) => sum + i.retryCount,
          );

          return ListenableBuilder(
            listenable: sl<QueueProcessor>(),
            builder: (context, child) {
              final processor = sl<QueueProcessor>();
              final progress = processor.progress;
              final logs = sl<SyncLogger>().getLogs();
              final lastSyncStr = logs.isNotEmpty
                  ? AppDateUtils.timeAgo(logs.last.endTime)
                  : 'Never';

              return Column(
                children: [
                  // Sync Status Statistics Header Card
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: NeumorphicCard(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'SYNC STATE',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.grey,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    progress.status.name.toUpperCase(),
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 18,
                                      color:
                                          progress.status == SyncStatus.syncing
                                          ? Colors.blue
                                          : (progress.status ==
                                                    SyncStatus.failed
                                                ? Colors.red
                                                : Colors.green),
                                    ),
                                  ),
                                ],
                              ),
                              ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: context.colorScheme.primary,
                                  foregroundColor: Colors.white,
                                ),
                                icon: processor.isProcessing
                                    ? const SizedBox(
                                        width: 14,
                                        height: 14,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : const Icon(Icons.sync, size: 16),
                                label: const Text(
                                  'Sync Now',
                                  style: TextStyle(fontSize: 11),
                                ),
                                onPressed: processor.isProcessing
                                    ? null
                                    : () => _onManualSyncPressed(context),
                              ),
                            ],
                          ),
                          if (progress.status == SyncStatus.syncing &&
                              progress.currentItem != null) ...[
                            const SizedBox(height: 12),
                            LinearProgressIndicator(
                              value: progress.percentage / 100,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${progress.completedItems} / ${progress.totalItems} | ${progress.currentItem}',
                              style: const TextStyle(
                                fontSize: 11,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                          const Divider(height: 24),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _buildStatItem('Queue Size', '${items.length}'),
                              _buildStatItem(
                                'Failed Items',
                                '$failedCount',
                                isError: failedCount > 0,
                              ),
                              _buildStatItem('Total Retries', '$totalRetries'),
                              _buildStatItem('Last Sync', lastSyncStr),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Pending Items Header title
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'PENDING OPERATIONS (${items.length})',
                        style: context.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Colors.grey[600],
                          letterSpacing: 1.2,
                        ),
                      ),
                    ),
                  ),

                  // List of Pending Queue Items
                  Expanded(
                    child: items.isEmpty
                        ? const EmptyState(
                            title: 'Sync Queue Empty',
                            description:
                                'No pending offline synchronization requests in the queue.',
                            icon: Icons.sync_disabled,
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: items.length,
                            itemBuilder: (context, index) {
                              final item = items[index];

                              Color statusColor;
                              switch (item.status.toUpperCase()) {
                                case 'COMPLETED':
                                  statusColor = Colors.green;
                                case 'SYNCING':
                                  statusColor = Colors.blue;
                                case 'FAILED':
                                  statusColor = Colors.red;
                                case 'PENDING':
                                default:
                                  statusColor = Colors.orange;
                              }

                              return Card(
                                margin: const EdgeInsets.only(bottom: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Row(
                                            children: [
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 8,
                                                      vertical: 4,
                                                    ),
                                                decoration: BoxDecoration(
                                                  color: context
                                                      .colorScheme
                                                      .primary
                                                      .withValues(alpha: 0.1),
                                                  borderRadius:
                                                      BorderRadius.circular(6),
                                                ),
                                                child: Text(
                                                  item.operation,
                                                  style: TextStyle(
                                                    fontSize: 11,
                                                    color: context
                                                        .colorScheme
                                                        .primary,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              Text(
                                                item.entityType,
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ],
                                          ),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: statusColor.withValues(
                                                alpha: 0.1,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                            ),
                                            child: Text(
                                              item.status,
                                              style: TextStyle(
                                                fontSize: 11,
                                                color: statusColor,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 12),
                                      Text(
                                        'Entity ID: ${item.entityId}',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey[600],
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Payload: ${item.payload}',
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: Colors.grey[800],
                                          fontFamily: 'monospace',
                                        ),
                                      ),
                                      const Divider(height: 20),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            AppDateUtils.formatDateTime(
                                              item.createdAt,
                                            ),
                                            style: TextStyle(
                                              fontSize: 11,
                                              color: Colors.grey[500],
                                            ),
                                          ),
                                          Text(
                                            'Retries: ${item.retryCount} / 5',
                                            style: TextStyle(
                                              fontSize: 11,
                                              color: Colors.grey[500],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildStatItem(String label, String value, {bool isError = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 9,
            color: Colors.grey,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: isError ? Colors.red : Colors.black87,
          ),
        ),
      ],
    );
  }
}
