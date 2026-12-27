import 'package:fpdart/fpdart.dart';
import 'package:mousa_store/core/errors/failures.dart';
import 'package:mousa_store/features/auth/data/models/login_response.dart';
import 'package:mousa_store/features/auth/data/models/otp_response.dart';
import 'package:mousa_store/features/auth/data/models/signup_response.dart';

abstract interface class AuthRepository {
  Future<Either<Failure, LoginResponse>> login({
    required String email,
    required String password,
  });

  Future<Either<Failure, SignupResponse>> signup({
    required String firstName,
    required String lastName,
    required String email,
    required String phone,
    required String password,
    required String passwordConfirmation,
  });

  Future<Either<Failure, OtpResponse>> verifyOtp({
    required String email,
    required String otp,
  });

  Future<Either<Failure, OtpResponse>> resendOtp({required String email});

  Future<Either<Failure, OtpResponse>> sendEmailForForgotPassword({
    required String email,
  });

  Future<Either<Failure, OtpResponse>> verifyForgotPasswordOtp({
    required String email,
    required String otp,
  });

  Future<Either<Failure, OtpResponse>> resendForgotPasswordOtp({
    required String email,
  });

  Future<Either<Failure, OtpResponse>> resetPassword({
    required String email,
    required String newPassword,
    required String passwordConfirm,
    required String resetToken,
  });
}
