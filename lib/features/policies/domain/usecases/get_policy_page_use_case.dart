import 'package:mousa_store/features/policies/data/models/policy_page_model.dart';
import 'package:mousa_store/features/policies/domain/repositories/policy_repository.dart';

class GetPolicyPageUseCase {
  const GetPolicyPageUseCase(this._repository);

  final PolicyRepository _repository;

  Future<PolicyPageModel> call(String slug) => _repository.getPageBySlug(slug);
}
