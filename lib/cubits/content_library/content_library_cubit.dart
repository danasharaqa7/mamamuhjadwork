import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:muhjaaa/cubits/content_library/content_library_state.dart';
import 'package:muhjaaa/models/content_models.dart';
import 'package:muhjaaa/repositories/content_repository.dart';

class ContentLibraryCubit extends Cubit<ContentLibraryState> {
  final ContentRepository _contentRepository;

  ContentLibraryCubit(this._contentRepository) : super(ContentLibraryInitial());

  Future<void> loadContent({ContentType type = ContentType.videos}) async {
    // If we are coming back from showing a sheet, reset to the base loaded state
    if (state is ShowCardDetailSheet) {
      final oldState = state as ShowCardDetailSheet;
      emit(
        ContentLibraryLoaded(
          selectedTab: oldState.selectedTab,
          items: oldState.items,
        ),
      );
    }

    emit(ContentLibraryLoading());

    dynamic result;
    switch (type) {
      case ContentType.videos:
        result = await _contentRepository.getVideos();
        break;
      case ContentType.cards:
        result = await _contentRepository.getCards();
        break;
      case ContentType.articles:
        result = await _contentRepository.getArticles();
        break;
    }

    // ✨ --- FIX APPLIED --- ✨
    // Before emitting the result of the async operation, check if the cubit is closed.
    if (isClosed) return;

    result.fold(
      (failure) => emit(ContentLibraryFailure(failure.message)),
      (items) => emit(ContentLibraryLoaded(selectedTab: type, items: items)),
    );
  }

  Future<void> fetchAndShowCardDetails(String cardId) async {
    if (state is! ContentLibraryLoaded) return;
    final currentState = state as ContentLibraryLoaded;

    final result = await _contentRepository.getCardDetails(cardId);

    // ✨ --- FIX APPLIED --- ✨
    if (isClosed) return;

    result.fold((failure) => emit(ContentLibraryFailure(failure.message)), (
      cardDetails,
    ) {
      emit(
        ShowCardDetailSheet(
          cardDetails: cardDetails,
          selectedTab: currentState.selectedTab,
          items: currentState.items,
        ),
      );
    });
  }

  void toggleFavorite(String itemId) {
    if (state is! ContentLibraryLoaded) return;
    final currentState = state as ContentLibraryLoaded;

    final updatedItems = currentState.items.map((item) {
      if (item.id == itemId) {
        return item.copyWith(isFavorited: !item.isFavorited);
      }
      return item;
    }).toList();

    emit(
      ContentLibraryLoaded(
        selectedTab: currentState.selectedTab,
        items: updatedItems,
      ),
    );
  }
}
