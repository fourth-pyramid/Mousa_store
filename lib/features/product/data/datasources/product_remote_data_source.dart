import 'package:dio/dio.dart';
import 'package:mousa_store/core/service/dio_helper.dart';
import 'package:mousa_store/features/product/data/models/product_details_response.dart';

abstract interface class ProductRemoteDataSource {
  Future<ProductDetailsResponse> getProduct({
    required int productId,
    CancelToken? cancelToken,
  });
}

abstract interface class ReviewRemoteDataSource {
  Future<void> addReview({
    required int productId,
    required double rate,
    required String comment,
  });
}

final class ProductRemoteDataSourceImpl implements ProductRemoteDataSource {
  const ProductRemoteDataSourceImpl();

  @override
  Future<ProductDetailsResponse> getProduct({
    required int productId,
    CancelToken? cancelToken,
  }) async {
    final response = await DioHelper.getData(
      url: 'product?product_id=$productId',
      cancelToken: cancelToken,
    );

    final map = response.data as Map<String, dynamic>;
    final success = map['success'] as bool? ?? false;
    final data = map['data'];

    if (!success || data == null || (data is Map && data.isEmpty)) {
      throw Exception('Product not found');
    }

    final product = ProductDetailsResponse.fromJson(map);

    if (product.data.id == 0 ||
        (product.data.name.isEmpty && product.data.displayPrice == '0')) {
      throw Exception('Product not found');
    }

    return product;
  }
}

final class ReviewRemoteDataSourceImpl implements ReviewRemoteDataSource {
  const ReviewRemoteDataSourceImpl();

  @override
  Future<void> addReview({
    required int productId,
    required double rate,
    required String comment,
  }) async {
    await DioHelper.postData(
      url: 'reviews/create',
      data: {
        'rate': rate.toInt().toString(),
        'comment': comment,
        'product_id': productId.toString(),
      },
    );
  }
}
