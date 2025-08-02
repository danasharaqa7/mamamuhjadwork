part of 'children_cubit.dart';

abstract class ChildrenState extends Equatable {
  const ChildrenState();

  @override
  List<Object> get props => [];
}

class ChildrenInitial extends ChildrenState {}

class ChildrenLoading extends ChildrenState {}

class ChildrenLoaded extends ChildrenState {
  final List<BabyInfoModel> children;

  const ChildrenLoaded(this.children);

  @override
  List<Object> get props => [children];
}

class ChildrenFailure extends ChildrenState {
  final String message;

  const ChildrenFailure(this.message);

  @override
  List<Object> get props => [message];
}
