import 'package:dio/dio.dart';
import 'package:mousa_store/core/errors/failures.dart';
import 'package:mousa_store/core/utils/error_sanitizer.dart';

abstract final class FailureMapper {
  static Failure fromError(Object error) {
    if (error is Failure) return error;
    if (error is DioException) {
      final message = sanitizeErrorMessage(error.message ?? '$error');
      final statusCode = error.response?.statusCode;
      if (statusCode == 401 || statusCode == 403) {
        return Failure.auth(message);
      }
      if (statusCode == 422) {
        return Failure.validation(message);
      }
      if (error.type == DioExceptionType.connectionError ||
          error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.receiveTimeout ||
          error.type == DioExceptionType.sendTimeout) {
        return Failure.network(message);
      }
      return Failure.server(message, statusCode);
    }
    return Failure.unknown(sanitizeErrorMessage('$error'));
  }
}
