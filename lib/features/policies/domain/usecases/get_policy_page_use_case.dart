import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mousa_store/core/errors/failures.dart';
import 'package:mousa_store/features/policies/data/models/policy_page_model.dart';
import 'package:mousa_store/features/policies/domain/repositories/policy_repository.dart';

class GetPolicyPageUseCase {
  const GetPolicyPageUseCase(this._repository);

  final PolicyRepository _repository;

  Future<Either<Failure, PolicyPageModel>> call(
    String slug, {
    CancelToken? cancelToken,
  }) => _repository.getPageBySlug(slug, cancelToken: cancelToken);
}
