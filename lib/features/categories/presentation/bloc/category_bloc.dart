import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mousa_store/features/categories/domain/usecases/get_categories_use_case.dart';
import 'package:mousa_store/features/categories/presentation/bloc/category_event.dart';
import 'package:mousa_store/features/categories/presentation/bloc/category_state.dart';

export 'category_event.dart';
export 'category_state.dart';

final class CategoryBloc extends Bloc<CategoryEvent, CategoryState> {
  CategoryBloc({required this.getCategoriesUseCase})
    : super(const CategoryState()) {
    on<CategoryFetchStarted>(_onFetchCategories);
    on<CategoryRefreshRequested>(_onFetchCategories);
  }

  final GetCategoriesUseCase getCategoriesUseCase;
  CancelToken? _cancelToken;

  Future<void> _onFetchCategories(
    CategoryEvent event,
    Emitter<CategoryState> emit,
  ) async {
    _cancelToken?.cancel('Cancelled by a newer categories request');
    final cancelToken = CancelToken();
    _cancelToken = cancelToken;

    emit(state.copyWith(status: CategoryStatus.loading, errorMessage: null));
    final result = await getCategoriesUseCase(cancelToken: cancelToken);
    if (cancelToken.isCancelled || isClosed) return;

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: CategoryStatus.failure,
          errorMessage: failure.errorMessage,
        ),
      ),
      (categories) => emit(
        state.copyWith(
          status: CategoryStatus.success,
          categories: categories,
          errorMessage: null,
        ),
      ),
    );
  }

  @override
  Future<void> close() {
    _cancelToken?.cancel('CategoryBloc closed');
    return super.close();
  }
}
