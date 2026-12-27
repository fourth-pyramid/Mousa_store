import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mousa_store/core/utils/event_transformers.dart';
import 'package:mousa_store/features/auth/domain/usecases/reset_password_use_case.dart';
import 'package:mousa_store/features/auth/presentation/bloc/reset_password_event.dart';
import 'package:mousa_store/features/auth/presentation/bloc/reset_password_state.dart';

export 'package:mousa_store/features/auth/presentation/bloc/reset_password_event.dart';
export 'package:mousa_store/features/auth/presentation/bloc/reset_password_state.dart';

final class ResetPasswordBloc
    extends Bloc<ResetPasswordEvent, ResetPasswordState> {
  ResetPasswordBloc({required ResetPasswordUseCase resetPasswordUseCase})
    : _resetPasswordUseCase = resetPasswordUseCase,
      super(const ResetPasswordInitial()) {
    on<ResetPasswordSubmitted>(_onSubmitted, transformer: droppable());
  }

  final ResetPasswordUseCase _resetPasswordUseCase;

  Future<void> _onSubmitted(
    ResetPasswordSubmitted event,
    Emitter<ResetPasswordState> emit,
  ) async {
    if (event.newPassword != event.passwordConfirm) {
      emit(const ResetPasswordFailure('Passwords do not match'));
      return;
    }

    emit(const ResetPasswordLoading());
    final result = await _resetPasswordUseCase(
      email: event.email,
      newPassword: event.newPassword,
      passwordConfirm: event.passwordConfirm,
      resetToken: event.resetToken,
    );
    result.fold(
      (failure) => emit(ResetPasswordFailure(failure.errorMessage)),
      (response) {
        if (response.success) {
          emit(ResetPasswordSuccess(response));
        } else {
          emit(ResetPasswordFailure(response.message));
        }
      },
    );
  }
}
