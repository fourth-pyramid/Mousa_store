import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mousa_store/core/errors/failure_mapper.dart';
import 'package:mousa_store/core/errors/failures.dart';
import 'package:mousa_store/features/orders/data/datasources/orders_remote_data_source.dart';
import 'package:mousa_store/features/orders/data/models/order_details_model.dart';
import 'package:mousa_store/features/orders/data/models/order_model.dart';
import 'package:mousa_store/features/orders/domain/repositories/orders_repository.dart';

final class OrdersRepositoryImpl implements OrdersRepository {
  const OrdersRepositoryImpl(this._remoteDataSource);

  final OrdersRemoteDataSource _remoteDataSource;

  @override
  Future<Either<Failure, List<OrderModel>>> getOrders({
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _remoteDataSource.getOrders(
        cancelToken: cancelToken,
      );
      final ordersResponse = OrdersResponse.fromJson(response);
      return Right(ordersResponse.data);
    } on Object catch (e) {
      return Left(FailureMapper.fromError(e));
    }
  }

  @override
  Future<Either<Failure, OrderDetailsData>> getOrderDetails(
    int orderId, {
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _remoteDataSource.getOrderDetails(
        orderId,
        cancelToken: cancelToken,
      );
      final orderDetailsResponse = OrderDetailsResponse.fromJson(response);
      return Right(orderDetailsResponse.data);
    } on Object catch (e) {
      return Left(FailureMapper.fromError(e));
    }
  }

  @override
  Future<Either<Failure, OrderDetailsData>> trackOrder({
    required String orderNumber,
    String? contact,
    CancelToken? cancelToken,
  }) async {
    try {
      final cleanNumber = orderNumber.trim().replaceFirst(RegExp('^#+'), '');
      final cleanContact = contact?.trim() ?? '';

      if (cleanContact.isEmpty) {
        try {
          final response = await _remoteDataSource.trackOrder(
            orderNumber: cleanNumber,
            cancelToken: cancelToken,
          );
          final parsed = OrderDetailsResponse.fromJson(response);
          if (!parsed.success) {
            return const Left(
              Failure.validation(
                'لتتبّع طلب من جهاز آخر، يرجى إدخال رقم الهاتف أو البريد الإلكتروني المستخدم عند الشراء.',
              ),
            );
          }
          return Right(parsed.data);
        } on Object {
          return const Left(
            Failure.validation(
              'لتتبّع طلب من جهاز آخر، يرجى إدخال رقم الهاتف أو البريد الإلكتروني المستخدم عند الشراء.',
            ),
          );
        }
      }

      if (cleanContact.contains('@')) {
        final response = await _remoteDataSource.trackOrder(
          orderNumber: cleanNumber,
          email: cleanContact,
          cancelToken: cancelToken,
        );
        return Right(OrderDetailsResponse.fromJson(response).data);
      }

      final normalizedPhone = cleanContact.replaceAll(RegExp(r'[\s\-]'), '');
      final alternatePhone = _alternateEgyptPhone(normalizedPhone);

      try {
        final response = await _remoteDataSource.trackOrder(
          orderNumber: cleanNumber,
          phone: normalizedPhone,
          cancelToken: cancelToken,
        );
        final parsed = OrderDetailsResponse.fromJson(response);
        if (parsed.success) {
          return Right(parsed.data);
        }
        if (alternatePhone != null) {
          final fallbackResponse = await _remoteDataSource.trackOrder(
            orderNumber: cleanNumber,
            phone: alternatePhone,
            cancelToken: cancelToken,
          );
          return Right(OrderDetailsResponse.fromJson(fallbackResponse).data);
        }
        return Right(parsed.data);
      } on Object {
        if (alternatePhone != null) {
          final fallbackResponse = await _remoteDataSource.trackOrder(
            orderNumber: cleanNumber,
            phone: alternatePhone,
            cancelToken: cancelToken,
          );
          return Right(OrderDetailsResponse.fromJson(fallbackResponse).data);
        }
        rethrow;
      }
    } on Object catch (e) {
      return Left(FailureMapper.fromError(e));
    }
  }

  String? _alternateEgyptPhone(String phone) {
    if (RegExp(r'^01[0125]\d{8}$').hasMatch(phone)) {
      return '+2$phone';
    }
    if (RegExp(r'^\+201[0125]\d{8}$').hasMatch(phone)) {
      return phone.substring(2);
    }
    if (RegExp(r'^201[0125]\d{8}$').hasMatch(phone)) {
      return phone.substring(1);
    }
    return null;
  }
}
