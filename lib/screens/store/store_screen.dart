import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:muhjaaa/cubits/cart/cart_cubit.dart';
import 'package:muhjaaa/cubits/cart/cart_state.dart';
import 'package:muhjaaa/cubits/store/store_cubit.dart';
import 'package:muhjaaa/cubits/store/store_state.dart';
import 'package:muhjaaa/routes/app_routes.dart';
import 'package:muhjaaa/screens/cart/cart_screen.dart';
import 'package:muhjaaa/screens/store/widgets/category_filter_chip.dart';
import 'package:muhjaaa/screens/store/widgets/product_grid_card.dart';
import 'package:muhjaaa/utils/app_colors.dart';
import 'package:muhjaaa/widgets/app_drawer.dart';

class StoreScreen extends StatelessWidget {
  const StoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // ✅ REMOVED THE BLOCPROVIDER FROM HERE
    return Scaffold(
      drawer: const AppDrawer(),
      appBar: AppBar(
        title: const Text('المتجر'),
        leading: Builder(
          builder: (context) {
            return IconButton(
              icon: const Icon(Icons.menu),
              onPressed: () => Scaffold.of(context).openDrawer(),
            );
          },
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 24.0,
              vertical: 8.0,
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'البحث...',
                      prefixIcon: const Icon(
                        Icons.search,
                        color: AppColors.lightGrey,
                      ),
                      filled: true,
                      fillColor: AppColors.searchBarBg,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                IconButton(
                  icon: const Icon(
                    Icons.shopping_cart_outlined,
                    color: AppColors.darkGreyText,
                    size: 28,
                  ),
                  onPressed: () {
                    Navigator.of(context).pushNamed(AppRoutes.cart);
                  },
                ),
              ],
            ),
          ),
          SizedBox(
            height: 50,
            child: BlocBuilder<StoreCubit, StoreState>(
              builder: (context, state) {
                if (state is StoreSuccess) {
                  return ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    itemCount: state.categories.length,
                    itemBuilder: (context, index) {
                      final category = state.categories[index];
                      return CategoryFilterChip(
                        category: category,
                        isSelected: category.id == state.selectedCategoryId,
                        onTap: () {
                          context.read<StoreCubit>().filterProducts(
                            category.id,
                          );
                        },
                      );
                    },
                  );
                }
                return const SizedBox.shrink(); // Still show empty space while loading
              },
            ),
          ),
          Expanded(
            child: BlocBuilder<CartCubit, CartState>(
              builder: (cartContext, cartState) {
                return BlocBuilder<StoreCubit, StoreState>(
                  builder: (storeContext, storeState) {
                    if (storeState is StoreLoading ||
                        storeState is StoreInitial) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (storeState is StoreFailure) {
                      return Center(child: Text(storeState.message));
                    }
                    if (storeState is StoreSuccess) {
                      if (storeState.products.isEmpty) {
                        // This can now show a loader if products are being filtered
                        return const Center(
                          child: Text("No products in this category."),
                        );
                      }

                      final cartItems = (cartState is CartSuccess)
                          ? cartState.items
                          : [];
                      final cartProductIds = cartItems
                          .map((item) => item.product.id)
                          .toSet();

                      return GridView.builder(
                        padding: const EdgeInsets.all(24.0),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 16,
                              mainAxisSpacing: 16,
                              childAspectRatio: 0.75,
                            ),
                        itemCount: storeState.products.length,
                        itemBuilder: (context, index) {
                          final product = storeState.products[index];
                          final bool isInCart = cartProductIds.contains(
                            product.id,
                          );

                          return ProductGridCard(
                            product: product,
                            isInCart: isInCart,
                            onAddToCart: () {
                              if (!isInCart) {
                                cartContext.read<CartCubit>().addToCart(
                                  product,
                                  1,
                                );
                                ScaffoldMessenger.of(context)
                                  ..hideCurrentSnackBar()
                                  ..showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'تمت إضافة المنتج إلى السلة',
                                        textAlign: TextAlign.right,
                                      ),
                                      backgroundColor: Colors.green,
                                      duration: Duration(seconds: 1),
                                    ),
                                  );
                              }
                            },
                          );
                        },
                      );
                    }
                    return const SizedBox.shrink();
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
