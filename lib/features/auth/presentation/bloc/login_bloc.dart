import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mousa_store/core/errors/failures.dart';
import 'package:mousa_store/core/utils/event_transformers.dart';
import 'package:mousa_store/features/auth/domain/usecases/login_use_case.dart';
import 'package:mousa_store/features/auth/presentation/bloc/login_event.dart';
import 'package:mousa_store/features/auth/presentation/bloc/login_state.dart';

export 'package:mousa_store/features/auth/presentation/bloc/login_event.dart';
export 'package:mousa_store/features/auth/presentation/bloc/login_state.dart';

final class LoginBloc extends Bloc<LoginEvent, LoginState> {
  LoginBloc({required LoginUseCase loginUseCase})
    : _loginUseCase = loginUseCase,
      super(const LoginInitial()) {
    on<LoginSubmitted>(_onSubmitted, transformer: droppable());
  }

  final LoginUseCase _loginUseCase;

  Future<void> _onSubmitted(
    LoginSubmitted event,
    Emitter<LoginState> emit,
  ) async {
    emit(const LoginLoading());
    final result = await _loginUseCase(
      email: event.email,
      password: event.password,
    );
    result.fold(
      (failure) {
        if (failure is AuthFailure) {
          emit(LoginEmailNotVerified(message: failure.errorMessage));
        } else {
          emit(LoginFailure(failure.errorMessage));
        }
      },
      (response) {
        if (response.success) {
          emit(LoginSuccess(response));
        } else {
          emit(LoginFailure(response.message));
        }
      },
    );
  }
}
