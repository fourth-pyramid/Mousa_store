import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mousa_store/core/errors/failures.dart';
import 'package:mousa_store/features/categories/domain/entities/category.dart';

abstract interface class CategoryRepository {
  void invalidateCache();
  Future<Either<Failure, List<Category>>> getCategories({
    CancelToken? cancelToken,
  });
}
