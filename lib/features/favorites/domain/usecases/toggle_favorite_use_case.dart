import 'package:fpdart/fpdart.dart';
import 'package:mousa_store/core/errors/failures.dart';
import 'package:mousa_store/features/favorites/domain/repositories/favorite_repository.dart';

class ToggleFavoriteUseCase {
  const ToggleFavoriteUseCase(this.repository);

  final FavoriteRepository repository;

  Future<Either<Failure, Unit>> add(int productId) =>
      repository.addFavorite(productId);

  Future<Either<Failure, Unit>> remove(int productId) =>
      repository.removeFavorite(productId);
}
