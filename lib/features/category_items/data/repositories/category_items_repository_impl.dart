import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mousa_store/core/errors/failure_mapper.dart';
import 'package:mousa_store/core/errors/failures.dart';
import 'package:mousa_store/core/service/cache_helper.dart';
import 'package:mousa_store/core/service/ttl_cache.dart';
import 'package:mousa_store/features/category_items/data/datasources/category_items_remote_data_source.dart';
import 'package:mousa_store/features/category_items/data/models/attribute_model.dart';
import 'package:mousa_store/features/category_items/data/models/category_items_response/category_items_response.dart';
import 'package:mousa_store/features/category_items/domain/entities/item_fetch_type.dart';
import 'package:mousa_store/features/category_items/domain/repositories/category_items_repository.dart';

final class CategoryItemsRepositoryImpl implements CategoryItemsRepository {
  CategoryItemsRepositoryImpl(this._remoteDataSource);

  final CategoryItemsRemoteDataSource _remoteDataSource;
  final _attributesCache = TtlCache<AttributeResponse>(
    ttl: const Duration(minutes: 15),
  );

  @override
  Future<Either<Failure, CategoryItemsResponse>> getItems({
    required ItemFetchType fetchType,
    int? categoryId,
    int page = 1,
    int perPage = 20,
    int? brandId,
    List<int>? attributeIds,
    String? sort,
    double? minPrice,
    double? maxPrice,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _remoteDataSource.getItems(
        fetchType: fetchType,
        categoryId: categoryId,
        page: page,
        perPage: perPage,
        brandId: brandId,
        attributeIds: attributeIds,
        sort: sort,
        minPrice: minPrice,
        maxPrice: maxPrice,
        cancelToken: cancelToken,
      );
      return Right(response);
    } on Object catch (e) {
      return Left(FailureMapper.fromError(e));
    }
  }

  @override
  Future<Either<Failure, AttributeResponse>> getGlobalAttributes({
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _attributesCache.get(
        CacheHelper.catalogCacheKey,
        () => _remoteDataSource.getGlobalAttributes(cancelToken: cancelToken),
      );
      return Right(response);
    } on Object catch (e) {
      return Left(FailureMapper.fromError(e));
    }
  }
}
