import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:test_app/core/config/injection_container.dart';
import 'package:test_app/core/utils/date_utils.dart';
import 'package:test_app/core/utils/extensions.dart';
import 'package:test_app/core/widgets/empty_state.dart';
import 'package:test_app/core/widgets/loading_indicator.dart';
import 'package:test_app/features/sync/conflict/data/models/conflict_item_model.dart';
import 'package:test_app/features/sync/conflict/presentation/bloc/conflict_bloc.dart';
import 'package:test_app/features/sync/conflict/presentation/bloc/conflict_event.dart';
import 'package:test_app/features/sync/conflict/presentation/bloc/conflict_state.dart';
import 'package:test_app/features/sync/conflict/presentation/widgets/conflict_dialog.dart';

class ConflictHistoryPage extends StatelessWidget {
  const ConflictHistoryPage({super.key});

  void _showResolveDialog(BuildContext context, ConflictItemModel conflict) {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogCtx) => ConflictDialog(
        conflict: conflict,
        onKeepLocal: () {
          context.read<ConflictBloc>().add(ResolveConflictKeepLocal(conflict));
          dialogCtx.pop();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Conflict resolved: Kept Local changes.'),
            ),
          );
        },
        onKeepServer: () {
          context.read<ConflictBloc>().add(ResolveConflictKeepServer(conflict));
          dialogCtx.pop();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Conflict resolved: Kept Server changes.'),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<ConflictBloc>()..add(LoadConflicts()),
      child: Scaffold(
        backgroundColor: context.colorScheme.surface,
        appBar: AppBar(
          title: const Text(
            'Conflict Resolution Center',
            style: TextStyle(
              fontFamily: 'Plus Jakarta Sans',
              fontWeight: FontWeight.bold,
            ),
          ),
          elevation: 0,
          actions: [
            Builder(
              builder: (context) => IconButton(
                icon: const Icon(Icons.cleaning_services),
                tooltip: 'Clear Resolved',
                onPressed: () {
                  context.read<ConflictBloc>().add(ClearResolvedConflicts());
                },
              ),
            ),
          ],
        ),
        body: BlocConsumer<ConflictBloc, ConflictState>(
          listener: (context, state) {
            if (state is ConflictError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Error: ${state.message}'),
                  backgroundColor: Colors.red,
                ),
              );
            }
          },
          builder: (context, state) {
            if (state is ConflictLoading) {
              return const Center(child: LoadingIndicator());
            }

            if (state is ConflictsLoaded) {
              final conflicts = state.conflicts;

              if (conflicts.isEmpty) {
                return const EmptyState(
                  title: 'No Conflicts Detected',
                  description:
                      'All system transactions are synchronized and matching the server state.',
                  icon: Icons.done_all,
                );
              }

              // Sort pending first, then by detected date descending
              conflicts.sort((a, b) {
                if (a.status == 'PENDING' && b.status != 'PENDING') return -1;
                if (a.status != 'PENDING' && b.status == 'PENDING') return 1;
                return b.detectedAt.compareTo(a.detectedAt);
              });

              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: conflicts.length,
                itemBuilder: (context, index) {
                  final conflict = conflicts[index];
                  final isPending = conflict.status == 'PENDING';
                  final versionDiff =
                      (conflict.serverVersion - conflict.localVersion).abs();

                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                conflict.localOrder.orderNumber,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: isPending
                                      ? Colors.orange.withValues(alpha: 0.1)
                                      : Colors.green.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  conflict.status,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: isPending
                                        ? Colors.orange
                                        : Colors.green,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const Divider(height: 20),
                          Text(
                            'Customer: ${conflict.localOrder.customer.name}',
                            style: const TextStyle(fontSize: 12),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Version discrepancy: Server v${conflict.serverVersion} vs Local v${conflict.localVersion} (diff: $versionDiff)',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Detected: ${AppDateUtils.formatDateTime(conflict.detectedAt)}',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey[500],
                            ),
                          ),
                          if (isPending) ...[
                            const SizedBox(height: 12),
                            Align(
                              alignment: Alignment.centerRight,
                              child: ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: context.colorScheme.primary,
                                  foregroundColor: Colors.white,
                                ),
                                icon: const Icon(Icons.gavel, size: 16),
                                label: const Text(
                                  'Resolve Conflict',
                                  style: TextStyle(fontSize: 12),
                                ),
                                onPressed: () =>
                                    _showResolveDialog(context, conflict),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                },
              );
            }

            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}
