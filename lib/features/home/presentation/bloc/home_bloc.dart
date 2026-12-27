import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mousa_store/core/service/cache_helper.dart';
import 'package:mousa_store/core/utils/event_transformers.dart';
import 'package:mousa_store/features/home/domain/usecases/fetch_home_data_use_case.dart';
import 'package:mousa_store/features/home/presentation/bloc/home_event.dart';
import 'package:mousa_store/features/home/presentation/bloc/home_state.dart';

final class HomeBloc extends Bloc<HomeEvent, HomeState> {
  HomeBloc({required FetchHomeDataUseCase useCase})
    : _useCase = useCase,
      super(const HomeState()) {
    on<HomeAllDataRequested>(_onHomeAllDataRequested);
    on<HomeBannersRequested>(_onHomeBannersRequested);
    on<HomeBrandsRequested>(_onHomeBrandsRequested);
    on<HomeCategoriesRequested>(_onHomeCategoriesRequested);
    on<HomeOfferItemsRequested>(_onHomeOfferItemsRequested);
    on<HomeRecentlyItemsRequested>(_onHomeRecentlyItemsRequested);
    on<HomeProductsRequested>(_onHomeProductsRequested);
    on<HomeLoadMoreProductsRequested>(
      _onHomeLoadMoreProductsRequested,
      transformer: droppable(),
    );
  }

  final FetchHomeDataUseCase _useCase;
  CancelToken? _cancelToken;
  int _generation = 0;
  bool _resetRequested = false;
  String? _contentKey;
  String? get contentKey => _contentKey;

  CancelToken _activeToken() => _cancelToken ??= CancelToken();

  Future<void> _onHomeAllDataRequested(
    HomeAllDataRequested event,
    Emitter<HomeState> emit,
  ) async {
    if (_resetRequested) {
      _resetRequested = false;
      emit(const HomeState());
      return;
    }
    _generation++;
    _cancelToken?.cancel('Home reload requested');
    _cancelToken = CancelToken();
    final key = CacheHelper.catalogCacheKey;
    final resetForNewKey = _contentKey != key;
    final baseState = resetForNewKey ? const HomeState() : state;
    _contentKey = key;
    _useCase.invalidateCache();
    emit(
      baseState.copyWith(
        bannerStatus: baseState.banners.isEmpty
            ? RequestStatus.loading
            : baseState.bannerStatus,
        brandsStatus: baseState.brands.isEmpty
            ? RequestStatus.loading
            : baseState.brandsStatus,
        categoriesStatus: baseState.categories.isEmpty
            ? RequestStatus.loading
            : baseState.categoriesStatus,
        offersStatus: baseState.offerProducts.isEmpty
            ? RequestStatus.loading
            : baseState.offersStatus,
        recentlyStatus: baseState.recentlyProducts.isEmpty
            ? RequestStatus.loading
            : baseState.recentlyStatus,
        allProductsStatus: baseState.allProducts.isEmpty
            ? RequestStatus.loading
            : baseState.allProductsStatus,
      ),
    );
    add(const HomeBannersRequested());
    add(const HomeBrandsRequested());
    add(const HomeCategoriesRequested());
    add(const HomeOfferItemsRequested());
    add(const HomeRecentlyItemsRequested());
    add(const HomeProductsRequested());
  }

  Future<void> _onHomeBrandsRequested(
    HomeBrandsRequested event,
    Emitter<HomeState> emit,
  ) async {
    final generation = _generation;
    final key = CacheHelper.catalogCacheKey;
    final token = _activeToken();
    if (state.brands.isEmpty && state.brandsStatus != RequestStatus.loading) {
      emit(state.copyWith(brandsStatus: RequestStatus.loading));
    }
    final result = await _useCase.getBrands(cancelToken: token);
    if (emit.isDone ||
        generation != _generation ||
        key != CacheHelper.catalogCacheKey) {
      return;
    }
    result.fold(
      (failure) => emit(
        state.copyWith(
          brandsStatus: state.brands.isEmpty
              ? RequestStatus.failure
              : RequestStatus.success,
          errorMessage: failure.errorMessage,
        ),
      ),
      (brands) => emit(
        state.copyWith(brandsStatus: RequestStatus.success, brands: brands),
      ),
    );
  }

  Future<void> _onHomeBannersRequested(
    HomeBannersRequested event,
    Emitter<HomeState> emit,
  ) async {
    final generation = _generation;
    final key = CacheHelper.catalogCacheKey;
    final token = _activeToken();
    if (state.banners.isEmpty && state.bannerStatus != RequestStatus.loading) {
      emit(state.copyWith(bannerStatus: RequestStatus.loading));
    }
    final result = await _useCase.getBanners(cancelToken: token);
    if (emit.isDone ||
        generation != _generation ||
        key != CacheHelper.catalogCacheKey) {
      return;
    }
    result.fold(
      (failure) => emit(
        state.copyWith(
          bannerStatus: state.banners.isEmpty
              ? RequestStatus.failure
              : RequestStatus.success,
          errorMessage: failure.errorMessage,
        ),
      ),
      (banners) => emit(
        state.copyWith(bannerStatus: RequestStatus.success, banners: banners),
      ),
    );
  }

