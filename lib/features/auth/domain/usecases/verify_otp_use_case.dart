import 'package:fpdart/fpdart.dart';
import 'package:mousa_store/core/errors/failures.dart';
import 'package:mousa_store/features/auth/data/models/otp_response.dart';
import 'package:mousa_store/features/auth/domain/repositories/auth_repository.dart';

class VerifyOtpUseCase {
  const VerifyOtpUseCase(this._repository);
  final AuthRepository _repository;

  Future<Either<Failure, OtpResponse>> verifySignupOtp({
    required String email,
    required String otp,
  }) => _repository.verifyOtp(email: email, otp: otp);

  Future<Either<Failure, OtpResponse>> verifyForgotPasswordOtp({
    required String email,
    required String otp,
  }) => _repository.verifyForgotPasswordOtp(email: email, otp: otp);
}
