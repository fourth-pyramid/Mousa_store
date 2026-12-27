import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mousa_store/core/errors/failures.dart';
import 'package:mousa_store/features/brands/domain/entities/brand.dart';
import 'package:mousa_store/features/brands/domain/repositories/brand_repository.dart';

final class GetBrandsUseCase {
  const GetBrandsUseCase(this.repository);

  final BrandRepository repository;

  Future<Either<Failure, List<Brand>>> call({CancelToken? cancelToken}) =>
      repository.getBrands(cancelToken: cancelToken);
}
