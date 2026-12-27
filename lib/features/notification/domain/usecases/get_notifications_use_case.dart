import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mousa_store/core/errors/failures.dart';
import 'package:mousa_store/features/notification/domain/repositories/notification_repository.dart';

class GetNotificationsUseCase {
  const GetNotificationsUseCase(this._repository);

  final NotificationRepository _repository;

  Future<Either<Failure, NotificationPageResult>> call({
    int page = 1,
    int limit = 10,
    bool ordersOnly = false,
    CancelToken? cancelToken,
  }) => _repository.getNotifications(
    page: page,
    limit: limit,
    ordersOnly: ordersOnly,
    cancelToken: cancelToken,
  );
}
