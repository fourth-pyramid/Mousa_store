import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mousa_store/core/errors/failure_mapper.dart';
import 'package:mousa_store/core/errors/failures.dart';
import 'package:mousa_store/core/service/cache_helper.dart';
import 'package:mousa_store/core/service/ttl_cache.dart';
import 'package:mousa_store/features/policies/data/datasources/policy_remote_data_source.dart';
import 'package:mousa_store/features/policies/data/models/policy_page_model.dart';
import 'package:mousa_store/features/policies/domain/repositories/policy_repository.dart';

final class PolicyRepositoryImpl implements PolicyRepository {
  PolicyRepositoryImpl(this._remoteDataSource);

  final PolicyRemoteDataSource _remoteDataSource;
  final _pagesCache = TtlCache<List<PolicyPageModel>>(
    ttl: const Duration(minutes: 30),
  );
  final Map<String, TtlCache<PolicyPageModel>> _pageBySlugCaches = {};

  @override
  Future<Either<Failure, List<PolicyPageModel>>> getPages({
    CancelToken? cancelToken,
  }) async {
    try {
      final pages = await _pagesCache.get(
        CacheHelper.catalogCacheKey,
        () => _remoteDataSource.getPages(cancelToken: cancelToken),
      );
      return Right(pages);
    } on Object catch (e) {
      return Left(FailureMapper.fromError(e));
    }
  }

  @override
  Future<Either<Failure, PolicyPageModel>> getPageBySlug(
    String slug, {
    CancelToken? cancelToken,
  }) async {
    try {
      final cache = _pageBySlugCaches.putIfAbsent(
        slug,
        () => TtlCache<PolicyPageModel>(ttl: const Duration(minutes: 30)),
      );
      final page = await cache.get(
        CacheHelper.catalogCacheKey,
        () => _remoteDataSource.getPageBySlug(slug, cancelToken: cancelToken),
      );
      return Right(page);
    } on PolicyNotFoundException catch (e) {
      return Left(Failure.server(e.message, 404));
    } on Object catch (e) {
      return Left(FailureMapper.fromError(e));
    }
  }
}
