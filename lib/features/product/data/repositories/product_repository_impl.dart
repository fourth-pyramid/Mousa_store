import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mousa_store/core/errors/failure_mapper.dart';
import 'package:mousa_store/core/errors/failures.dart';
import 'package:mousa_store/core/service/cache_helper.dart';
import 'package:mousa_store/features/product/data/datasources/product_remote_data_source.dart';
import 'package:mousa_store/features/product/data/models/product_details_response.dart';
import 'package:mousa_store/features/product/domain/repositories/product_repository.dart';

final class ProductRepositoryImpl implements ProductRepository {
  ProductRepositoryImpl(
    this._remoteDataSource, {
    this.cacheTtl = const Duration(minutes: 5),
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  final ProductRemoteDataSource _remoteDataSource;
  final Duration cacheTtl;
  final DateTime Function() _now;

  final Map<String, ({ProductDetailsResponse data, DateTime expiresAt})> _cache =
      {};
  final Map<String, Future<Either<Failure, ProductDetailsResponse>>> _inFlight =
      {};

  @override
  Future<Either<Failure, ProductDetailsResponse>> getProduct({
    required int productId,
    bool forceRefresh = false,
    CancelToken? cancelToken,
  }) {
    final key = '${CacheHelper.catalogCacheKey}_$productId';
    if (!forceRefresh) {
      final cached = _cache[key];
      if (cached != null && _now().isBefore(cached.expiresAt)) {
        return Future.value(Right(cached.data));
      }
      final pending = _inFlight[key];
      if (pending != null) {
        return pending;
      }
    }

    final future = _fetchAndCache(key, productId, cancelToken: cancelToken);
    _inFlight[key] = future;
    return future;
  }

  Future<Either<Failure, ProductDetailsResponse>> _fetchAndCache(
    String key,
    int productId, {
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _remoteDataSource.getProduct(
        productId: productId,
        cancelToken: cancelToken,
      );
      _cache[key] = (data: response, expiresAt: _now().add(cacheTtl));
      return Right(response);
    } on Object catch (e) {
      return Left(FailureMapper.fromError(e));
    } finally {
      _inFlight.remove(key)?.ignore();
    }
  }
}

final class ReviewRepositoryImpl implements ReviewRepository {
  const ReviewRepositoryImpl(this._remoteDataSource);

  final ReviewRemoteDataSource _remoteDataSource;

  @override
  Future<Either<Failure, Unit>> addReview({
    required int productId,
    required double rate,
    required String comment,
  }) async {
    try {
      await _remoteDataSource.addReview(
        productId: productId,
        rate: rate,
        comment: comment,
      );
      return const Right(unit);
    } on Object catch (e) {
      return Left(FailureMapper.fromError(e));
    }
  }
}
