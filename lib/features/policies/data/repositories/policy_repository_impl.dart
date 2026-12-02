import 'package:mousa_store/features/policies/data/datasources/policy_remote_data_source.dart';
import 'package:mousa_store/features/policies/data/models/policy_page_model.dart';
import 'package:mousa_store/features/policies/domain/repositories/policy_repository.dart';

class PolicyRepositoryImpl implements PolicyRepository {
  const PolicyRepositoryImpl(this._remoteDataSource);

  final PolicyRemoteDataSource _remoteDataSource;

  @override
  Future<List<PolicyPageModel>> getPages() => _remoteDataSource.getPages();

  @override
  Future<PolicyPageModel> getPageBySlug(String slug) =>
      _remoteDataSource.getPageBySlug(slug);
}