  Future<void> _onHomeCategoriesRequested(
    HomeCategoriesRequested event,
    Emitter<HomeState> emit,
  ) async {
    final generation = _generation;
    final key = CacheHelper.catalogCacheKey;
    final token = _activeToken();
    if (state.categories.isEmpty &&
        state.categoriesStatus != RequestStatus.loading) {
      emit(state.copyWith(categoriesStatus: RequestStatus.loading));
    }
    final result = await _useCase.getCategories(cancelToken: token);
    if (emit.isDone ||
        generation != _generation ||
        key != CacheHelper.catalogCacheKey) {
      return;
    }
    result.fold(
      (failure) => emit(
        state.copyWith(
          categoriesStatus: state.categories.isEmpty
              ? RequestStatus.failure
              : RequestStatus.success,
          errorMessage: failure.errorMessage,
        ),
      ),
      (categories) => emit(
        state.copyWith(
          categoriesStatus: RequestStatus.success,
          categories: categories,
        ),
      ),
    );
  }

  Future<void> _onHomeOfferItemsRequested(
    HomeOfferItemsRequested event,
    Emitter<HomeState> emit,
  ) async {
    final generation = _generation;
    final key = CacheHelper.catalogCacheKey;
    final token = _activeToken();
    if (state.offersStatus != RequestStatus.loading) {
      emit(state.copyWith(offersStatus: RequestStatus.loading));
    }
    final result = await _useCase.getOfferItems(cancelToken: token);
    if (emit.isDone ||
        generation != _generation ||
        key != CacheHelper.catalogCacheKey) {
      return;
    }
    result.fold(
      (failure) => emit(
        state.copyWith(
          offersStatus: RequestStatus.failure,
          errorMessage: failure.errorMessage,
        ),
      ),
      (response) => emit(
        state.copyWith(
          offersStatus: RequestStatus.success,
          offerProducts: response.data?.data ?? [],
        ),
      ),
    );
  }

  Future<void> _onHomeRecentlyItemsRequested(
    HomeRecentlyItemsRequested event,
    Emitter<HomeState> emit,
  ) async {
    final generation = _generation;
    final key = CacheHelper.catalogCacheKey;
    final token = _activeToken();
    if (state.recentlyStatus != RequestStatus.loading) {
      emit(state.copyWith(recentlyStatus: RequestStatus.loading));
    }
    final result = await _useCase.getRecentlyItems(cancelToken: token);
    if (emit.isDone ||
        generation != _generation ||
        key != CacheHelper.catalogCacheKey) {
      return;
    }
    result.fold(
      (failure) => emit(
        state.copyWith(
          recentlyStatus: RequestStatus.failure,
          errorMessage: failure.errorMessage,
        ),
      ),
      (response) => emit(
        state.copyWith(
          recentlyStatus: RequestStatus.success,
          recentlyProducts: response.data?.data ?? [],
        ),
      ),
    );
  }

  Future<void> _onHomeProductsRequested(
    HomeProductsRequested event,
    Emitter<HomeState> emit,
  ) async {
    final generation = _generation;
    final key = CacheHelper.catalogCacheKey;
    final token = _activeToken();
    if (event.page == 1) {
      if (state.allProductsStatus != RequestStatus.loading) {
        emit(state.copyWith(allProductsStatus: RequestStatus.loading));
      }
    } else {
      emit(state.copyWith(allProductsPaginationStatus: RequestStatus.loading));
    }

    final result = await _useCase.getProducts(
      page: event.page,
      cancelToken: token,
    );
    if (emit.isDone ||
        generation != _generation ||
        key != CacheHelper.catalogCacheKey) {
      return;
    }

    result.fold(
      (failure) => emit(
        state.copyWith(
          allProductsStatus: RequestStatus.failure,
          allProductsPaginationStatus: RequestStatus.failure,
          errorMessage: failure.errorMessage,
        ),
      ),
      (response) {
        final newProducts = response.data?.data ?? [];
        final currentPage = response.data?.currentPage ?? 1;
        final lastPage = response.data?.lastPage ?? 1;

        final updatedProducts = event.page == 1
            ? newProducts
            : [...state.allProducts, ...newProducts];

        emit(
          state.copyWith(
            allProductsStatus: RequestStatus.success,
            allProductsPaginationStatus: RequestStatus.success,
            allProducts: updatedProducts,
            currentPage: currentPage,
            lastPage: lastPage,
            hasReachedMax: currentPage >= lastPage,
          ),
        );
      },
    );
  }

  Future<void> _onHomeLoadMoreProductsRequested(
    HomeLoadMoreProductsRequested event,
    Emitter<HomeState> emit,
  ) async {
    if (state.hasReachedMax ||
        state.allProductsStatus == RequestStatus.loading ||
        state.allProductsPaginationStatus == RequestStatus.loading) {
      return;
    }
    await _onHomeProductsRequested(
      HomeProductsRequested(page: state.currentPage + 1),
      emit,
    );
  }

  void resetCatalog() {
    _generation++;
    _cancelToken?.cancel('Home catalog reset');
    _cancelToken = null;
    _contentKey = null;
    _useCase.invalidateCache();
    _resetRequested = true;
    add(const HomeAllDataRequested());
  }

  // Compatibility helpers
  Future<void> fetchAllData() async {
    add(const HomeAllDataRequested());
  }

  Future<void> fetchBanners() async {
    add(const HomeBannersRequested());
  }

  Future<void> fetchBrands() async {
    add(const HomeBrandsRequested());
  }

  Future<void> fetchCategories() async {
    add(const HomeCategoriesRequested());
  }

  Future<void> fetchOfferItems() async {
    add(const HomeOfferItemsRequested());
  }

  Future<void> fetchRecentlyItems() async {
    add(const HomeRecentlyItemsRequested());
  }

  Future<void> fetchProducts({int page = 1}) async {
    add(HomeProductsRequested(page: page));
  }

  Future<void> loadMoreProducts() async {
    add(const HomeLoadMoreProductsRequested());
  }

  @override
  Future<void> close() {
    _cancelToken?.cancel('HomeBloc closed');
    return super.close();
  }
}
