import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mousa_store/core/utils/event_transformers.dart';
import 'package:mousa_store/features/auth/domain/usecases/forgot_password_use_case.dart';
import 'package:mousa_store/features/auth/presentation/bloc/forgot_password_event.dart';
import 'package:mousa_store/features/auth/presentation/bloc/forgot_password_state.dart';

export 'package:mousa_store/features/auth/presentation/bloc/forgot_password_event.dart';
export 'package:mousa_store/features/auth/presentation/bloc/forgot_password_state.dart';

final class ForgotPasswordBloc
    extends Bloc<ForgotPasswordEvent, ForgotPasswordState> {
  ForgotPasswordBloc({required ForgotPasswordUseCase forgotPasswordUseCase})
    : _forgotPasswordUseCase = forgotPasswordUseCase,
      super(const ForgotPasswordInitial()) {
    on<ForgotPasswordSubmitted>(_onSubmitted, transformer: droppable());
  }

  final ForgotPasswordUseCase _forgotPasswordUseCase;

  Future<void> _onSubmitted(
    ForgotPasswordSubmitted event,
    Emitter<ForgotPasswordState> emit,
  ) async {
    emit(const ForgotPasswordLoading());
    final result = await _forgotPasswordUseCase(email: event.email);
    result.fold(
      (failure) => emit(ForgotPasswordFailure(failure.errorMessage)),
      (response) {
        if (response.success) {
          emit(ForgotPasswordSuccess(response: response, email: event.email));
        } else {
          emit(ForgotPasswordFailure(response.message));
        }
      },
    );
  }
}
