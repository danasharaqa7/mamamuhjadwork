import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:muhjaaa/cubits/cart/cart_cubit.dart';
import 'package:muhjaaa/cubits/cart/cart_state.dart';
import 'package:muhjaaa/repositories/mock_store_repository.dart';
import 'package:muhjaaa/routes/app_routes.dart';
import 'package:muhjaaa/screens/cart/widgets/cart_item_tile.dart';
import 'package:muhjaaa/screens/cart/widgets/coupon_input_field.dart';
import 'package:muhjaaa/utils/app_colors.dart';
// ✨ IMPORT THE NEW WIDGET
import 'package:muhjaaa/widgets/action_bottom_bar.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => CartCubit(MockStoreRepository())..loadCart(),
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.of(context).pop(),
          ),
          actions: const [
            Text(
              "السلة",
              style: TextStyle(
                color: AppColors.darkGreyText,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(width: 20),
          ],
        ),
        body: BlocBuilder<CartCubit, CartState>(
          builder: (context, state) {
            if (state is CartLoading || state is CartInitial) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state is CartFailure) {
              return Center(child: Text(state.message));
            }
            if (state is CartSuccess) {
              if (state.items.isEmpty) {
                return const Center(child: Text('سلة المشتريات فارغة'));
              }
              // ✨ REFACTORED: The main layout is now cleaner
              return Column(
                children: [
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 24.0),
                      itemCount: state.items.length,
                      itemBuilder: (context, index) {
                        final item = state.items[index];
                        return CartItemTile(
                          item: item,
                          onIncrement: () => context
                              .read<CartCubit>()
                              .incrementQuantity(item.product.id),
                          onDecrement: () => context
                              .read<CartCubit>()
                              .decrementQuantity(item.product.id),
                        );
                      },
                    ),
                  ),
                  // ✨ REFACTORED: Using the new ActionBottomBar widget
                  ActionBottomBar(
                    title: 'المجموع',
                    value: '\$${state.subtotal.toStringAsFixed(2)}',
                    buttonText: 'دفع الآن',
                    onButtonPressed: () {
                      Navigator.pushNamed(context, AppRoutes.checkout);
                    },
                    topContent: const CouponInputField(),
                  ),
                ],
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}
