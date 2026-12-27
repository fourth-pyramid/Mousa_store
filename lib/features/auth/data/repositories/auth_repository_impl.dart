import 'package:fpdart/fpdart.dart';
import 'package:mousa_store/core/errors/failure_mapper.dart';
import 'package:mousa_store/core/errors/failures.dart';
import 'package:mousa_store/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:mousa_store/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:mousa_store/features/auth/data/models/login_response.dart';
import 'package:mousa_store/features/auth/data/models/otp_response.dart';
import 'package:mousa_store/features/auth/data/models/signup_response.dart';
import 'package:mousa_store/features/auth/domain/entities/auth_exceptions.dart';
import 'package:mousa_store/features/auth/domain/repositories/auth_repository.dart';

final class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl({
    required AuthRemoteDataSource remoteDataSource,
    required AuthLocalDataSource localDataSource,
  }) : _remoteDataSource = remoteDataSource,
       _localDataSource = localDataSource;

  final AuthRemoteDataSource _remoteDataSource;
  final AuthLocalDataSource _localDataSource;

  @override
  Future<Either<Failure, LoginResponse>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _remoteDataSource.login(
        email: email,
        password: password,
      );

      if (response.success &&
          response.token != null &&
          response.refreshToken != null) {
        await _localDataSource.saveTokens(
          accessToken: response.token!,
          refreshToken: response.refreshToken,
        );
        if (response.user != null) {
          await _localDataSource.saveUser(response.user!);
          await _localDataSource.onUserLoggedIn(
            token: response.token!,
            user: response.user!,
          );
        }
      }

      return Right(response);
    } on EmailNotVerifiedException catch (e) {
      return Left(Failure.auth(e.message));
    } on Object catch (e) {
      return Left(FailureMapper.fromError(e));
    }
  }

  @override
  Future<Either<Failure, SignupResponse>> signup({
    required String firstName,
    required String lastName,
    required String email,
    required String phone,
    required String password,
    required String passwordConfirmation,
  }) async {
    try {
      final response = await _remoteDataSource.signup(
        firstName: firstName,
        lastName: lastName,
        email: email,
        phone: phone,
        password: password,
        passwordConfirmation: passwordConfirmation,
      );
      return Right(response);
    } on Object catch (e) {
      return Left(FailureMapper.fromError(e));
    }
  }

  @override
  Future<Either<Failure, OtpResponse>> verifyOtp({
    required String email,
    required String otp,
  }) async {
    try {
      final response = await _remoteDataSource.verifyOtp(
        email: email,
        otp: otp,
      );
      return Right(response);
    } on Object catch (e) {
      return Left(FailureMapper.fromError(e));
    }
  }

  @override
  Future<Either<Failure, OtpResponse>> resendOtp({
    required String email,
  }) async {
    try {
      final response = await _remoteDataSource.resendOtp(email: email);
      return Right(response);
    } on Object catch (e) {
      return Left(FailureMapper.fromError(e));
    }
  }

  @override
  Future<Either<Failure, OtpResponse>> sendEmailForForgotPassword({
    required String email,
  }) async {
    try {
      final response = await _remoteDataSource.sendEmailForForgotPassword(
        email: email,
      );
      return Right(response);
    } on Object catch (e) {
      return Left(FailureMapper.fromError(e));
    }
  }

  @override
  Future<Either<Failure, OtpResponse>> verifyForgotPasswordOtp({
    required String email,
    required String otp,
  }) async {
    try {
      final response = await _remoteDataSource.verifyForgotPasswordOtp(
        email: email,
        otp: otp,
      );
      return Right(response);
    } on Object catch (e) {
      return Left(FailureMapper.fromError(e));
    }
  }

  @override
  Future<Either<Failure, OtpResponse>> resendForgotPasswordOtp({
    required String email,
  }) async {
    try {
      final response = await _remoteDataSource.resendForgotPasswordOtp(
        email: email,
      );
      return Right(response);
    } on Object catch (e) {
      return Left(FailureMapper.fromError(e));
    }
  }

  @override
  Future<Either<Failure, OtpResponse>> resetPassword({
    required String email,
    required String newPassword,
    required String passwordConfirm,
    required String resetToken,
  }) async {
    try {
      final response = await _remoteDataSource.resetPassword(
        email: email,
        newPassword: newPassword,
        passwordConfirm: passwordConfirm,
        resetToken: resetToken,
      );
      return Right(response);
    } on Object catch (e) {
      return Left(FailureMapper.fromError(e));
    }
  }
}
