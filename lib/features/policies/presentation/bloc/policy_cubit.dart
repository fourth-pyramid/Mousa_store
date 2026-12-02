import 'package:mousa_store/core/enums/request_status.dart';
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

class PolicyCubit extends SafeCubit<PolicyState> {
  PolicyCubit({required this.getPolicyPageUseCase})
    : super(const PolicyState());

  final GetPolicyPageUseCase getPolicyPageUseCase;

  Future<void> loadPage(String slug) async {
    emit(state.copyWith(status: RequestStatus.loading, isNotFound: false));
    try {
      final page = await getPolicyPageUseCase(slug);
      emit(state.copyWith(status: RequestStatus.success, page: page));
    } on PolicyNotFoundException catch (e) {
      emit(
        state.copyWith(
          status: RequestStatus.failure,
          isNotFound: true,
          errorMessage: e.message,
        ),
      );
    } on Object catch (e) {
      emit(
        state.copyWith(
          status: RequestStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }
}
