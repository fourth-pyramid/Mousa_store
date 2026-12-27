import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mousa_store/features/favorites/domain/usecases/get_favorites_use_case.dart';
import 'package:mousa_store/features/favorites/domain/usecases/toggle_favorite_use_case.dart';
import 'package:mousa_store/features/favorites/presentation/bloc/favorite_event.dart';
import 'package:mousa_store/features/favorites/presentation/bloc/favorite_state.dart';
import 'package:mousa_store/features/product/data/models/product.dart';

export 'favorite_event.dart';
export 'favorite_state.dart';

final class FavoriteBloc extends Bloc<FavoriteEvent, FavoriteState> {
  FavoriteBloc({
    required this.getFavoritesUseCase,
    required this.toggleFavoriteUseCase,
  }) : super(const FavoriteState()) {
    on<FavoritesFetchRequested>(_onFavoritesFetchRequested);
    on<FavoriteToggled>(_onFavoriteToggled);
    on<FavoriteResetRequested>(_onFavoriteResetRequested);
  }

  final GetFavoritesUseCase getFavoritesUseCase;
  final ToggleFavoriteUseCase toggleFavoriteUseCase;
  CancelToken? _cancelToken;

  void _onFavoriteResetRequested(
    FavoriteResetRequested event,
    Emitter<FavoriteState> emit,
  ) {
    _cancelToken?.cancel('Favorites reset');
    emit(const FavoriteState());
  }

  bool isFavorite(int productId) => state.isFavorite(productId);
  Set<int> get favoriteIds => state.favoriteIds;
  List<Product> get favoriteProducts => state.favoriteProducts;
  String get successMessage => state.message ?? '';

  Future<void> getFavorites() async {
    add(const FavoritesFetchRequested());
  }

  Future<void> addFavorite({required int productId, Product? product}) async {
    add(FavoriteToggled(productId: productId, product: product));
  }

  Future<void> _onFavoritesFetchRequested(
    FavoritesFetchRequested event,
    Emitter<FavoriteState> emit,
  ) async {
    _cancelToken?.cancel('Cancelled by a newer favorites request');
    final cancelToken = CancelToken();
    _cancelToken = cancelToken;

    emit(state.copyWith(status: FavoriteStatus.loading));
    final result = await getFavoritesUseCase(cancelToken: cancelToken);
    if (cancelToken.isCancelled || isClosed) return;

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: FavoriteStatus.failure,
          errorMessage: failure.errorMessage,
        ),
      ),
      (products) {
        final ids = products.map((p) => p.id).toSet();
        emit(
          state.copyWith(
            status: FavoriteStatus.success,
            favoriteProducts: products,
            favoriteIds: ids,
          ),
        );
      },
    );
  }

  Future<void> _onFavoriteToggled(
    FavoriteToggled event,
    Emitter<FavoriteState> emit,
  ) async {
    final isFav = state.isFavorite(event.productId);
    final previousIds = Set<int>.from(state.favoriteIds);
    final previousProducts = List<Product>.from(state.favoriteProducts);

    final updatedIds = Set<int>.from(state.favoriteIds);
    final updatedProducts = List<Product>.from(state.favoriteProducts);

    if (isFav) {
      updatedIds.remove(event.productId);
      updatedProducts.removeWhere((p) => p.id == event.productId);
      emit(
        state.copyWith(
          status: FavoriteStatus.success,
          favoriteIds: updatedIds,
          favoriteProducts: updatedProducts,
          message: 'Removed from favorites',
        ),
      );

      final result = await toggleFavoriteUseCase.remove(event.productId);
      result.fold(
        (failure) => emit(
          state.copyWith(
            status: FavoriteStatus.failure,
            favoriteIds: previousIds,
            favoriteProducts: previousProducts,
            errorMessage: failure.errorMessage,
          ),
        ),
        (_) {},
      );
    } else {
      updatedIds.add(event.productId);
      if (event.product != null) {
        updatedProducts.add(event.product!);
      }
      emit(
        state.copyWith(
          status: FavoriteStatus.success,
          favoriteIds: updatedIds,
          favoriteProducts: updatedProducts,
          message: 'Added to favorites',
        ),
      );

      final result = await toggleFavoriteUseCase.add(event.productId);
      result.fold(
        (failure) => emit(
          state.copyWith(
            status: FavoriteStatus.failure,
            favoriteIds: previousIds,
            favoriteProducts: previousProducts,
            errorMessage: failure.errorMessage,
          ),
        ),
        (_) {},
      );
    }
  }

  @override
  Future<void> close() {
    _cancelToken?.cancel('FavoriteBloc closed');
    return super.close();
  }
}
