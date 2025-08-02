import 'package:flutter/material.dart';
import 'package:muhjaaa/models/cart_item_model.dart';
import 'package:muhjaaa/models/product_category_model.dart';
import 'package:muhjaaa/models/product_model.dart';
import 'package:muhjaaa/repositories/failure.dart';
import 'package:muhjaaa/repositories/store_repository.dart';
import 'package:muhjaaa/utils/either.dart';

class MockStoreRepository implements StoreRepository {
  final List<ProductCategory> _categories = const [
    ProductCategory(id: 'cat_milk', name: 'حليب', iconData: Icons.child_care),
    ProductCategory(
      id: 'cat_diapers',
      name: 'فوط',
      iconData: Icons.baby_changing_station,
    ),
    ProductCategory(
      id: 'cat_toys',
      name: 'ألعاب',
      iconData: Icons.smart_toy_outlined,
    ),
    ProductCategory(
      id: 'cat_supplies',
      name: 'مستلزمات',
      iconData: Icons.checkroom,
    ),
    ProductCategory(id: 'cat_clothes', name: 'ملابس', iconData: Icons.stroller),
  ];

  // 👇 تم تصحيح جميع المسارات هنا
  final List<Product> _products = const [
    Product(
      id: 'p1',
      name: 'S26 Gold',
      imageUrl: 'assets/images/s26.png',
      price: 12.00,
      categoryId: 'cat_milk',
    ),
    Product(
      id: 'p2',
      name: 'S26 Comfort',
      imageUrl: 'assets/images/s26_comfort.png',
      price: 14.50,
      categoryId: 'cat_milk',
    ),
    Product(
      id: 'p3',
      name: 'Nido',
      imageUrl: 'assets/images/nido.png',
      price: 10.00,
      categoryId: 'cat_milk',
    ),
    Product(
      id: 'p4',
      name: 'Cerelac',
      imageUrl: 'assets/images/cerelac.png',
      price: 8.00,
      categoryId: 'cat_milk',
    ),
    Product(
      id: 'p5',
      name: 'Blemil Plus',
      imageUrl: 'assets/images/blemil.png',
      price: 15.00,
      categoryId: 'cat_milk',
    ),
    Product(
      id: 'p6',
      name: 'Similac Gold',
      imageUrl: 'assets/images/similac.png',
      price: 13.00,
      categoryId: 'cat_milk',
    ),
    Product(
      id: 'p7',
      name: 'Pampers',
      imageUrl: 'assets/images/pampers.png',
      price: 20.00,
      categoryId: 'cat_diapers',
    ),
    Product(
      id: 'p8',
      name: 'BabyJoy',
      imageUrl: 'assets/images/babyjoy.png',
      price: 18.00,
      categoryId: 'cat_diapers',
    ),
  ];

  final List<CartItem> _cartItems = [];

  @override
  Future<Either<Failure, List<ProductCategory>>> getCategories() async {
    await Future.delayed(const Duration(milliseconds: 200));
    return Right(_categories);
  }

  @override
  Future<Either<Failure, List<Product>>> getProducts({
    String? categoryId,
  }) async {
    await Future.delayed(const Duration(milliseconds: 500));
    if (categoryId == null || categoryId == _categories.first.id) {
      return Right(_products.where((p) => p.categoryId == 'cat_milk').toList());
    }
    return Right(_products.where((p) => p.categoryId == categoryId).toList());
  }

  @override
  Future<Either<Failure, Product>> getProductDetails(String productId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    try {
      final product = _products.firstWhere((p) => p.id == productId);
      return Right(product);
    } catch (e) {
      return const Left(Failure('Product not found.'));
    }
  }

  @override
  Future<Either<Failure, List<CartItem>>> getCartItems() async {
    await Future.delayed(const Duration(milliseconds: 400));
    if (_cartItems.isEmpty) {
      _cartItems.addAll([
        CartItem(product: _products[0], quantity: 1),
        CartItem(product: _products[2], quantity: 2),
      ]);
    }
    return Right(_cartItems);
  }

  @override
  Future<Either<Failure, void>> addToCart(Product product, int quantity) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final existingIndex = _cartItems.indexWhere(
      (item) => item.product.id == product.id,
    );
    if (existingIndex != -1) {
      final existingItem = _cartItems[existingIndex];
      _cartItems[existingIndex] = existingItem.copyWith(
        quantity: existingItem.quantity + quantity,
      );
    } else {
      _cartItems.add(CartItem(product: product, quantity: quantity));
    }
    return const Right(null);
  }

  @override
  Future<Either<Failure, CartItem>> updateCartItemQuantity(
    String productId,
    int newQuantity,
  ) async {
    await Future.delayed(const Duration(milliseconds: 100));
    final index = _cartItems.indexWhere((item) => item.product.id == productId);
    if (index != -1) {
      if (newQuantity > 0) {
        _cartItems[index] = _cartItems[index].copyWith(quantity: newQuantity);
        return Right(_cartItems[index]);
      } else {
        _cartItems.removeAt(index);
        return const Left(Failure("Item removed"));
      }
    }
    return const Left(Failure("Item not found"));
  }

  @override
  Future<Either<Failure, void>> removeFromCart(String productId) async {
    await Future.delayed(const Duration(milliseconds: 100));
    _cartItems.removeWhere((item) => item.product.id == productId);
    return const Right(null);
  }
}
