import 'package:mousa_store/features/cart/data/models/checkout_models.dart';

abstract class CheckoutRepository {
  Future<CheckoutResponseModel> checkout({
    required String userAddress,
    required String userName,
    required String userPhone,
    int? governorateId,
    String? couponCode,
    List<Map<String, dynamic>>? items,
    String? email,
    bool? marketingOptIn,
  });

  Future<List<ShippingRateModel>> getShippingRates();

  Future<CouponApplyResult> applyCoupon({
    required String code,
    List<Map<String, dynamic>>? items,
    double? subtotal,
  });

  Future<List<PaymentMethodModel>> getPaymentMethods();

  Future<PayOrderResponseModel> payOrder({
    required int orderId,
    required String method,
  });
}
