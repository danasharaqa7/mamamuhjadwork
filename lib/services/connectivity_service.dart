// lib/services/connectivity_service.dart

import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';

// An enum to represent our simplified connectivity states.
enum ConnectivityStatus { online, offline }

class ConnectivityService {
  final Connectivity _connectivity = Connectivity();
  final StreamController<ConnectivityStatus> _controller =
      StreamController<ConnectivityStatus>.broadcast();

  Stream<ConnectivityStatus> get status => _controller.stream;

  ConnectivityService() {
    _init();
  }

  void _init() {
    // Listen to the stream from the connectivity_plus package
    _connectivity.onConnectivityChanged.listen(_updateStatus);
    // Check the initial status as well
    _checkInitialStatus();
  }

  Future<void> _checkInitialStatus() async {
    try {
      final result = await _connectivity.checkConnectivity();
      _updateStatus(result);
    } catch (e) {
      debugPrint("ConnectivityService: Could not check initial status: $e");
      // Assume offline if there's an error checking
      _controller.add(ConnectivityStatus.offline);
    }
  }

  void _updateStatus(List<ConnectivityResult> result) {
    // The new version of connectivity_plus returns a list.
    // We are online if the list is not empty and doesn't contain 'none'.
    final isOnline =
        result.isNotEmpty && !result.contains(ConnectivityResult.none);
    final status =
        isOnline ? ConnectivityStatus.online : ConnectivityStatus.offline;

    if (!_controller.isClosed) {
      _controller.add(status);
      debugPrint("ConnectivityService: Status updated to $status");
    }
  }

  void dispose() {
    _controller.close();
  }
}
