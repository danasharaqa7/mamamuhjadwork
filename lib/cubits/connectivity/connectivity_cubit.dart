// lib/cubits/connectivity/connectivity_cubit.dart

import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:muhjaaa/services/connectivity_service.dart';

part 'connectivity_state.dart';

class ConnectivityCubit extends Cubit<ConnectivityState> {
  final ConnectivityService _connectivityService;
  late final StreamSubscription _connectivitySubscription;

  ConnectivityCubit(this._connectivityService)
      : super(const ConnectivityState(isOnline: true)) {
    // Subscribe to the service's stream
    _connectivitySubscription =
        _connectivityService.status.listen(_onConnectivityChanged);
  }

  void _onConnectivityChanged(ConnectivityStatus status) {
    final isOnline = (status == ConnectivityStatus.online);
    // Only emit a new state if the connectivity has actually changed
    if (state.isOnline != isOnline) {
      emit(ConnectivityState(isOnline: isOnline));
    }
  }

  @override
  Future<void> close() {
    _connectivitySubscription.cancel();
    return super.close();
  }
}
