import 'package:dio/dio.dart';
import 'package:mousa_store/core/service/dio_helper.dart';

abstract interface class HomeRemoteDataSource {
  Future<List<dynamic>> getBanners({CancelToken? cancelToken});
  Future<Map<String, dynamic>> getProducts({
    int page = 1,
    CancelToken? cancelToken,
  });
  Future<Map<String, dynamic>> getOfferItems({
    int page = 1,
    CancelToken? cancelToken,
  });
  Future<Map<String, dynamic>> getRecentlyItems({
    int page = 1,
    CancelToken? cancelToken,
  });
}

final class HomeRemoteDataSourceImpl implements HomeRemoteDataSource {
  const HomeRemoteDataSourceImpl();

  @override
  Future<List<dynamic>> getBanners({CancelToken? cancelToken}) async {
    final response = await DioHelper.getData(
      url: 'banners',
      cancelToken: cancelToken,
    );
    if (response.data is Map) {
      final data = response.data as Map;
      if (data['data'] is List) {
        return data['data'] as List<dynamic>;
      }
      return [];
    }
    if (response.data is List) {
      return response.data as List<dynamic>;
    }
    return [];
  }

  @override
  Future<Map<String, dynamic>> getProducts({
    int page = 1,
    CancelToken? cancelToken,
  }) async {
    final response = await DioHelper.getData(
      url: 'products?page=$page',
      cancelToken: cancelToken,
    );
    return response.data as Map<String, dynamic>;
  }

  @override
  Future<Map<String, dynamic>> getOfferItems({
    int page = 1,
    CancelToken? cancelToken,
  }) async {
    final response = await DioHelper.getData(
      url: 'filter/product?sort=offers&page=$page',
      cancelToken: cancelToken,
    );
    return response.data as Map<String, dynamic>;
  }

  @override
  Future<Map<String, dynamic>> getRecentlyItems({
    int page = 1,
    CancelToken? cancelToken,
  }) async {
    final response = await DioHelper.getData(
      url: 'latest-product?page=$page',
      cancelToken: cancelToken,
    );
    return response.data as Map<String, dynamic>;
  }
}
