// lib/cubits/connectivity/connectivity_state.dart

part of 'connectivity_cubit.dart';

class ConnectivityState extends Equatable {
  final bool isOnline;

  const ConnectivityState({required this.isOnline});

  @override
  List<Object> get props => [isOnline];
}
