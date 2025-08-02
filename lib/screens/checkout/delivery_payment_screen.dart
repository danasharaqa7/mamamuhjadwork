import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:muhjaaa/cubits/checkout/checkout_cubit.dart';
import 'package:muhjaaa/cubits/checkout/checkout_state.dart';
import 'package:muhjaaa/models/payment_method_model.dart';
import 'package:muhjaaa/repositories/mock_checkout_repository.dart';
import 'package:muhjaaa/screens/checkout/widgets/address_form.dart';
import 'package:muhjaaa/screens/checkout/widgets/payment_method_tile.dart';
import 'package:muhjaaa/utils/app_colors.dart';
import 'package:muhjaaa/widgets/app_drawer.dart';
// ✨ IMPORT THE REUSABLE WIDGET
import 'package:muhjaaa/widgets/action_bottom_bar.dart';

class DeliveryPaymentScreen extends StatelessWidget {
  const DeliveryPaymentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          CheckoutCubit(MockCheckoutRepository())..loadCheckoutData(),
      child: Scaffold(
        drawer: const AppDrawer(),
        appBar: AppBar(
          title: const Text('التوصيل والدفع'),
          actions: [
            IconButton(
              icon: const Icon(Icons.arrow_forward_ios, size: 20),
              onPressed: () {},
            ),
          ],
        ),
        // ✨ REFACTORED: The body now uses a Column with the ActionBottomBar
        body: Column(
          children: [
            Expanded(
              child: BlocBuilder<CheckoutCubit, CheckoutState>(
                builder: (context, state) {
                  if (state is CheckoutLoading || state is CheckoutInitial) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (state is CheckoutFailure) {
                    return Center(child: Text(state.message));
                  }
                  if (state is CheckoutLoaded) {
                    return SingleChildScrollView(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Payment Methods
                          ...state.paymentMethods.map((method) {
                            if (method.type == PaymentMethodType.new_card) {
                              return _buildAddNewCardTile(context);
                            }
                            return PaymentMethodTile(
                              method: method,
                              isSelected:
                                  state.selectedPaymentMethodId == method.id,
                              onSelected: (id) => context
                                  .read<CheckoutCubit>()
                                  .selectPaymentMethod(id),
                            );
                          }),
                          const SizedBox(height: 24),
                          const AddressForm(),
                        ],
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
            // ✨ REFACTORED: Using the ActionBottomBar for a clean and reusable UI
            ActionBottomBar(
              title: 'المجموع الكلي:',
              value:
                  '120 شيكل', // This should come from a CartCubit state later
              buttonText: 'تأكيد الطلب',
              onButtonPressed: () {
                // TODO: Confirm Order Logic
              },
            ),
          ],
        ),
      ),
    );
  }

  // This helper method is specific to this screen, so it's fine to keep it here.
  Widget _buildAddNewCardTile(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // TODO: Navigate to Add Card Screen
        // Navigator.pushNamed(context, AppRoutes.addCard);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.cardBorder, width: 1.5),
        ),
        child: const Row(
          children: [
            Icon(Icons.add, color: AppColors.primaryRed),
            SizedBox(width: 16),
            Text(
              'إضافة بطاقة جديدة',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            Spacer(),
            Icon(
              Icons.arrow_forward_ios,
              color: AppColors.darkGreyText,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }
}
