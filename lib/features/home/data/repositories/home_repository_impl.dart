import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mousa_store/core/errors/failure_mapper.dart';
import 'package:mousa_store/core/errors/failures.dart';
import 'package:mousa_store/core/service/cache_helper.dart';
import 'package:mousa_store/core/service/ttl_cache.dart';
import 'package:mousa_store/features/home/data/datasources/home_remote_data_source.dart';
import 'package:mousa_store/features/home/data/models/banner_model.dart';
import 'package:mousa_store/features/home/domain/repositories/home_repository.dart';
import 'package:mousa_store/features/product/data/models/product_list_response.dart';

final class HomeRepositoryImpl implements HomeRepository {
  HomeRepositoryImpl({required HomeRemoteDataSource remoteDataSource})
    : _remoteDataSource = remoteDataSource;

  final HomeRemoteDataSource _remoteDataSource;
  final _cache = TtlCache<List<BannerModel>>();

  @override
  void invalidateCache() => _cache.clear();

  @override
  Future<Either<Failure, List<BannerModel>>> getBanners({
    CancelToken? cancelToken,
  }) async {
    try {
      final banners = await _cache.get(
        CacheHelper.catalogCacheKey,
        () async {
          final data = await _remoteDataSource.getBanners(
            cancelToken: cancelToken,
          );
          return data
              .map(
                (e) =>
                    BannerModel.fromJson(Map<String, dynamic>.from(e as Map)),
              )
              .toList();
        },
      );
      return Right(banners);
    } on Object catch (e) {
      return Left(FailureMapper.fromError(e));
    }
  }

  @override
  Future<Either<Failure, ProductListResponse>> getProducts({
    int page = 1,
    CancelToken? cancelToken,
  }) async {
    try {
      final data = await _remoteDataSource.getProducts(
        page: page,
        cancelToken: cancelToken,
      );
      return Right(ProductListResponse.fromJson(data));
    } on Object catch (e) {
      return Left(FailureMapper.fromError(e));
    }
  }

  @override
  Future<Either<Failure, ProductListResponse>> getOfferItems({
    int page = 1,
    CancelToken? cancelToken,
  }) async {
    try {
      final data = await _remoteDataSource.getOfferItems(
        page: page,
        cancelToken: cancelToken,
      );
      return Right(ProductListResponse.fromJson(data));
    } on Object catch (e) {
      return Left(FailureMapper.fromError(e));
    }
  }

  @override
  Future<Either<Failure, ProductListResponse>> getRecentlyItems({
    int page = 1,
    CancelToken? cancelToken,
  }) async {
    try {
      final data = await _remoteDataSource.getRecentlyItems(
        page: page,
        cancelToken: cancelToken,
      );
      return Right(ProductListResponse.fromJson(data));
    } on Object catch (e) {
      return Left(FailureMapper.fromError(e));
    }
  }
}
