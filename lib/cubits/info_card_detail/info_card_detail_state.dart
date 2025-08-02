part of 'info_card_detail_cubit.dart';

abstract class InfoCardDetailState extends Equatable {
  const InfoCardDetailState();

  @override
  List<Object> get props => [];
}

class InfoCardDetailInitial extends InfoCardDetailState {}

class InfoCardDetailLoading extends InfoCardDetailState {}

class InfoCardDetailSuccess extends InfoCardDetailState {
  final CardContent card;

  const InfoCardDetailSuccess(this.card);

  @override
  List<Object> get props => [card];
}

class InfoCardDetailFailure extends InfoCardDetailState {
  final String message;

  const InfoCardDetailFailure(this.message);

  @override
  List<Object> get props => [message];
}
