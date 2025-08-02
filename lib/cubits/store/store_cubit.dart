import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:muhjaaa/cubits/store/store_state.dart';
import 'package:muhjaaa/repositories/store_repository.dart';

class StoreCubit extends Cubit<StoreState> {
  final StoreRepository _storeRepository;

  StoreCubit(this._storeRepository) : super(StoreInitial());

  Future<void> loadStoreData() async {
    emit(StoreLoading());
    final categoriesResult = await _storeRepository.getCategories();

    // ✨ FIX APPLIED HERE ✨
    if (isClosed) return;

    categoriesResult.fold((failure) => emit(StoreFailure(failure.message)), (
      categories,
    ) async {
      if (categories.isEmpty) {
        emit(const StoreFailure('No categories found.'));
        return;
      }

      final productsResult = await _storeRepository.getProducts(
        categoryId: categories.first.id,
      );

      // ✨ FIX APPLIED HERE ✨
      if (isClosed) return;

      productsResult.fold(
        (failure) => emit(StoreFailure(failure.message)),
        (products) => emit(
          StoreSuccess(
            categories: categories,
            products: products,
            selectedCategoryId: categories.first.id,
          ),
        ),
      );
    });
  }

  void filterProducts(String categoryId) async {
    if (state is StoreSuccess) {
      final currentState = state as StoreSuccess;

      emit(
        StoreSuccess(
          categories: currentState.categories,
          products: const [], // Clear products while loading new ones
          selectedCategoryId: categoryId,
        ),
      );

      final productsResult = await _storeRepository.getProducts(
        categoryId: categoryId,
      );

      // ✨ FIX APPLIED HERE ✨
      if (isClosed) return;

      productsResult.fold(
        (failure) => emit(StoreFailure(failure.message)),
        (products) => emit(
          StoreSuccess(
            categories: currentState.categories,
            products: products,
            selectedCategoryId: categoryId,
          ),
        ),
      );
    }
  }
}
