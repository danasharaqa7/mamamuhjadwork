// lib/screens/store/widgets/product_grid_card.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart'; // ✅ أضف هذا السطر
import 'package:muhjaaa/cubits/cart/cart_cubit.dart'; // ✅ أضف هذا السطر
import 'package:muhjaaa/models/product_model.dart';
import 'package:muhjaaa/routes/app_routes.dart';
import 'package:muhjaaa/utils/app_colors.dart';

class ProductGridCard extends StatelessWidget {
  final Product product;
  final bool isInCart;
  final VoidCallback onAddToCart;

  const ProductGridCard({
    super.key,
    required this.product,
    required this.isInCart,
    required this.onAddToCart,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      // ✅ --- تم تعديل هذا الجزء بالكامل --- ✅
      onTap: () async {
        // انتظر النتيجة من شاشة التفاصيل
        final result = await Navigator.pushNamed(
          context,
          AppRoutes.productDetail,
          arguments: product.id,
        );
        // إذا كانت النتيجة true، قم بتحديث السلة
        if (result == true && context.mounted) {
          context.read<CartCubit>().loadCart();
        }
      },
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.cardBorder.withAlpha(100)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Stack(
                alignment: Alignment.bottomRight,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Image.asset(
                      product.imageUrl,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) {
                        return const Center(
                          child: Icon(
                            Icons.shopping_bag_outlined,
                            color: AppColors.lightGrey,
                            size: 50,
                          ),
                        );
                      },
                    ),
                  ),
                  GestureDetector(
                    onTap: onAddToCart,
                    child: Container(
                      margin: const EdgeInsets.all(8),
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: isInCart
                            ? AppColors.positiveGreen
                            : AppColors.searchBarBg,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Icon(
                        isInCart ? Icons.check : Icons.add,
                        size: 18,
                        color: isInCart
                            ? AppColors.white
                            : AppColors.darkGreyText,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12.0),
              child: Text(
                product.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12.0, 4.0, 12.0, 12.0),
              child: Text(
                '\$ ${product.price.toStringAsFixed(2)}',
                style: const TextStyle(
                  color: AppColors.darkGreyText,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
