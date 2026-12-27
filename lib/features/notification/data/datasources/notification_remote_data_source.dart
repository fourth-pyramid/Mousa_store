import 'package:dio/dio.dart';
import 'package:mousa_store/core/service/dio_helper.dart';

abstract interface class NotificationRemoteDataSource {
  Future<Map<String, dynamic>> getNotifications({
    int page = 1,
    int limit = 10,
    bool ordersOnly = false,
    CancelToken? cancelToken,
  });
}

final class NotificationRemoteDataSourceImpl
    implements NotificationRemoteDataSource {
  const NotificationRemoteDataSourceImpl();

  @override
  Future<Map<String, dynamic>> getNotifications({
    int page = 1,
    int limit = 10,
    bool ordersOnly = false,
    CancelToken? cancelToken,
  }) async {
    final response = await DioHelper.getData(
      url: ordersOnly ? 'notifications/orders' : 'notifications',
      query: {'page': page, 'limit': limit},
      cancelToken: cancelToken,
    );
    return response.data as Map<String, dynamic>;
  }
}
