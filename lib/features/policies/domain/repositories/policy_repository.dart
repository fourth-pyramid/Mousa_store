import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mousa_store/core/errors/failures.dart';
import 'package:mousa_store/features/policies/data/models/policy_page_model.dart';

abstract interface class PolicyRepository {
  Future<Either<Failure, List<PolicyPageModel>>> getPages({
    CancelToken? cancelToken,
  });
  Future<Either<Failure, PolicyPageModel>> getPageBySlug(
    String slug, {
    CancelToken? cancelToken,
  });
}
