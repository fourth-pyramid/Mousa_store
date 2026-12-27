import 'package:dio/dio.dart';
import 'package:mousa_store/core/service/dio_helper.dart';
import 'package:mousa_store/features/policies/data/models/policy_page_model.dart';

abstract interface class PolicyRemoteDataSource {
  Future<List<PolicyPageModel>> getPages({CancelToken? cancelToken});
  Future<PolicyPageModel> getPageBySlug(
    String slug, {
    CancelToken? cancelToken,
  });
}

final class PolicyRemoteDataSourceImpl implements PolicyRemoteDataSource {
  const PolicyRemoteDataSourceImpl();

  @override
  Future<List<PolicyPageModel>> getPages({CancelToken? cancelToken}) async {
    final response = await DioHelper.getData(
      url: 'pages',
      cancelToken: cancelToken,
    );
    final raw = response.data;
    final list = raw is Map<String, dynamic>
        ? (raw['data'] as List<dynamic>? ?? const <dynamic>[])
        : (raw is List<dynamic> ? raw : const <dynamic>[]);
    return list
        .whereType<Map<String, dynamic>>()
        .map(PolicyPageModel.fromJson)
        .toList();
  }

  @override
  Future<PolicyPageModel> getPageBySlug(
    String slug, {
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await DioHelper.getData(
        url: 'pages/$slug',
        cancelToken: cancelToken,
      );
      final raw = response.data;
      if (raw is Map<String, dynamic>) {
        return PolicyPageModel.fromJson(raw);
      }
      throw const PolicyNotFoundException();
    } on CustomDioError catch (e) {
      if (e.statusCode == 404) {
        throw PolicyNotFoundException(e.message);
      }
      rethrow;
    }
  }
}
