import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:test_app/core/constants/route_constants.dart';
import 'package:test_app/core/theme/app_theme.dart';
import 'package:test_app/core/utils/extensions.dart';
import 'package:test_app/core/widgets/glass_card.dart';
import 'package:test_app/features/profile/presentation/bloc/developer_bloc.dart';
import 'package:test_app/features/profile/presentation/widgets/developer_tile.dart';
import 'package:test_app/features/profile/presentation/widgets/section_header.dart';

/// Developer Tools & Diagnostics Page.
class DeveloperToolsPage extends StatelessWidget {
  const DeveloperToolsPage({super.key});

  void _showConfirmModal(
    BuildContext context, {
    required String title,
    required String message,
    required VoidCallback onConfirm,
  }) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.of(ctx).pop();
              onConfirm();
            },
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;

    return Scaffold(
      backgroundColor: isDark
          ? AppColors.backgroundDark
          : AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text('Developer Tools'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: BlocConsumer<DeveloperBloc, DeveloperState>(
        listener: (context, state) {
          if (state is DeveloperActionSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.statusMessage),
                backgroundColor: AppColors.statusDelivered,
              ),
            );
          } else if (state is DeveloperActionError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.statusMessage),
                backgroundColor: AppColors.error,
              ),
            );
          }
        },
        builder: (context, state) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                // Dev Hero Status
                GlassCard(
                  padding: const EdgeInsets.all(18),
                  opacity: isDark ? 0.15 : 0.6,
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.15),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.terminal_rounded,
                          size: 28,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Developer Mode Active',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: isDark
                                    ? Colors.white
                                    : AppColors.textLight,
                                fontFamily: 'Plus Jakarta Sans',
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Status: ${state.statusMessage}',
                              style: TextStyle(
                                fontSize: 12,
                                color: isDark
                                    ? AppColors.outlineVariantLight
                                    : AppColors.outlineLight,
                                fontFamily: 'monospace',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Network Simulation Tools
                SectionHeader(title: 'Network & Environment', isDark: isDark),
                DeveloperTile(
                  icon: Icons.wifi_off_rounded,
                  color: AppColors.warning,
                  title: 'Force Offline Mode',
                  description:
                      'Simulate network connection drop for queue testing',
                  isDark: isDark,
                  onTap: () {
                    context.read<DeveloperBloc>().add(ForceOfflineEvent());
                  },
                ),
                DeveloperTile(
                  icon: Icons.wifi_rounded,
                  color: AppColors.statusDelivered,
                  title: 'Force Online Mode',
                  description:
                      'Restore normal cloud backend network connectivity',
                  isDark: isDark,
                  onTap: () {
                    context.read<DeveloperBloc>().add(ForceOnlineEvent());
                  },
                ),

                const SizedBox(height: 20),

                // Sync & Database Operations
                SectionHeader(title: 'Sync & Data Operations', isDark: isDark),
                DeveloperTile(
                  icon: Icons.sync_rounded,
                  color: AppColors.primary,
                  title: 'Force Sync Now',
                  description: 'Trigger immediate background queue processor',
                  isDark: isDark,
                  onTap: () {
                    context.read<DeveloperBloc>().add(ForceSyncEvent());
                  },
                ),
                DeveloperTile(
                  icon: Icons.post_add_rounded,
                  color: AppColors.statusPacked,
                  title: 'Seed Mock Orders',
                  description: 'Populate 5 sample enterprise orders into Hive',
                  isDark: isDark,
                  onTap: () {
                    context.read<DeveloperBloc>().add(SeedMockOrdersEvent());
                  },
                ),
                DeveloperTile(
                  icon: Icons.cleaning_services_rounded,
                  color: AppColors.warning,
                  title: 'Clear Queue',
                  description: 'Remove all pending offline queue items',
                  isDark: isDark,
                  onTap: () => _showConfirmModal(
                    context,
                    title: 'Clear Sync Queue?',
                    message: 'This will purge all unsynced queue items.',
                    onConfirm: () =>
                        context.read<DeveloperBloc>().add(ClearQueueEvent()),
                  ),
                ),
                DeveloperTile(
                  icon: Icons.delete_forever_rounded,
                  color: AppColors.error,
                  title: 'Clear Hive Database',
                  description: 'Wipe all cached orders, queue & conflict boxes',
                  isDark: isDark,
                  onTap: () => _showConfirmModal(
                    context,
                    title: 'Clear Hive Database?',
                    message:
                        'This will delete all local orders and queue data.',
                    onConfirm: () =>
                        context.read<DeveloperBloc>().add(ClearDatabaseEvent()),
                  ),
                ),

                const SizedBox(height: 20),

                // Simulation Tools
                SectionHeader(
                  title: 'Failure & Conflict Simulation',
                  isDark: isDark,
                ),
                DeveloperTile(
                  icon: Icons.error_outline_rounded,
                  color: AppColors.error,
                  title: 'Simulate API 500 Failure',
                  description:
                      'Inject server 500 error flag on next remote call',
                  isDark: isDark,
                  onTap: () {
                    context.read<DeveloperBloc>().add(
                      SimulateApiFailureEvent(),
                    );
                  },
                ),
                DeveloperTile(
                  icon: Icons.gavel_rounded,
                  color: AppColors.warning,
                  title: 'Simulate Conflict State',
                  description:
                      'Inject conflicting order payload to test resolution',
                  isDark: isDark,
                  onTap: () {
                    context.read<DeveloperBloc>().add(SimulateConflictEvent());
                  },
                ),

                const SizedBox(height: 20),

                // Inspection & Log Tools
                SectionHeader(title: 'Logs & Inspection', isDark: isDark),
                DeveloperTile(
                  icon: Icons.list_alt_rounded,
                  color: AppColors.primary,
                  title: 'View Queue Inspector',
                  description: 'Navigate to offline sync queue debugger',
                  isDark: isDark,
                  onTap: () => context.push(RouteConstants.queuePath),
                ),
                DeveloperTile(
                  icon: Icons.copy_rounded,
                  color: AppColors.info,
                  title: 'Export JSON Queue Data',
                  description:
                      'Copy raw JSON payload of pending queue to clipboard',
                  isDark: isDark,
                  onTap: () {
                    Clipboard.setData(
                      const ClipboardData(
                        text: '{"queue": [], "status": "clean"}',
                      ),
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Queue JSON copied to clipboard.'),
                      ),
                    );
                  },
                ),
                DeveloperTile(
                  icon: Icons.restore_rounded,
                  color: AppColors.error,
                  title: 'Reset Application',
                  description: 'Purge temporary cache and reset state',
                  isDark: isDark,
                  onTap: () => _showConfirmModal(
                    context,
                    title: 'Reset Application?',
                    message: 'This will reset app session and temporary data.',
                    onConfirm: () =>
                        context.read<DeveloperBloc>().add(ResetAppEvent()),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
