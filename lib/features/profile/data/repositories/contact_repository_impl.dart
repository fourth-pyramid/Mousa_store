import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mousa_store/core/errors/failure_mapper.dart';
import 'package:mousa_store/core/errors/failures.dart';
import 'package:mousa_store/core/service/cache_helper.dart';
import 'package:mousa_store/core/service/ttl_cache.dart';
import 'package:mousa_store/features/profile/data/datasources/contact_remote_data_source.dart';
import 'package:mousa_store/features/profile/data/models/contact_model.dart';
import 'package:mousa_store/features/profile/domain/repositories/contact_repository.dart';

final class ContactRepositoryImpl implements ContactRepository {
  ContactRepositoryImpl({required ContactRemoteDataSource remoteDataSource})
    : _remoteDataSource = remoteDataSource;

  final ContactRemoteDataSource _remoteDataSource;
  final _cache = TtlCache<ContactModel>(ttl: const Duration(minutes: 30));

  @override
  Future<Either<Failure, ContactModel>> getContactInfo({
    CancelToken? cancelToken,
  }) async {
    try {
      final contact = await _cache.get(
        CacheHelper.catalogCacheKey,
        () => _remoteDataSource.getContactInfo(cancelToken: cancelToken),
      );
      return Right(contact);
    } on Object catch (e) {
      return Left(FailureMapper.fromError(e));
    }
  }
}
