import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mousa_store/core/errors/failures.dart';
import 'package:mousa_store/features/cart/data/models/checkout_models.dart';

abstract interface class CheckoutRepository {
  Future<Either<Failure, CheckoutResponseModel>> checkout({
    required String userAddress,
    required String userName,
    required String userPhone,
    int? governorateId,
    String? couponCode,
    List<Map<String, dynamic>>? items,
    String? email,
    bool? marketingOptIn,
  });

  Future<Either<Failure, List<ShippingRateModel>>> getShippingRates({
    CancelToken? cancelToken,
  });

  Future<Either<Failure, CouponApplyResult>> applyCoupon({
    required String code,
    List<Map<String, dynamic>>? items,
    double? subtotal,
  });

  Future<Either<Failure, List<PaymentMethodModel>>> getPaymentMethods({
    CancelToken? cancelToken,
  });

  Future<Either<Failure, PayOrderResponseModel>> payOrder({
    required int orderId,
    required String method,
  });
}
