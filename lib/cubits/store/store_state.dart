import 'package:equatable/equatable.dart';
import 'package:muhjaaa/models/product_category_model.dart';
import 'package:muhjaaa/models/product_model.dart';

abstract class StoreState extends Equatable {
  const StoreState();
  @override
  List<Object?> get props => [];
}

class StoreInitial extends StoreState {}

class StoreLoading extends StoreState {}

class StoreSuccess extends StoreState {
  final List<ProductCategory> categories;
  final List<Product> products;
  final String selectedCategoryId;

  const StoreSuccess({
    required this.categories,
    required this.products,
    required this.selectedCategoryId,
  });

  @override
  List<Object?> get props => [categories, products, selectedCategoryId];
}

class StoreFailure extends StoreState {
  final String message;
  const StoreFailure(this.message);

  @override
  List<Object> get props => [message];
}
