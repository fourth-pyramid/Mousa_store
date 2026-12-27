import 'package:dio/dio.dart';
import 'package:mousa_store/core/service/dio_helper.dart';
import 'package:mousa_store/core/utils/app_logger.dart';
import 'package:mousa_store/features/brands/data/models/brand_model.dart';

abstract interface class BrandRemoteDataSource {
  Future<List<BrandModel>> getBrands({CancelToken? cancelToken});
}

final class BrandRemoteDataSourceImpl implements BrandRemoteDataSource {
  const BrandRemoteDataSourceImpl();

  @override
  Future<List<BrandModel>> getBrands({CancelToken? cancelToken}) async {
    try {
      final response = await DioHelper.getData(
        url: 'brands',
        cancelToken: cancelToken,
      );

      if (response.data is Map<String, dynamic>) {
        final dataMap = response.data as Map<String, dynamic>;
        if (dataMap['success'] == true || dataMap['status'] == true) {
          final data = dataMap['data'];

          if (data is List) {
            return data
                .whereType<Map<String, dynamic>>()
                .map(BrandModel.fromJson)
                .toList();
          }
        }
      }

      return [];
    } on Object catch (e) {
      AppLogger.debug('BrandRemoteDataSource Error: $e');
      rethrow;
    }
  }
}
