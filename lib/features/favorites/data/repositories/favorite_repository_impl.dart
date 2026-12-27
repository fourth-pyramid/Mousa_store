import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mousa_store/core/errors/failure_mapper.dart';
import 'package:mousa_store/core/errors/failures.dart';
import 'package:mousa_store/features/favorites/data/datasources/favorite_remote_data_source.dart';
import 'package:mousa_store/features/favorites/domain/repositories/favorite_repository.dart';
import 'package:mousa_store/features/product/data/models/product.dart';

final class FavoriteRepositoryImpl implements FavoriteRepository {
  const FavoriteRepositoryImpl({required this.remoteDataSource});

  final FavoriteRemoteDataSource remoteDataSource;

  @override
  Future<Either<Failure, List<Product>>> getFavorites({
    CancelToken? cancelToken,
  }) async {
    try {
      final products = await remoteDataSource.getFavorites(
        cancelToken: cancelToken,
      );
      return Right(products);
    } on Object catch (e) {
      return Left(FailureMapper.fromError(e));
    }
  }

  @override
  Future<Either<Failure, Unit>> addFavorite(int productId) async {
    try {
      await remoteDataSource.addFavorite(productId);
      return const Right(unit);
    } on Object catch (e) {
      return Left(FailureMapper.fromError(e));
    }
  }

  @override
  Future<Either<Failure, Unit>> removeFavorite(int productId) async {
    try {
      await remoteDataSource.removeFavorite(productId);
      return const Right(unit);
    } on Object catch (e) {
      return Left(FailureMapper.fromError(e));
    }
  }
}
