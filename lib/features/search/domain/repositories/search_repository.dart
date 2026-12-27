import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mousa_store/core/errors/failures.dart';
import 'package:mousa_store/features/product/data/models/product_list_response.dart';

abstract interface class SearchRepository {
  Future<Either<Failure, ProductListResponse>> searchProducts(
    String searchText, {
    int page = 1,
    int perPage = 10,
    CancelToken? cancelToken,
  });
}
