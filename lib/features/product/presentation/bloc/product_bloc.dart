import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mousa_store/features/product/domain/usecases/product_use_cases.dart';
import 'package:mousa_store/features/product/presentation/bloc/product_event.dart';
import 'package:mousa_store/features/product/presentation/bloc/product_state.dart';

export 'product_event.dart';
export 'product_state.dart';

final class ProductBloc extends Bloc<ProductEvent, ProductState> {
  ProductBloc({required this.getProductUseCase}) : super(const ProductState()) {
    on<ProductFetchRequested>(_onFetchRequested);
    on<ProductRefreshRequested>(_onRefreshRequested);
  }

  final GetProductUseCase getProductUseCase;
  CancelToken? _cancelToken;
  int? _currentProductId;

  Future<void> fetchProduct({
    required int productId,
    bool showLoading = true,
  }) async {
    add(ProductFetchRequested(productId: productId, showLoading: showLoading));
  }

  void refreshData({bool showLoading = true}) {
    add(ProductRefreshRequested(showLoading: showLoading));
  }

  Future<void> _onFetchRequested(
    ProductFetchRequested event,
    Emitter<ProductState> emit,
  ) async {
    _currentProductId = event.productId;
    _cancelToken?.cancel('Cancelled by a newer product request');
    final cancelToken = CancelToken();
    _cancelToken = cancelToken;

    if (event.showLoading) {
      emit(state.copyWith(status: ProductStatus.loading));
    }

    final result = await getProductUseCase(
      productId: event.productId,
      cancelToken: cancelToken,
    );
    if (cancelToken.isCancelled || isClosed) return;

    result.fold(
      (failure) {
        final errorStr = failure.errorMessage;
        final userFriendlyMessage = errorStr.contains('Product not found')
            ? 'المنتج غير متوفر حالياً أو تم حذفه'
            : errorStr;
        emit(
          state.copyWith(
            status: ProductStatus.failure,
            errorMessage: userFriendlyMessage,
          ),
        );
      },
      (response) => emit(
        state.copyWith(status: ProductStatus.success, product: response),
      ),
    );
  }

  Future<void> _onRefreshRequested(
    ProductRefreshRequested event,
    Emitter<ProductState> emit,
  ) async {
    final productId = _currentProductId;
    if (productId == null) return;

    _cancelToken?.cancel('Cancelled by a product refresh');
    final cancelToken = CancelToken();
    _cancelToken = cancelToken;

    if (event.showLoading) {
      emit(state.copyWith(status: ProductStatus.loading));
    }

    final result = await getProductUseCase(
      productId: productId,
      forceRefresh: true,
      cancelToken: cancelToken,
    );
    if (cancelToken.isCancelled || isClosed) return;

    result.fold(
      (failure) {
        final errorStr = failure.errorMessage;
        final userFriendlyMessage = errorStr.contains('Product not found')
            ? 'المنتج غير متوفر حالياً أو تم حذفه'
            : errorStr;
        emit(
          state.copyWith(
            status: ProductStatus.failure,
            errorMessage: userFriendlyMessage,
          ),
        );
      },
      (response) => emit(
        state.copyWith(status: ProductStatus.success, product: response),
      ),
    );
  }

  @override
  Future<void> close() {
    _cancelToken?.cancel('ProductBloc closed');
    return super.close();
  }
}
