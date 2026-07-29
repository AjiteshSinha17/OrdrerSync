import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:test_app/core/services/connectivity_service.dart';

enum NetworkState { online, offline, syncing }

class NetworkManager extends ChangeNotifier {
  NetworkManager(this._connectivityService) {
    _init();
  }
  final ConnectivityService _connectivityService;

  NetworkState _state = NetworkState.offline;
  bool _initialized = false;
  StreamSubscription<bool>? _subscription;

  NetworkState get state => _state;
  bool get isOnline =>
      _state == NetworkState.online || _state == NetworkState.syncing;
  bool get isOffline => _state == NetworkState.offline;
  bool get isSyncing => _state == NetworkState.syncing;

  Stream<NetworkState> get onStateChanged => _stateController.stream;
  final _stateController = StreamController<NetworkState>.broadcast();

  Future<void> _init() async {
    final connected = await _connectivityService.isConnected();
    _state = connected ? NetworkState.online : NetworkState.offline;
    _stateController.add(_state);
    _initialized = true;
    notifyListeners();

    _subscription = _connectivityService.onConnectivityChanged.listen((
      connected,
    ) {
      // If we transition to online, trigger state update.
      final nextState = connected
          ? (_state == NetworkState.syncing
                ? NetworkState.syncing
                : NetworkState.online)
          : NetworkState.offline;

      if (_state != nextState) {
        _state = nextState;
        _stateController.add(_state);
        notifyListeners();
      }
    });
  }

  void setSyncing(bool syncing) {
    if (!_initialized) return;
    if (isOffline) return; // Cannot sync if offline

    final nextState = syncing ? NetworkState.syncing : NetworkState.online;
    if (_state != nextState) {
      _state = nextState;
      _stateController.add(_state);
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _stateController.close();
    super.dispose();
  }
}
