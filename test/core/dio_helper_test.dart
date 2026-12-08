import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mousa_store/core/service/cache_helper.dart';
import 'package:mousa_store/core/service/dio_helper.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _StubAdapter implements HttpClientAdapter {
  _StubAdapter(this._handler);

  final Future<ResponseBody> Function(RequestOptions options) _handler;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) => _handler(options);

  @override
  void close({bool force = false}) {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    await CacheHelper.init();
    DioHelper.init();
    DioHelper.onSessionExpired = null;
  });

  group('DioHelper & CustomDioError Tests', () {
    test('CustomDioError retains message and status code', () {
      final dioException = DioException(
        requestOptions: RequestOptions(path: '/test'),
        type: DioExceptionType.badResponse,
        response: Response(
          requestOptions: RequestOptions(path: '/test'),
          statusCode: 404,
        ),
      );

      final customError = CustomDioError(
        message: 'Not Found',
        statusCode: 404,
        originalException: dioException,
      );

      expect(customError.message, equals('Not Found'));
      expect(customError.statusCode, equals(404));
      expect(customError.toString(), equals('Not Found'));
    });

    test('DuplicateRequestInterceptor passes non-GET requests immediately', () {
      final interceptor = DuplicateRequestInterceptor();

      final options = RequestOptions(
        path: '/orders',
        method: 'POST',
        data: {'item_id': 1},
      );

      interceptor.onRequest(options, RequestInterceptorHandler());

      // Verify no exceptions were thrown
      expect(options.method, equals('POST'));
    });

    test('clearToken and empty setToken remove Authorization header', () {
      DioHelper.setToken('abc-123');
      expect(
        DioHelper.dio.options.headers['Authorization'],
        equals('Bearer abc-123'),
      );

      DioHelper.clearToken();
      expect(DioHelper.dio.options.headers.containsKey('Authorization'), isFalse);

      DioHelper.setToken('xyz-456');
      DioHelper.setToken('');
      expect(DioHelper.dio.options.headers.containsKey('Authorization'), isFalse);
    });

    test(
      'concurrent 401 responses coalesce refresh and fire onSessionExpired once',
      () async {
        await CacheHelper.saveRefreshToken('expired-refresh');

        var refreshCalls = 0;
        var sessionExpiredCalls = 0;
        DioHelper.onSessionExpired = () {
          sessionExpiredCalls++;
        };

        DioHelper.dio.httpClientAdapter = _StubAdapter((options) async {
          if (options.path.contains('refresh')) {
            refreshCalls++;
            await Future<void>.delayed(const Duration(milliseconds: 30));
            return ResponseBody.fromString(
              jsonEncode({'success': false, 'message': 'Invalid refresh'}),
              401,
              headers: {
                Headers.contentTypeHeader: [Headers.jsonContentType],
              },
            );
          }
          return ResponseBody.fromString(
            jsonEncode({'message': 'Unauthenticated'}),
            401,
            headers: {
              Headers.contentTypeHeader: [Headers.jsonContentType],
            },
          );
        });

        await Future.wait([
          DioHelper.getData(url: 'home/banners').catchError(
            (_) => Response<dynamic>(requestOptions: RequestOptions()),
          ),
          DioHelper.getData(url: 'home/brands').catchError(
            (_) => Response<dynamic>(requestOptions: RequestOptions()),
          ),
          DioHelper.getData(url: 'home/categories').catchError(
            (_) => Response<dynamic>(requestOptions: RequestOptions()),
          ),
        ]);

        expect(refreshCalls, equals(1));
        expect(sessionExpiredCalls, equals(1));
      },
    );
  });
}
