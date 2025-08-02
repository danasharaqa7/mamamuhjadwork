import 'package:muhjaaa/models/payment_method_model.dart';
import 'package:muhjaaa/repositories/failure.dart';
import 'package:muhjaaa/utils/either.dart';

abstract class CheckoutRepository {
  Future<Either<Failure, List<PaymentMethod>>> getAvailablePaymentMethods();
}
