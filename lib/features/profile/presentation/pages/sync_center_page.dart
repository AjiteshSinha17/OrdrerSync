import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:test_app/core/config/injection_container.dart';
import 'package:test_app/core/constants/route_constants.dart';
import 'package:test_app/core/database/hive_service.dart';
import 'package:test_app/core/services/connectivity_service.dart';
import 'package:test_app/core/theme/app_theme.dart';
import 'package:test_app/core/utils/extensions.dart';
import 'package:test_app/core/widgets/glass_card.dart';
import 'package:test_app/core/widgets/success_dialog.dart';
import 'package:test_app/features/profile/presentation/widgets/queue_card.dart';
import 'package:test_app/features/profile/presentation/widgets/section_header.dart';
import 'package:test_app/features/sync/data/services/queue_processor.dart';

/// Synchronization Center Page.
class SyncCenterPage extends StatefulWidget {
  const SyncCenterPage({super.key});

  @override
  State<SyncCenterPage> createState() => _SyncCenterPageState();
}

class _SyncCenterPageState extends State<SyncCenterPage> {
  bool _isSyncingManual = false;

  Future<void> _triggerManualSync() async {
    setState(() => _isSyncingManual = true);
    final count = sl<HiveService>().pendingQueueBox.length;
    try {
      await sl<QueueProcessor>().processQueue();
      if (mounted) {
        SuccessDialog.queueCompleted(context, count: count);
      }
    } catch (_) {}
    if (mounted) {
      setState(() => _isSyncingManual = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;

    return Scaffold(
      backgroundColor: isDark
          ? AppColors.backgroundDark
          : AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text('Synchronization Center'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Status Hero Banner
            GlassCard(
              padding: const EdgeInsets.all(20),
              borderRadius: 24,
              opacity: isDark ? 0.15 : 0.6,
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.statusDelivered.withValues(
                            alpha: 0.15,
                          ),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.cloud_done_rounded,
                          size: 32,
                          color: AppColors.statusDelivered,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Synchronization Health',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: isDark
                                    ? Colors.white
                                    : AppColors.textLight,
                                fontFamily: 'Plus Jakarta Sans',
                              ),
                            ),
                            const SizedBox(height: 4),
                            StreamBuilder<bool>(
                              stream: sl<ConnectivityService>()
                                  .onConnectivityChanged,
                              initialData: true,
                              builder: (context, snapshot) {
                                final isOnline = snapshot.data ?? true;
                                return Text(
                                  isOnline
                                      ? 'Connected to Enterprise Cloud API'
                                      : 'Offline Mode (Local Storage Active)',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: isOnline
                                        ? AppColors.statusDelivered
                                        : AppColors.warning,
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Divider(
                    height: 1,
                    color: Colors.white.withValues(alpha: 0.2),
                  ),
                  const SizedBox(height: 16),
                  // Sync Details Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _StatusMetric(
                        label: 'Last Sync',
                        value: 'Just now',
                        isDark: isDark,
                      ),
                      _StatusMetric(
                        label: 'Network Type',
                        value: 'Wi-Fi / 5G',
                        isDark: isDark,
                      ),
                      _StatusMetric(
                        label: 'Success Rate',
                        value: '100%',
                        isDark: isDark,
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  // Manual Sync Trigger
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      icon: _isSyncingManual
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.sync_rounded),
                      label: Text(
                        _isSyncingManual ? 'Synchronizing...' : 'Sync Now',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Plus Jakarta Sans',
                        ),
                      ),
                      onPressed: _isSyncingManual ? null : _triggerManualSync,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Queue Summary Breakdown
            SectionHeader(title: 'Queue Summary Cards', isDark: isDark),
            ValueListenableBuilder<Box<dynamic>>(
              valueListenable: sl<HiveService>().pendingQueueBox.listenable(),
              builder: (context, queueBox, _) {
                final pendingCount = queueBox.length;
                return Column(
                  children: [
                    QueueCard(
                      label: 'Pending Queue Items',
                      count: pendingCount,
                      icon: Icons.hourglass_top_rounded,
                      color: AppColors.warning,
                      isDark: isDark,
                      onTap: () => context.push(RouteConstants.queuePath),
                    ),
                    const SizedBox(height: 10),
                    QueueCard(
                      label: 'Failed Retry Queue',
                      count: 0,
                      icon: Icons.error_outline_rounded,
                      color: AppColors.error,
                      isDark: isDark,
                      onTap: () => context.push(RouteConstants.queuePath),
                    ),
                    const SizedBox(height: 10),
                    QueueCard(
                      label: 'Successfully Synced Today',
                      count: 24,
                      icon: Icons.check_circle_outline_rounded,
                      color: AppColors.statusDelivered,
                      isDark: isDark,
                      onTap: () => context.push(RouteConstants.queuePath),
                    ),
                    const SizedBox(height: 10),
                    QueueCard(
                      label: 'Active Sync Operations',
                      count: _isSyncingManual ? 1 : 0,
                      icon: Icons.sync_alt_rounded,
                      color: AppColors.primary,
                      isDark: isDark,
                      onTap: () => context.push(RouteConstants.queuePath),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusMetric extends StatelessWidget {
  const _StatusMetric({
    required this.label,
    required this.value,
    required this.isDark,
  });
  final String label;
  final String value;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: isDark
                ? AppColors.outlineVariantLight
                : AppColors.outlineLight,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : AppColors.textLight,
            fontFamily: 'monospace',
          ),
        ),
      ],
    );
  }
}
