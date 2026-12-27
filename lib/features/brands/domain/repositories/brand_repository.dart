import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mousa_store/core/errors/failures.dart';
import 'package:mousa_store/features/brands/domain/entities/brand.dart';

abstract interface class BrandRepository {
  void invalidateCache();
  Future<Either<Failure, List<Brand>>> getBrands({CancelToken? cancelToken});
}
