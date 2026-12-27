import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mousa_store/core/errors/failures.dart';
import 'package:mousa_store/features/brands/domain/entities/brand.dart';
import 'package:mousa_store/features/brands/domain/repositories/brand_repository.dart';
import 'package:mousa_store/features/categories/domain/entities/category.dart';
import 'package:mousa_store/features/categories/domain/repositories/category_repository.dart';
import 'package:mousa_store/features/home/data/models/banner_model.dart';
import 'package:mousa_store/features/home/domain/repositories/home_repository.dart';
import 'package:mousa_store/features/product/data/models/product_list_response.dart';

/// Domain UseCase that coordinates multiple repositories (Home, Category, Brand)
/// ensuring repositories remain decoupled and do not depend on each other.
class FetchHomeDataUseCase {
  const FetchHomeDataUseCase({
    required HomeRepository homeRepository,
    required CategoryRepository categoryRepo,
    required BrandRepository brandRepo,
  }) : _homeRepository = homeRepository,
       _categoryRepo = categoryRepo,
       _brandRepo = brandRepo;

  final HomeRepository _homeRepository;
  final CategoryRepository _categoryRepo;
  final BrandRepository _brandRepo;

  void invalidateCache() {
    _homeRepository.invalidateCache();
    _brandRepo.invalidateCache();
    _categoryRepo.invalidateCache();
  }

  Future<Either<Failure, List<BannerModel>>> getBanners({
    CancelToken? cancelToken,
  }) => _homeRepository.getBanners(cancelToken: cancelToken);

  Future<Either<Failure, List<Brand>>> getBrands({CancelToken? cancelToken}) =>
      _brandRepo.getBrands(cancelToken: cancelToken);

  Future<Either<Failure, List<Category>>> getCategories({
    CancelToken? cancelToken,
  }) => _categoryRepo.getCategories(cancelToken: cancelToken);

  Future<Either<Failure, ProductListResponse>> getProducts({
    int page = 1,
    CancelToken? cancelToken,
  }) => _homeRepository.getProducts(page: page, cancelToken: cancelToken);

  Future<Either<Failure, ProductListResponse>> getOfferItems({
    int page = 1,
    CancelToken? cancelToken,
  }) => _homeRepository.getOfferItems(page: page, cancelToken: cancelToken);

  Future<Either<Failure, ProductListResponse>> getRecentlyItems({
    int page = 1,
    CancelToken? cancelToken,
  }) => _homeRepository.getRecentlyItems(page: page, cancelToken: cancelToken);
}
