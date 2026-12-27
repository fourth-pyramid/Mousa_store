import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mousa_store/core/errors/failures.dart';
import 'package:mousa_store/features/product/data/models/product.dart';

abstract interface class FavoriteRepository {
  Future<Either<Failure, List<Product>>> getFavorites({
    CancelToken? cancelToken,
  });
  Future<Either<Failure, Unit>> addFavorite(int productId);
  Future<Either<Failure, Unit>> removeFavorite(int productId);
}
