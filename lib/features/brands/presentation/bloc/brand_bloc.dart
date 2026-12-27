import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mousa_store/features/brands/domain/usecases/get_brands_use_case.dart';
import 'package:mousa_store/features/brands/presentation/bloc/brand_event.dart';
import 'package:mousa_store/features/brands/presentation/bloc/brand_state.dart';

export 'brand_event.dart';
export 'brand_state.dart';

final class BrandBloc extends Bloc<BrandEvent, BrandState> {
  BrandBloc({required this.getBrandsUseCase}) : super(const BrandState()) {
    on<BrandFetchStarted>(_onFetchBrands);
    on<BrandRefreshRequested>(_onFetchBrands);
  }

  final GetBrandsUseCase getBrandsUseCase;
  CancelToken? _cancelToken;

  Future<void> _onFetchBrands(
    BrandEvent event,
    Emitter<BrandState> emit,
  ) async {
    _cancelToken?.cancel('Cancelled by a newer brands request');
    final cancelToken = CancelToken();
    _cancelToken = cancelToken;

    emit(state.copyWith(status: BrandStatus.loading, errorMessage: null));
    final result = await getBrandsUseCase(cancelToken: cancelToken);
    if (cancelToken.isCancelled || isClosed) return;

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: BrandStatus.failure,
          errorMessage: failure.errorMessage,
        ),
      ),
      (brands) => emit(
        state.copyWith(
          status: BrandStatus.success,
          brands: brands,
          errorMessage: null,
        ),
      ),
    );
  }

  @override
  Future<void> close() {
    _cancelToken?.cancel('BrandBloc closed');
    return super.close();
  }
}
