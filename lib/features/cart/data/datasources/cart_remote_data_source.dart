import 'package:dio/dio.dart';
import 'package:mousa_store/core/service/dio_helper.dart';

abstract interface class CartRemoteDataSource {
  Future<Response<dynamic>> getCart({
    int? governorateId,
    CancelToken? cancelToken,
  });

  Future<Response<dynamic>> addToCart({
    required int propertyId,
    required int quantity,
  });

  Future<Response<dynamic>> updateCartItem({
    required int cartItemId,
    required int quantity,
  });

  Future<void> removeFromCart({required int cartItemId});
}

final class CartRemoteDataSourceImpl implements CartRemoteDataSource {
  const CartRemoteDataSourceImpl();

  @override
  Future<Response<dynamic>> getCart({
    int? governorateId,
    CancelToken? cancelToken,
  }) => DioHelper.getData(
    url: 'carts',
    query: governorateId != null ? {'governorate_id': governorateId} : null,
    cancelToken: cancelToken,
  );

  @override
  Future<Response<dynamic>> addToCart({
    required int propertyId,
    required int quantity,
  }) => DioHelper.postData(
    url: 'carts',
    data: {'property_id': propertyId, 'quantity': quantity},
  );

  @override
  Future<Response<dynamic>> updateCartItem({
    required int cartItemId,
    required int quantity,
  }) => DioHelper.putData(
    url: 'carts/$cartItemId',
    data: {'quantity': quantity},
  );

  @override
  Future<void> removeFromCart({required int cartItemId}) =>
      DioHelper.deleteData(url: 'carts/$cartItemId');
}
