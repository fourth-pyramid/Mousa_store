import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mousa_store/core/errors/failures.dart';
import 'package:mousa_store/features/profile/data/models/contact_model.dart';

abstract interface class ContactRepository {
  Future<Either<Failure, ContactModel>> getContactInfo({
    CancelToken? cancelToken,
  });
}
