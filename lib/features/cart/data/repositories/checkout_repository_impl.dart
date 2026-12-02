import 'package:mousa_store/features/cart/data/datasources/checkout_remote_data_source.dart';
import 'package:mousa_store/features/cart/data/models/checkout_models.dart';
import 'package:mousa_store/features/cart/domain/repositories/checkout_repository.dart';

class CheckoutRepositoryImpl implements CheckoutRepository {
  const CheckoutRepositoryImpl(this._remoteDataSource);

  final CheckoutRemoteDataSource _remoteDataSource;

  @override
  Future<CheckoutResponseModel> checkout({
    required String userAddress,
    required String userName,
    required String userPhone,
    int? governorateId,
    String? couponCode,
    List<Map<String, dynamic>>? items,
    String? email,
    bool? marketingOptIn,
  }) async {
    final response = await _remoteDataSource.postCheckout(
      userAddress: userAddress,
      userName: userName,
      userPhone: userPhone,
      governorateId: governorateId,
      couponCode: couponCode,
      items: items,
      email: email,
      marketingOptIn: marketingOptIn,
    );

    final data = response.data as Map<String, dynamic>;
    if (data.containsKey('order') || data['success'] == true) {
      return CheckoutResponseModel.fromJson(data);
    }
    throw Exception((data['message'] ?? 'Something went wrong').toString());
  }

  @override
  Future<List<ShippingRateModel>> getShippingRates() async {
    final response = await _remoteDataSource.getShippingFee();
    final responseData = response.data;
    final list = responseData is Map<String, dynamic>
        ? (responseData['data'] as List<dynamic>? ?? const <dynamic>[])
        : (responseData is List<dynamic> ? responseData : const <dynamic>[]);
    return list
        .whereType<Map<String, dynamic>>()
        .map(ShippingRateModel.fromJson)
        .toList();
  }

  @override
  Future<CouponApplyResult> applyCoupon({
    required String code,
    List<Map<String, dynamic>>? items,
    double? subtotal,
  }) async {
    final response = await _remoteDataSource.applyCoupon(
      code: code,
      items: items,
      subtotal: subtotal,
    );
    final data = response.data as Map<String, dynamic>;
    return CouponApplyResult.fromJson(data);
  }

  @override
  Future<List<PaymentMethodModel>> getPaymentMethods() async {
    final response = await _remoteDataSource.getPaymentMethods();
    final responseData = response.data;
    final list = responseData is Map<String, dynamic>
        ? (responseData['data'] as List<dynamic>? ?? const <dynamic>[])
        : (responseData is List<dynamic> ? responseData : const <dynamic>[]);
    return list
        .whereType<Map<String, dynamic>>()
        .map(PaymentMethodModel.fromJson)
        .where((m) => m.isActive && m.code.isNotEmpty)
        .toList();
  }

  @override
  Future<PayOrderResponseModel> payOrder({
    required int orderId,
    required String method,
  }) async {
    final response = await _remoteDataSource.payOrder(
      orderId: orderId,
      method: method,
    );
    final data = response.data as Map<String, dynamic>;
    return PayOrderResponseModel.fromJson(data);
  }
}
