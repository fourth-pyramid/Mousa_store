import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mousa_store/core/errors/failures.dart';
import 'package:mousa_store/features/categories/domain/entities/category.dart';
import 'package:mousa_store/features/categories/domain/repositories/category_repository.dart';

final class GetCategoriesUseCase {
  const GetCategoriesUseCase(this.repository);

  final CategoryRepository repository;

  Future<Either<Failure, List<Category>>> call({CancelToken? cancelToken}) =>
      repository.getCategories(cancelToken: cancelToken);
}
