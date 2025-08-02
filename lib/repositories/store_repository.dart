import 'package:muhjaaa/models/cart_item_model.dart';
import 'package:muhjaaa/models/product_category_model.dart';
import 'package:muhjaaa/models/product_model.dart';
import 'package:muhjaaa/repositories/failure.dart';
import 'package:muhjaaa/utils/either.dart';

abstract class StoreRepository {
  Future<Either<Failure, List<ProductCategory>>> getCategories();
  Future<Either<Failure, List<Product>>> getProducts({String? categoryId});
  Future<Either<Failure, Product>> getProductDetails(String productId);

  // ✅ NEW CART METHODS
  Future<Either<Failure, List<CartItem>>> getCartItems();
  Future<Either<Failure, void>> addToCart(Product product, int quantity);
  Future<Either<Failure, CartItem>> updateCartItemQuantity(
    String productId,
    int newQuantity,
  );
  Future<Either<Failure, void>> removeFromCart(String productId);
}
