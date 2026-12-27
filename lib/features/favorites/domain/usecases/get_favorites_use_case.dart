import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mousa_store/core/errors/failures.dart';
import 'package:mousa_store/features/favorites/domain/repositories/favorite_repository.dart';
import 'package:mousa_store/features/product/data/models/product.dart';

class GetFavoritesUseCase {
  const GetFavoritesUseCase(this.repository);

  final FavoriteRepository repository;

  Future<Either<Failure, List<Product>>> call({CancelToken? cancelToken}) =>
      repository.getFavorites(cancelToken: cancelToken);
}
