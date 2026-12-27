import 'package:dio/dio.dart';
import 'package:mousa_store/core/service/dio_helper.dart';

abstract interface class CheckoutRemoteDataSource {
  Future<Response<dynamic>> postCheckout({
    required String userAddress,
    required String userName,
    required String userPhone,
    int? governorateId,
    String? couponCode,
    List<Map<String, dynamic>>? items,
    String? email,
    bool? marketingOptIn,
  });

  Future<Response<dynamic>> getShippingFee({CancelToken? cancelToken});

  Future<Response<dynamic>> applyCoupon({
    required String code,
    List<Map<String, dynamic>>? items,
    double? subtotal,
  });

  Future<Response<dynamic>> getPaymentMethods({CancelToken? cancelToken});

  Future<Response<dynamic>> payOrder({
    required int orderId,
    required String method,
  });
}

final class CheckoutRemoteDataSourceImpl implements CheckoutRemoteDataSource {
  const CheckoutRemoteDataSourceImpl();

  @override
  Future<Response<dynamic>> postCheckout({
    required String userAddress,
    required String userName,
    required String userPhone,
    int? governorateId,
    String? couponCode,
    List<Map<String, dynamic>>? items,
    String? email,
    bool? marketingOptIn,
  }) => DioHelper.postData(
    url: 'checkouts',
    data: {
      'user_address': userAddress,
      'user_name': userName,
      'user_phone': userPhone,
      'governorate_id': ?governorateId,
      if (couponCode != null && couponCode.isNotEmpty)
        'coupon_code': couponCode,
      if (items != null && items.isNotEmpty) 'items': items,
      if (email != null && email.isNotEmpty) 'email': email,
      'marketing_opt_in': ?marketingOptIn,
    },
  );

  @override
  Future<Response<dynamic>> getShippingFee({CancelToken? cancelToken}) =>
      DioHelper.getData(url: 'shippings', cancelToken: cancelToken);

  @override
  Future<Response<dynamic>> applyCoupon({
    required String code,
    List<Map<String, dynamic>>? items,
    double? subtotal,
  }) => DioHelper.postData(
    url: 'coupons/apply',
    data: {
      'code': code,
      if (items != null && items.isNotEmpty) 'items': items,
      'subtotal': ?subtotal,
    },
  );

  @override
  Future<Response<dynamic>> getPaymentMethods({CancelToken? cancelToken}) =>
      DioHelper.getData(url: 'payment-methods', cancelToken: cancelToken);

  @override
  Future<Response<dynamic>> payOrder({
    required int orderId,
    required String method,
  }) => DioHelper.postData(
    url: 'orders/$orderId/pay',
    data: {'method': method},
  );
}
