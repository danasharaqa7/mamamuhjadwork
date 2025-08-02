import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:muhjaaa/cubits/checkout/checkout_state.dart';
import 'package:muhjaaa/repositories/checkout_repository.dart';

class CheckoutCubit extends Cubit<CheckoutState> {
  final CheckoutRepository _checkoutRepository;

  CheckoutCubit(this._checkoutRepository) : super(CheckoutInitial());

  Future<void> loadCheckoutData() async {
    emit(CheckoutLoading());
    final paymentMethodsResult = await _checkoutRepository
        .getAvailablePaymentMethods();
    paymentMethodsResult.fold(
      (failure) => emit(CheckoutFailure(failure.message)),
      (methods) => emit(CheckoutLoaded(paymentMethods: methods)),
    );
  }

  void selectPaymentMethod(String methodId) {
    if (state is CheckoutLoaded) {
      final currentState = state as CheckoutLoaded;
      emit(currentState.copyWith(selectedPaymentMethodId: methodId));
    }
  }
}
