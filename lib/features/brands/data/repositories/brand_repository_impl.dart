import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mousa_store/core/errors/failure_mapper.dart';
import 'package:mousa_store/core/errors/failures.dart';
import 'package:mousa_store/core/service/cache_helper.dart';
import 'package:mousa_store/core/service/ttl_cache.dart';
import 'package:mousa_store/features/brands/data/datasources/brand_remote_data_source.dart';
import 'package:mousa_store/features/brands/domain/entities/brand.dart';
import 'package:mousa_store/features/brands/domain/repositories/brand_repository.dart';

final class BrandRepositoryImpl implements BrandRepository {
  BrandRepositoryImpl({required this.remoteDataSource});

  final BrandRemoteDataSource remoteDataSource;
  final _cache = TtlCache<List<Brand>>();

  @override
  void invalidateCache() => _cache.clear();

  @override
  Future<Either<Failure, List<Brand>>> getBrands({
    CancelToken? cancelToken,
  }) async {
    try {
      final brands = await _cache.get(
        CacheHelper.catalogCacheKey,
        () async {
          final models = await remoteDataSource.getBrands(
            cancelToken: cancelToken,
          );
          return models.map((m) => m.toEntity()).toList();
        },
      );
      return Right(brands);
    } on Object catch (e) {
      return Left(FailureMapper.fromError(e));
    }
  }
}
