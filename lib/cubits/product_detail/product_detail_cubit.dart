import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:muhjaaa/cubits/product_detail/product_detail_state.dart';
import 'package:muhjaaa/models/product_model.dart';
import 'package:muhjaaa/repositories/store_repository.dart';

class ProductDetailCubit extends Cubit<ProductDetailState> {
  final StoreRepository _storeRepository;

  ProductDetailCubit(this._storeRepository) : super(ProductDetailInitial());

  Future<void> fetchProduct(String productId) async {
    emit(ProductDetailLoading());
    final result = await _storeRepository.getProductDetails(productId);
    result.fold(
      (failure) => emit(ProductDetailFailure(failure.message)),
      (product) => emit(ProductDetailSuccess(product: product)),
    );
  }

  void incrementQuantity() {
    if (state is ProductDetailSuccess) {
      final currentState = state as ProductDetailSuccess;
      emit(currentState.copyWith(quantity: currentState.quantity + 1));
    }
  }

  void decrementQuantity() {
    if (state is ProductDetailSuccess) {
      final currentState = state as ProductDetailSuccess;
      if (currentState.quantity > 1) {
        emit(currentState.copyWith(quantity: currentState.quantity - 1));
      }
    }
  }
}
