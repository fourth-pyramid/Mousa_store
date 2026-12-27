import 'package:dio/dio.dart';
import 'package:mousa_store/core/service/dio_helper.dart';
import 'package:mousa_store/core/utils/app_logger.dart';
import 'package:mousa_store/features/categories/data/models/category_model.dart';

abstract interface class CategoryRemoteDataSource {
  Future<List<CategoryModel>> getCategories({CancelToken? cancelToken});
}

final class CategoryRemoteDataSourceImpl implements CategoryRemoteDataSource {
  const CategoryRemoteDataSourceImpl();

  @override
  Future<List<CategoryModel>> getCategories({CancelToken? cancelToken}) async {
    try {
      final response = await DioHelper.getData(
        url: 'categories',
        cancelToken: cancelToken,
      );

      if (response.data is Map<String, dynamic>) {
        final dataMap = response.data as Map<String, dynamic>;
        if (dataMap['success'] == true) {
          final data = dataMap['data'];

          if (data is List) {
            return data
                .whereType<Map<String, dynamic>>()
                .map(CategoryModel.fromJson)
                .toList();
          }
        }
      }

      return [];
    } on Object catch (e) {
      AppLogger.debug('CategoryRemoteDataSource Error: $e');
      rethrow;
    }
  }
}
