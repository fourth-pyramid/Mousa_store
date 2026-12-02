import 'package:mousa_store/features/policies/data/models/policy_page_model.dart';

abstract interface class PolicyRepository {
  Future<List<PolicyPageModel>> getPages();
  Future<PolicyPageModel> getPageBySlug(String slug);
}
