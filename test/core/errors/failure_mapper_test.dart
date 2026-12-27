import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mousa_store/core/errors/failure_mapper.dart';
import 'package:mousa_store/core/errors/failures.dart';

void main() {
  final reqOptions = RequestOptions(path: '/test');

  group('FailureMapper', () {
    test('returns Failure unchanged when input is already a Failure', () {
      const failure = Failure.cache('cache miss');
      expect(FailureMapper.fromError(failure), same(failure));
    });

    test('maps 401 and 403 DioException to AuthFailure', () {
      final err401 = DioException(
        requestOptions: reqOptions,
        message: 'Unauthorized',
        response: Response<void>(requestOptions: reqOptions, statusCode: 401),
      );
      final err403 = DioException(
        requestOptions: reqOptions,
        message: 'Forbidden',
        response: Response<void>(requestOptions: reqOptions, statusCode: 403),
      );

      expect(FailureMapper.fromError(err401), isA<AuthFailure>());
      expect(FailureMapper.fromError(err403), isA<AuthFailure>());
    });

    test('maps 422 DioException to ValidationFailure', () {
      final err = DioException(
        requestOptions: reqOptions,
        message: 'Invalid phone number',
        response: Response<void>(requestOptions: reqOptions, statusCode: 422),
      );

      final result = FailureMapper.fromError(err);
      expect(result, isA<ValidationFailure>());
      expect(result.errorMessage, 'Invalid phone number');
    });

    test('maps connection and timeout DioExceptions to NetworkFailure', () {
      for (final type in [
        DioExceptionType.connectionError,
        DioExceptionType.connectionTimeout,
        DioExceptionType.receiveTimeout,
        DioExceptionType.sendTimeout,
      ]) {
        final err = DioException(
          requestOptions: reqOptions,
          type: type,
          message: 'No connection',
        );
        expect(FailureMapper.fromError(err), isA<NetworkFailure>());
      }
    });

    test('maps other DioException to ServerFailure with statusCode', () {
      final err = DioException(
        requestOptions: reqOptions,
        type: DioExceptionType.badResponse,
        message: 'Service unavailable',
        response: Response<void>(requestOptions: reqOptions, statusCode: 503),
      );

      final result = FailureMapper.fromError(err);
      expect(result, isA<ServerFailure>());
      expect((result as ServerFailure).statusCode, 503);
    });

    test('maps non-Dio errors to UnknownFailure and strips Exception prefix', () {
      final result = FailureMapper.fromError(Exception('Custom failure'));
      expect(result, isA<UnknownFailure>());
      expect(result.errorMessage, 'Custom failure');
    });
  });
}
