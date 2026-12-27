import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mousa_store/core/errors/failures.dart';
import 'package:mousa_store/features/product/data/models/product_details_response.dart';

abstract interface class ProductRepository {
  Future<Either<Failure, ProductDetailsResponse>> getProduct({
    required int productId,
    bool forceRefresh = false,
    CancelToken? cancelToken,
  });
}

abstract interface class ReviewRepository {
  Future<Either<Failure, Unit>> addReview({
    required int productId,
    required double rate,
    required String comment,
  });
}
