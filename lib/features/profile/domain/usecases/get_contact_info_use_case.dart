import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mousa_store/core/errors/failures.dart';
import 'package:mousa_store/features/profile/data/models/contact_model.dart';
import 'package:mousa_store/features/profile/domain/repositories/contact_repository.dart';

class GetContactInfoUseCase {
  const GetContactInfoUseCase(this._repository);

  final ContactRepository _repository;

  Future<Either<Failure, ContactModel>> call({CancelToken? cancelToken}) =>
      _repository.getContactInfo(cancelToken: cancelToken);
}
