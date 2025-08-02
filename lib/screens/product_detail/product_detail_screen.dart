// lib/screens/product_detail/product_detail_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:muhjaaa/cubits/cart/cart_cubit.dart';
import 'package:muhjaaa/cubits/product_detail/product_detail_cubit.dart';
import 'package:muhjaaa/cubits/product_detail/product_detail_state.dart';
import 'package:muhjaaa/repositories/store_repository.dart'; // ✅ تم تعديل هذا
import 'package:muhjaaa/utils/app_colors.dart';
import 'package:muhjaaa/widgets/quantity_selector.dart';

class ProductDetailScreen extends StatelessWidget {
  final String productId;

  const ProductDetailScreen({super.key, required this.productId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      // ✅ تم تعديل هذا
      create: (context) =>
          ProductDetailCubit(context.read<StoreRepository>())
            ..fetchProduct(productId),
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
        body: BlocBuilder<ProductDetailCubit, ProductDetailState>(
          builder: (context, state) {
            if (state is ProductDetailLoading ||
                state is ProductDetailInitial) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state is ProductDetailFailure) {
              return Center(child: Text(state.message));
            }
            if (state is ProductDetailSuccess) {
              final product = state.product;
              return SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      height: 250,
                      child: Image.asset(
                        product.imageUrl,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) =>
                            const Icon(
                              Icons.image_not_supported,
                              size: 100,
                              color: AppColors.lightGrey,
                            ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      product.name,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          '\$ ${product.price.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        QuantitySelector(
                          quantity: state.quantity,
                          onIncrement: () => context
                              .read<ProductDetailCubit>()
                              .incrementQuantity(),
                          onDecrement: () => context
                              .read<ProductDetailCubit>()
                              .decrementQuantity(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      // ✅ --- تم تعديل هذا الجزء بالكامل --- ✅
                      onPressed: () {
                        context.read<CartCubit>().addToCart(
                          state.product,
                          state.quantity,
                        );
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'تمت إضافة المنتج إلى السلة',
                              textAlign: TextAlign.right,
                            ),
                            backgroundColor: Colors.green,
                          ),
                        );
                        // أغلق الشاشة وأرجع true لإعلام شاشة المتجر بالنجاح
                        Navigator.of(context).pop(true);
                      },
                      child: const Text('إضافة إلى السلة'),
                    ),
                    const SizedBox(height: 24),
                    const Divider(),
                    const SizedBox(height: 16),
                    const Text(
                      'حليب تركيبة جديدة ومطورة للرضع منذ الولادة حتى 6 أشهر، يدعم النمو العقلي والبدني. تركيبة ضرورية لنمو صحي، يحتوي على البروبيوتيك لدعم المناعة، وفيتامين د لتقوية وDHA لتقوية الدماغ والبصر. إضافة إلى فيتامينات ومعادن لتعزيز صحة العظام والأسنان. مناسب في أي وقت وأي مكان.',
                      style: TextStyle(
                        color: AppColors.darkGreyText,
                        height: 1.6,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}
