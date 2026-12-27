import 'package:fpdart/fpdart.dart';
import 'package:mousa_store/core/errors/failures.dart';
import 'package:mousa_store/features/auth/data/models/otp_response.dart';
import 'package:mousa_store/features/auth/domain/repositories/auth_repository.dart';

class ResendOtpUseCase {
  const ResendOtpUseCase(this._repository);
  final AuthRepository _repository;

  Future<Either<Failure, OtpResponse>> resendSignupOtp({
    required String email,
  }) => _repository.resendOtp(email: email);

  Future<Either<Failure, OtpResponse>> resendForgotPasswordOtp({
    required String email,
  }) => _repository.resendForgotPasswordOtp(email: email);
}
