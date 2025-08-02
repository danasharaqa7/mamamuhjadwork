import 'package:equatable/equatable.dart';
import 'package:muhjaaa/models/product_model.dart';

abstract class ProductDetailState extends Equatable {
  const ProductDetailState();

  @override
  List<Object> get props => [];
}

class ProductDetailInitial extends ProductDetailState {}

class ProductDetailLoading extends ProductDetailState {}

class ProductDetailSuccess extends ProductDetailState {
  final Product product;
  final int quantity;

  const ProductDetailSuccess({required this.product, this.quantity = 1});

  @override
  List<Object> get props => [product, quantity];

  ProductDetailSuccess copyWith({Product? product, int? quantity}) {
    return ProductDetailSuccess(
      product: product ?? this.product,
      quantity: quantity ?? this.quantity,
    );
  }
}

class ProductDetailFailure extends ProductDetailState {
  final String message;
  const ProductDetailFailure(this.message);

  @override
  List<Object> get props => [message];
}
