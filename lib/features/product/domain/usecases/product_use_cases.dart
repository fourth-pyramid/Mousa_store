import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mousa_store/core/errors/failures.dart';
import 'package:mousa_store/features/product/data/models/product_details_response.dart';
import 'package:mousa_store/features/product/domain/repositories/product_repository.dart';

class GetProductUseCase {
  const GetProductUseCase(this._repository);

  final ProductRepository _repository;

  Future<Either<Failure, ProductDetailsResponse>> call({
    required int productId,
    bool forceRefresh = false,
    CancelToken? cancelToken,
  }) => _repository.getProduct(
    productId: productId,
    forceRefresh: forceRefresh,
    cancelToken: cancelToken,
  );
}

class AddReviewUseCase {
  const AddReviewUseCase(this._repository);

  final ReviewRepository _repository;

  Future<Either<Failure, Unit>> call({
    required int productId,
    required double rate,
    required String comment,
  }) =>
      _repository.addReview(productId: productId, rate: rate, comment: comment);
}
