import 'package:flutter/material.dart';
import 'package:muhjaaa/models/payment_method_model.dart';
import 'package:muhjaaa/repositories/checkout_repository.dart';
import 'package:muhjaaa/repositories/failure.dart';
import 'package:muhjaaa/utils/either.dart';

class MockCheckoutRepository implements CheckoutRepository {
  @override
  Future<Either<Failure, List<PaymentMethod>>>
  getAvailablePaymentMethods() async {
    await Future.delayed(const Duration(milliseconds: 300));

    final methods = [
      const PaymentMethod(
        id: 'visa_123',
        type: PaymentMethodType.card,
        title: 'البنك العربي',
        details: '**** **** **** 6246',
        iconData:
            Icons.credit_card, // Placeholder, real app would use Visa/MC icon
      ),
      const PaymentMethod(
        id: 'new_card',
        type: PaymentMethodType.new_card,
        title: 'إضافة بطاقة جديدة',
        iconData: Icons.add_circle_outline,
      ),
      const PaymentMethod(
        id: 'cod',
        type: PaymentMethodType.on_delivery,
        title: 'الدفع عند الإستلام',
        iconData: Icons.delivery_dining_outlined,
      ),
      const PaymentMethod(
        id: 'apple_pay',
        type: PaymentMethodType.apple_pay,
        title: 'Apple Pay',
        iconData: Icons.apple,
      ),
      const PaymentMethod(
        id: 'google_pay',
        type: PaymentMethodType.google_pay,
        title: 'Google Pay',
        iconData: Icons.g_mobiledata,
      ),
    ];

    return Right(methods);
  }
}
