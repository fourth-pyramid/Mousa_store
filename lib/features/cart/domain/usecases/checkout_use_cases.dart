import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mousa_store/core/errors/failures.dart';
import 'package:mousa_store/features/cart/data/models/checkout_models.dart';
import 'package:mousa_store/features/cart/domain/repositories/checkout_repository.dart';

class CheckoutUseCase {
  const CheckoutUseCase(this._repository);

  final CheckoutRepository _repository;

  Future<Either<Failure, CheckoutResponseModel>> call({
    required String userAddress,
    required String userName,
    required String userPhone,
    int? governorateId,
    String? couponCode,
    List<Map<String, dynamic>>? items,
    String? email,
    bool? marketingOptIn,
  }) => _repository.checkout(
    userAddress: userAddress,
    userName: userName,
    userPhone: userPhone,
    governorateId: governorateId,
    couponCode: couponCode,
    items: items,
    email: email,
    marketingOptIn: marketingOptIn,
  );
}

class GetShippingFeeUseCase {
  const GetShippingFeeUseCase(this._repository);

  final CheckoutRepository _repository;

  Future<Either<Failure, List<ShippingRateModel>>> call({
    CancelToken? cancelToken,
  }) => _repository.getShippingRates(cancelToken: cancelToken);
}

class ApplyCouponUseCase {
  const ApplyCouponUseCase(this._repository);

  final CheckoutRepository _repository;

  Future<Either<Failure, CouponApplyResult>> call({
    required String code,
    List<Map<String, dynamic>>? items,
    double? subtotal,
  }) => _repository.applyCoupon(code: code, items: items, subtotal: subtotal);
}

class GetPaymentMethodsUseCase {
  const GetPaymentMethodsUseCase(this._repository);

  final CheckoutRepository _repository;

  Future<Either<Failure, List<PaymentMethodModel>>> call({
    CancelToken? cancelToken,
  }) => _repository.getPaymentMethods(cancelToken: cancelToken);
}

class PayOrderUseCase {
  const PayOrderUseCase(this._repository);

  final CheckoutRepository _repository;

  Future<Either<Failure, PayOrderResponseModel>> call({
    required int orderId,
    required String method,
  }) => _repository.payOrder(orderId: orderId, method: method);
}
