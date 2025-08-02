import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:muhjaaa/cubits/cart/cart_state.dart';
import 'package:muhjaaa/models/cart_item_model.dart';
import 'package:muhjaaa/models/product_model.dart'; // ✨ IMPORT ADDED
import 'package:muhjaaa/repositories/store_repository.dart';

class CartCubit extends Cubit<CartState> {
  final StoreRepository _storeRepository;

  CartCubit(this._storeRepository) : super(CartInitial());

  Future<void> loadCart() async {
    emit(CartLoading());
    final result = await _storeRepository.getCartItems();
    result.fold(
      (failure) => emit(CartFailure(failure.message)),
      (items) => _emitSuccessState(items),
    );
  }

  // ✨ --- NEW METHOD ADDED --- ✨
  // This public method allows any part of the UI to add an item to the cart.
  // It handles the repository call and updates the state, ensuring consistency.
  Future<void> addToCart(Product product, int quantity) async {
    if (state is! CartSuccess) {
      // If the cart isn't loaded, we can't reliably add to it.
      // A more robust implementation might load the cart first.
      return;
    }
    final result = await _storeRepository.addToCart(product, quantity);
    result.fold(
      (failure) =>
          emit(CartFailure(failure.message)), // Or handle error differently
      (_) {
        // After successfully adding, we reload the cart to get the updated list.
        loadCart();
      },
    );
  }
  // ✨ --- END OF ADDITION --- ✨

  void incrementQuantity(String productId) async {
    if (state is CartSuccess) {
      final items = (state as CartSuccess).items;
      final item = items.firstWhere((i) => i.product.id == productId);
      final result = await _storeRepository.updateCartItemQuantity(
        productId,
        item.quantity + 1,
      );
      result.fold((l) => null, (r) => _updateItemInState(r));
    }
  }

  void decrementQuantity(String productId) async {
    if (state is CartSuccess) {
      final items = (state as CartSuccess).items;
      final item = items.firstWhere((i) => i.product.id == productId);
      if (item.quantity > 1) {
        final result = await _storeRepository.updateCartItemQuantity(
          productId,
          item.quantity - 1,
        );
        result.fold((l) => null, (r) => _updateItemInState(r));
      } else {
        await _storeRepository.removeFromCart(productId);
        final currentItems = List<CartItem>.from(items)
          ..removeWhere((i) => i.product.id == productId);
        _emitSuccessState(currentItems);
      }
    }
  }

  void _updateItemInState(CartItem updatedItem) {
    if (state is CartSuccess) {
      final currentItems = (state as CartSuccess).items;
      final index = currentItems.indexWhere(
        (i) => i.product.id == updatedItem.product.id,
      );
      if (index != -1) {
        final newItems = List<CartItem>.from(currentItems);
        newItems[index] = updatedItem;
        _emitSuccessState(newItems);
      }
    }
  }

  void _emitSuccessState(List<CartItem> items) {
    final subtotal = items.fold<double>(
      0,
      (sum, item) => sum + (item.product.price * item.quantity),
    );
    emit(CartSuccess(items: items, subtotal: subtotal));
  }
}
