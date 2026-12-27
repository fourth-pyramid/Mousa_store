import 'package:fpdart/fpdart.dart';
import 'package:mousa_store/core/errors/failure_mapper.dart';
import 'package:mousa_store/core/errors/failures.dart';
import 'package:mousa_store/features/auth/data/models/user.dart';
import 'package:mousa_store/features/setting_profile/data/datasources/profile_remote_data_source.dart';
import 'package:mousa_store/features/setting_profile/data/models/profile_update_response.dart';
import 'package:mousa_store/features/setting_profile/domain/repositories/setting_profile_repository.dart';

final class SettingProfileRepositoryImpl implements SettingProfileRepository {
  const SettingProfileRepositoryImpl({
    required ProfileRemoteDataSource remoteDataSource,
  }) : _remoteDataSource = remoteDataSource;

  final ProfileRemoteDataSource _remoteDataSource;

  @override
  Future<Either<Failure, User?>> getProfile() async {
    try {
      final user = await _remoteDataSource.getProfile();
      return Right(user);
    } on Object catch (e) {
      return Left(FailureMapper.fromError(e));
    }
  }

  @override
  Future<Either<Failure, ProfileUpdateResponse>> updateProfile({
    String? firstName,
    String? lastName,
    String? email,
    String? phone,
    String? oldPassword,
    String? password,
    String? confirmPassword,
  }) async {
    try {
      final response = await _remoteDataSource.updateProfile(
        firstName: firstName,
        lastName: lastName,
        email: email,
        phone: phone,
        oldPassword: oldPassword,
        password: password,
        confirmPassword: confirmPassword,
      );
      return Right(response);
    } on Object catch (e) {
      return Left(FailureMapper.fromError(e));
    }
  }
}
