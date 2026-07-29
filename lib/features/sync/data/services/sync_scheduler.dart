import 'dart:async';
import 'package:test_app/core/services/network_manager.dart';
import 'package:test_app/features/sync/data/services/queue_processor.dart';

class SyncScheduler {
  SyncScheduler({required this.networkManager, required this.queueProcessor});
  final NetworkManager networkManager;
  final QueueProcessor queueProcessor;

  bool _isActive = false;
  StreamSubscription<NetworkState>? _subscription;
  Timer? _autoSyncTimer;

  /// Starts listening to connectivity changes for automatic sync.
  void start() {
    if (_isActive) return;
    _isActive = true;

    _subscription = networkManager.onStateChanged.listen((state) {
      if (state == NetworkState.online) {
        _scheduleAutoSync();
      } else {
        _cancelAutoSync();
      }
    });

    // Check on startup if already online
    if (networkManager.isOnline) {
      _scheduleAutoSync();
    }
  }

  /// Stops listening to connectivity changes.
  void stop() {
    _isActive = false;
    _subscription?.cancel();
    _cancelAutoSync();
  }

  void _scheduleAutoSync() {
    _cancelAutoSync();
    // Wait 2 seconds before starting automatic sync
    _autoSyncTimer = Timer(const Duration(seconds: 2), () async {
      if (networkManager.isOnline && !queueProcessor.isProcessing) {
        // Notify NetworkManager that sync is in progress
        networkManager.setSyncing(true);
        try {
          await queueProcessor.processQueue();
        } finally {
          networkManager.setSyncing(false);
        }
      }
    });
  }

  void _cancelAutoSync() {
    _autoSyncTimer?.cancel();
    _autoSyncTimer = null;
  }

  /// Triggers a manual synchronization session.
  Future<void> triggerManualSync() async {
    if (queueProcessor.isProcessing) return;
    if (networkManager.isOffline) {
      throw Exception('Cannot sync while offline');
    }

    networkManager.setSyncing(true);
    try {
      await queueProcessor.processQueue();
    } finally {
      networkManager.setSyncing(false);
    }
  }

  bool isSyncRunning() {
    return queueProcessor.isProcessing;
  }
}
