import 'package:dio/dio.dart';
import 'package:mousa_store/core/service/dio_helper.dart';

abstract interface class OrdersRemoteDataSource {
  Future<Map<String, dynamic>> getOrders({CancelToken? cancelToken});

  Future<Map<String, dynamic>> getOrderDetails(
    int orderId, {
    CancelToken? cancelToken,
  });

  Future<Map<String, dynamic>> trackOrder({
    required String orderNumber,
    String? phone,
    String? email,
    CancelToken? cancelToken,
  });
}

final class OrdersRemoteDataSourceImpl implements OrdersRemoteDataSource {
  const OrdersRemoteDataSourceImpl();

  @override
  Future<Map<String, dynamic>> getOrders({CancelToken? cancelToken}) async {
    final response = await DioHelper.getData(
      url: 'orders',
      cancelToken: cancelToken,
    );
    return response.data as Map<String, dynamic>;
  }

  @override
  Future<Map<String, dynamic>> getOrderDetails(
    int orderId, {
    CancelToken? cancelToken,
  }) async {
    final response = await DioHelper.getData(
      url: 'order',
      query: {'order_id': orderId},
      cancelToken: cancelToken,
    );
    return response.data as Map<String, dynamic>;
  }

  @override
  Future<Map<String, dynamic>> trackOrder({
    required String orderNumber,
    String? phone,
    String? email,
    CancelToken? cancelToken,
  }) async {
    final response = await DioHelper.getData(
      url: 'order',
      query: {
        'order_number': orderNumber,
        if (phone != null && phone.isNotEmpty) 'phone': phone,
        if (email != null && email.isNotEmpty) 'email': email,
      },
      cancelToken: cancelToken,
    );
    return response.data as Map<String, dynamic>;
  }
}
