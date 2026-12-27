import 'package:dio/dio.dart';
import 'package:mousa_store/core/enums/request_status.dart';
import 'package:mousa_store/core/errors/failures.dart';
import 'package:mousa_store/core/utils/safe_cubit.dart';
import 'package:mousa_store/features/policies/data/models/policy_page_model.dart';
import 'package:mousa_store/features/policies/domain/usecases/get_policy_page_use_case.dart';

class PolicyState {
  const PolicyState({
    this.status = RequestStatus.initial,
    this.page,
    this.isNotFound = false,
    this.errorMessage,
  });

  final RequestStatus status;
  final PolicyPageModel? page;
  final bool isNotFound;
  final String? errorMessage;

  PolicyState copyWith({
    RequestStatus? status,
    PolicyPageModel? page,
    bool? isNotFound,
    String? errorMessage,
  }) => PolicyState(
    status: status ?? this.status,
    page: page ?? this.page,
    isNotFound: isNotFound ?? this.isNotFound,
    errorMessage: errorMessage ?? this.errorMessage,
  );
}

final class PolicyCubit extends SafeCubit<PolicyState> {
  PolicyCubit({required this.getPolicyPageUseCase})
    : super(const PolicyState());

  final GetPolicyPageUseCase getPolicyPageUseCase;
  CancelToken? _cancelToken;

  Future<void> loadPage(String slug) async {
    _cancelToken?.cancel('Cancelled by a newer policy request');
    final cancelToken = CancelToken();
    _cancelToken = cancelToken;

    emit(state.copyWith(status: RequestStatus.loading, isNotFound: false));
    final result = await getPolicyPageUseCase(slug, cancelToken: cancelToken);
    if (cancelToken.isCancelled || isClosed) return;

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: RequestStatus.failure,
          isNotFound: failure is ServerFailure && failure.statusCode == 404,
          errorMessage: failure.errorMessage,
        ),
      ),
      (page) => emit(
        state.copyWith(status: RequestStatus.success, page: page),
      ),
    );
  }

  @override
  Future<void> close() {
    _cancelToken?.cancel('PolicyCubit closed');
    return super.close();
  }
}
