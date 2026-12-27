import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mousa_store/core/errors/failures.dart';
import 'package:mousa_store/features/home/data/models/banner_model.dart';
import 'package:mousa_store/features/product/data/models/product_list_response.dart';

abstract interface class HomeRepository {
  void invalidateCache();
  Future<Either<Failure, List<BannerModel>>> getBanners({
    CancelToken? cancelToken,
  });
  Future<Either<Failure, ProductListResponse>> getProducts({
    int page = 1,
    CancelToken? cancelToken,
  });
  Future<Either<Failure, ProductListResponse>> getOfferItems({
    int page = 1,
    CancelToken? cancelToken,
  });
  Future<Either<Failure, ProductListResponse>> getRecentlyItems({
    int page = 1,
    CancelToken? cancelToken,
  });
}
