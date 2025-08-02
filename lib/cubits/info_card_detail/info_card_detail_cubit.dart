import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:muhjaaa/models/content_models.dart';
import 'package:muhjaaa/repositories/content_repository.dart';

part 'info_card_detail_state.dart';

class InfoCardDetailCubit extends Cubit<InfoCardDetailState> {
  final ContentRepository _contentRepository;

  InfoCardDetailCubit(this._contentRepository) : super(InfoCardDetailInitial());

  Future<void> fetchCardDetails(String cardId) async {
    emit(InfoCardDetailLoading());
    final result = await _contentRepository.getCardDetails(cardId);
    result.fold(
      (failure) => emit(InfoCardDetailFailure(failure.message)),
      (card) => emit(InfoCardDetailSuccess(card)),
    );
  }
}
