import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mousa_store/core/errors/failures.dart';
import 'package:mousa_store/features/orders/data/models/order_details_model.dart';
import 'package:mousa_store/features/orders/data/models/order_model.dart';

class OrderRequiresContactException implements Exception {
  const OrderRequiresContactException([
    this.message =
        'لتتبّع طلب من جهاز آخر، يرجى إدخال رقم الهاتف أو البريد الإلكتروني المستخدم عند الشراء.',
  ]);

  final String message;

  @override
  String toString() => message;
}

abstract interface class OrdersRepository {
  Future<Either<Failure, List<OrderModel>>> getOrders({
    CancelToken? cancelToken,
  });

  Future<Either<Failure, OrderDetailsData>> getOrderDetails(
    int orderId, {
    CancelToken? cancelToken,
  });

  Future<Either<Failure, OrderDetailsData>> trackOrder({
    required String orderNumber,
    String? contact,
    CancelToken? cancelToken,
  });
}
