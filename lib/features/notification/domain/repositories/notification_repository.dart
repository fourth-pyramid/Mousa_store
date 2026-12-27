import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mousa_store/core/errors/failures.dart';
import 'package:mousa_store/features/notification/data/models/notification_model.dart';

typedef NotificationPageResult = ({
  List<NotificationModel> notifications,
  int currentPage,
  int lastPage,
  int total,
});

abstract interface class NotificationRepository {
  Future<Either<Failure, NotificationPageResult>> getNotifications({
    int page = 1,
    int limit = 10,
    bool ordersOnly = false,
    CancelToken? cancelToken,
  });
}
