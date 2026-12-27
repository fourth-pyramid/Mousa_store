import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mousa_store/core/errors/failure_mapper.dart';
import 'package:mousa_store/core/errors/failures.dart';
import 'package:mousa_store/core/service/cache_helper.dart';
import 'package:mousa_store/core/service/ttl_cache.dart';
import 'package:mousa_store/features/categories/data/datasources/category_remote_data_source.dart';
import 'package:mousa_store/features/categories/domain/entities/category.dart';
import 'package:mousa_store/features/categories/domain/repositories/category_repository.dart';

final class CategoryRepositoryImpl implements CategoryRepository {
  CategoryRepositoryImpl({required this.remoteDataSource});

  final CategoryRemoteDataSource remoteDataSource;
  final _cache = TtlCache<List<Category>>();

  @override
  void invalidateCache() => _cache.clear();

  @override
  Future<Either<Failure, List<Category>>> getCategories({
    CancelToken? cancelToken,
  }) async {
    try {
      final categories = await _cache.get(
        CacheHelper.catalogCacheKey,
        () async {
          final models = await remoteDataSource.getCategories(
            cancelToken: cancelToken,
          );
          return models.map((m) => m.toEntity()).toList();
        },
      );
      return Right(categories);
    } on Object catch (e) {
      return Left(FailureMapper.fromError(e));
    }
  }
}
