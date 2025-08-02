import 'package:equatable/equatable.dart';
import 'package:muhjaaa/models/payment_method_model.dart';

abstract class CheckoutState extends Equatable {
  const CheckoutState();
  @override
  List<Object?> get props => [];
}

class CheckoutInitial extends CheckoutState {}

class CheckoutLoading extends CheckoutState {}

class CheckoutLoaded extends CheckoutState {
  final List<PaymentMethod> paymentMethods;
  final String? selectedPaymentMethodId;

  const CheckoutLoaded({
    required this.paymentMethods,
    this.selectedPaymentMethodId,
  });

  @override
  List<Object?> get props => [paymentMethods, selectedPaymentMethodId];

  CheckoutLoaded copyWith({
    List<PaymentMethod>? paymentMethods,
    String? selectedPaymentMethodId,
  }) {
    return CheckoutLoaded(
      paymentMethods: paymentMethods ?? this.paymentMethods,
      selectedPaymentMethodId:
          selectedPaymentMethodId ?? this.selectedPaymentMethodId,
    );
  }
}

class CheckoutFailure extends CheckoutState {
  final String message;
  const CheckoutFailure(this.message);
  @override
  List<Object> get props => [message];
}
