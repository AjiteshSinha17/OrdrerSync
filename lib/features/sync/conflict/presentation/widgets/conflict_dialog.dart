import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:test_app/core/utils/date_utils.dart';
import 'package:test_app/features/sync/conflict/data/models/conflict_item_model.dart';

class ConflictDialog extends StatefulWidget {
  const ConflictDialog({
    required this.conflict,
    required this.onKeepLocal,
    required this.onKeepServer,
    super.key,
  });
  final ConflictItemModel conflict;
  final VoidCallback onKeepLocal;
  final VoidCallback onKeepServer;

  @override
  State<ConflictDialog> createState() => _ConflictDialogState();
}

class _ConflictDialogState extends State<ConflictDialog> {
  bool _showDifferencesOnly = false;

  @override
  Widget build(BuildContext context) {
    final local = widget.conflict.localOrder;
    final server = widget.conflict.serverOrder;

    return AlertDialog(
      title: Row(
        children: [
          const Icon(
            Icons.warning_amber_rounded,
            color: Colors.orange,
            size: 28,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Conflict: ${local.orderNumber}',
              style: const TextStyle(
                fontFamily: 'Plus Jakarta Sans',
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
          ),
        ],
      ),
      content: SizedBox(
        width: 600,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'This order was modified on both the server and this local device. Select which version to keep to resolve this conflict.',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
              const SizedBox(height: 16),

              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Local Device version Card
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.orange[50],
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.orange[200]!),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'LOCAL VERSION',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 10,
                              color: Colors.orange,
                            ),
                          ),
                          const SizedBox(height: 8),
                          _buildDiffField(
                            'Status',
                            local.status,
                            server.status,
                            isLocal: true,
                          ),
                          _buildDiffField(
                            'Customer',
                            local.customer.name,
                            server.customer.name,
                            isLocal: true,
                          ),
                          _buildDiffField(
                            'Items Count',
                            '${local.items.length}',
                            '${server.items.length}',
                            isLocal: true,
                          ),
                          _buildDiffField(
                            'Assigned Employee',
                            local.assignedEmployee,
                            server.assignedEmployee,
                            isLocal: true,
                          ),
                          _buildDiffField(
                            'Address',
                            local.customer.address,
                            server.customer.address,
                            isLocal: true,
                          ),
                          _buildDiffField(
                            'Phone',
                            local.customer.phone,
                            server.customer.phone,
                            isLocal: true,
                          ),
                          _buildDiffField(
                            'Updated',
                            AppDateUtils.formatDateTime(local.updatedAt),
                            AppDateUtils.formatDateTime(server.updatedAt),
                            isLocal: true,
                          ),
                          _buildDiffField(
                            'Version',
                            'v${local.version}',
                            'v${server.version}',
                            isLocal: true,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Server version Card
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.blue[50],
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.blue[200]!),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'SERVER VERSION',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 10,
                              color: Colors.blue,
                            ),
                          ),
                          const SizedBox(height: 8),
                          _buildDiffField(
                            'Status',
                            server.status,
                            local.status,
                            isLocal: false,
                          ),
                          _buildDiffField(
                            'Customer',
                            server.customer.name,
                            local.customer.name,
                            isLocal: false,
                          ),
                          _buildDiffField(
                            'Items Count',
                            '${server.items.length}',
                            '${local.items.length}',
                            isLocal: false,
                          ),
                          _buildDiffField(
                            'Assigned Employee',
                            server.assignedEmployee,
                            local.assignedEmployee,
                            isLocal: false,
                          ),
                          _buildDiffField(
                            'Address',
                            server.customer.address,
                            local.customer.address,
                            isLocal: false,
                          ),
                          _buildDiffField(
                            'Phone',
                            server.customer.phone,
                            local.customer.phone,
                            isLocal: false,
                          ),
                          _buildDiffField(
                            'Updated',
                            AppDateUtils.formatDateTime(server.updatedAt),
                            AppDateUtils.formatDateTime(local.updatedAt),
                            isLocal: false,
                          ),
                          _buildDiffField(
                            'Version',
                            'v${server.version}',
                            'v${local.version}',
                            isLocal: false,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  icon: Icon(
                    _showDifferencesOnly ? Icons.visibility : Icons.difference,
                    size: 16,
                  ),
                  label: Text(
                    _showDifferencesOnly
                        ? 'Show All Fields'
                        : 'Highlight Differences Only',
                    style: const TextStyle(fontSize: 11),
                  ),
                  onPressed: () {
                    setState(() {
                      _showDifferencesOnly = !_showDifferencesOnly;
                    });
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => context.pop(), child: const Text('Cancel')),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue[600],
            foregroundColor: Colors.white,
          ),
          onPressed: widget.onKeepServer,
          child: const Text('Keep Server'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.orange[700],
            foregroundColor: Colors.white,
          ),
          onPressed: widget.onKeepLocal,
          child: const Text('Keep Local'),
        ),
      ],
    );
  }

  Widget _buildDiffField(
    String label,
    String value,
    String comparisonValue, {
    required bool isLocal,
  }) {
    final hasChanged = value != comparisonValue;
    if (_showDifferencesOnly && !hasChanged) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: const TextStyle(
              fontSize: 8,
              color: Colors.grey,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 2),
          Container(
            width: double.maxFinite,
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            decoration: BoxDecoration(
              color: hasChanged
                  ? (isLocal ? Colors.orange[100] : Colors.blue[100])
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              value.isEmpty ? '(Empty)' : value,
              style: TextStyle(
                fontSize: 12,
                fontWeight: hasChanged ? FontWeight.bold : FontWeight.normal,
                color: hasChanged
                    ? (isLocal ? Colors.orange[900] : Colors.blue[900])
                    : Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
