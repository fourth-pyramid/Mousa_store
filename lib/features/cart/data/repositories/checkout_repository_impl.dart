import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mousa_store/core/errors/failure_mapper.dart';
import 'package:mousa_store/core/errors/failures.dart';
import 'package:mousa_store/core/service/cache_helper.dart';
import 'package:mousa_store/core/service/ttl_cache.dart';
import 'package:mousa_store/features/cart/data/datasources/checkout_remote_data_source.dart';
import 'package:mousa_store/features/cart/data/models/checkout_models.dart';
import 'package:mousa_store/features/cart/domain/repositories/checkout_repository.dart';

final class CheckoutRepositoryImpl implements CheckoutRepository {
  CheckoutRepositoryImpl(this._remoteDataSource);

  final CheckoutRemoteDataSource _remoteDataSource;
  final _shippingRatesCache = TtlCache<List<ShippingRateModel>>(
    ttl: const Duration(minutes: 15),
  );
  final _paymentMethodsCache = TtlCache<List<PaymentMethodModel>>(
    ttl: const Duration(minutes: 15),
  );

  @override
  Future<Either<Failure, CheckoutResponseModel>> checkout({
    required String userAddress,
    required String userName,
    required String userPhone,
    int? governorateId,
    String? couponCode,
    List<Map<String, dynamic>>? items,
    String? email,
    bool? marketingOptIn,
  }) async {
    try {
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
        return Right(CheckoutResponseModel.fromJson(data));
      }
      return Left(
        Failure.server((data['message'] ?? 'Something went wrong').toString()),
      );
    } on Object catch (e) {
      return Left(FailureMapper.fromError(e));
    }
  }

  @override
  Future<Either<Failure, List<ShippingRateModel>>> getShippingRates({
    CancelToken? cancelToken,
  }) async {
    try {
      final rates = await _shippingRatesCache.get(
        CacheHelper.catalogCacheKey,
        () async {
          final response = await _remoteDataSource.getShippingFee(
            cancelToken: cancelToken,
          );
          final responseData = response.data;
          final list = responseData is Map<String, dynamic>
              ? (responseData['data'] as List<dynamic>? ?? const <dynamic>[])
              : (responseData is List<dynamic>
                    ? responseData
                    : const <dynamic>[]);
          return list
              .whereType<Map<String, dynamic>>()
              .map(ShippingRateModel.fromJson)
              .toList();
        },
      );
      return Right(rates);
    } on Object catch (e) {
      return Left(FailureMapper.fromError(e));
    }
  }

  @override
  Future<Either<Failure, CouponApplyResult>> applyCoupon({
    required String code,
    List<Map<String, dynamic>>? items,
    double? subtotal,
  }) async {
    try {
      final response = await _remoteDataSource.applyCoupon(
        code: code,
        items: items,
        subtotal: subtotal,
      );
      final data = response.data as Map<String, dynamic>;
      return Right(CouponApplyResult.fromJson(data));
    } on Object catch (e) {
      return Left(FailureMapper.fromError(e));
    }
  }

  @override
  Future<Either<Failure, List<PaymentMethodModel>>> getPaymentMethods({
    CancelToken? cancelToken,
  }) async {
    try {
      final methods = await _paymentMethodsCache.get(
        CacheHelper.catalogCacheKey,
        () async {
          final response = await _remoteDataSource.getPaymentMethods(
            cancelToken: cancelToken,
          );
          final responseData = response.data;
          final list = responseData is Map<String, dynamic>
              ? (responseData['data'] as List<dynamic>? ?? const <dynamic>[])
              : (responseData is List<dynamic>
                    ? responseData
                    : const <dynamic>[]);
          final parsed =
              list
                  .whereType<Map<String, dynamic>>()
                  .map(PaymentMethodModel.fromJson)
                  .where((m) => m.isActive && m.code.isNotEmpty)
                  .toList()
                ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
          return parsed;
        },
      );
      return Right(methods);
    } on Object catch (e) {
      return Left(FailureMapper.fromError(e));
    }
  }

  @override
  Future<Either<Failure, PayOrderResponseModel>> payOrder({
    required int orderId,
    required String method,
  }) async {
    try {
      final response = await _remoteDataSource.payOrder(
        orderId: orderId,
        method: method,
      );
      final data = response.data as Map<String, dynamic>;
      return Right(PayOrderResponseModel.fromJson(data));
    } on Object catch (e) {
      return Left(FailureMapper.fromError(e));
    }
  }
}
