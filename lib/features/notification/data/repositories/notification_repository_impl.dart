import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mousa_store/core/errors/failure_mapper.dart';
import 'package:mousa_store/core/errors/failures.dart';
import 'package:mousa_store/core/utils/json_parsers.dart';
import 'package:mousa_store/features/notification/data/datasources/notification_remote_data_source.dart';
import 'package:mousa_store/features/notification/data/models/notification_model.dart';
import 'package:mousa_store/features/notification/domain/repositories/notification_repository.dart';

final class NotificationRepositoryImpl implements NotificationRepository {
  const NotificationRepositoryImpl({
    required NotificationRemoteDataSource remoteDataSource,
  }) : _remoteDataSource = remoteDataSource;

  final NotificationRemoteDataSource _remoteDataSource;

  @override
  Future<Either<Failure, NotificationPageResult>> getNotifications({
    int page = 1,
    int limit = 10,
    bool ordersOnly = false,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _remoteDataSource.getNotifications(
        page: page,
        limit: limit,
        ordersOnly: ordersOnly,
        cancelToken: cancelToken,
      );
      final rawData = response['data'];

      final List<dynamic> data;
      final int currentPage;
      final int lastPage;
      final int total;

      if (rawData is List) {
        data = rawData;
        currentPage = page;
        lastPage = 1;
        total = rawData.length;
      } else if (rawData is Map<String, dynamic>) {
        data = (rawData['data'] as List<dynamic>?) ?? [];
        currentPage = JsonParsers.toInt(
          rawData['current_page'],
          fallback: page,
        );
        lastPage = JsonParsers.toInt(rawData['last_page'], fallback: 1);
        total = JsonParsers.toInt(rawData['total'], fallback: data.length);
      } else {
        data = [];
        currentPage = page;
        lastPage = 1;
        total = 0;
      }

      final notifications = data
          .whereType<Map<String, dynamic>>()
          .map(NotificationModel.fromJson)
          .toList();

      return Right((
        notifications: notifications,
        currentPage: currentPage,
        lastPage: lastPage,
        total: total,
      ));
    } on Object catch (e) {
      return Left(FailureMapper.fromError(e));
    }
  }
}
