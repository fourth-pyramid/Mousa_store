import 'package:fpdart/fpdart.dart';
import 'package:mousa_store/core/errors/failures.dart';
import 'package:mousa_store/features/auth/data/models/user.dart';
import 'package:mousa_store/features/setting_profile/data/models/profile_update_response.dart';

abstract interface class SettingProfileRepository {
  Future<Either<Failure, User?>> getProfile();
  Future<Either<Failure, ProfileUpdateResponse>> updateProfile({
    String? firstName,
    String? lastName,
    String? email,
    String? phone,
    String? oldPassword,
    String? password,
    String? confirmPassword,
  });
}
