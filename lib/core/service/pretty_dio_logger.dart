import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:mousa_store/core/utils/app_logger.dart';

class PrettyDioLogger extends Interceptor {
  // ponytail: simple int counter avoids any external dependency
  static int _requestCounter = 0;
  final _startTimes = <String, DateTime>{};

  static String _timestamp() {
    final now = DateTime.now();
    return '${now.hour.toString().padLeft(2, '0')}:'
        '${now.minute.toString().padLeft(2, '0')}:'
        '${now.second.toString().padLeft(2, '0')}.'
        '${now.millisecond.toString().padLeft(3, '0')}';
  }

  static String _requestKey(RequestOptions o) =>
      '${o.method}::${o.uri}::${o.hashCode}';

  static String _pathWithQuery(Uri uri) =>
      uri.hasQuery ? '${uri.path}?${uri.query}' : uri.path;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final id = ++_requestCounter;
    options.extra['_reqId'] = id;
    _startTimes[_requestKey(options)] = DateTime.now();

    _print('┌── ☁️  REQUEST #$id [${_timestamp()}]');
    _print('│ ${options.method} ${_pathWithQuery(options.uri)}');
    _print('└────────────────────────────────────────');
    super.onRequest(options, handler);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    final id = response.requestOptions.extra['_reqId'] ?? '?';
    final elapsed = _elapsed(response.requestOptions);
    final code = response.statusCode ?? 0;
    final icon = code < 300 ? '✅' : (code < 500 ? '⚠️' : '🔴');

    _print('┌── $icon RESPONSE #$id [$code] +${elapsed}ms [${_timestamp()}]');
    _print('│ ${_pathWithQuery(response.requestOptions.uri)}');
    _print('│ Size: ${_responseSize(response)}');
    _print('└────────────────────────────────────────');
    super.onResponse(response, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final id = err.requestOptions.extra['_reqId'] ?? '?';
    final elapsed = _elapsed(err.requestOptions);
    final code = err.response?.statusCode ?? 'ERR';

    // Don't log cancelled requests as errors — they're intentional
    if (err.type == DioExceptionType.cancel) {
      _print(
        '🚫 CANCELLED #$id +${elapsed}ms — ${_pathWithQuery(err.requestOptions.uri)}',
      );
      super.onError(err, handler);
      return;
    }

    _print('┌── 🔴 ERROR #$id [$code] +${elapsed}ms [${_timestamp()}]');
    _print('│ ${_pathWithQuery(err.requestOptions.uri)}');
    _print('│ ${err.type.name}');
    _print('└────────────────────────────────────────');
    super.onError(err, handler);
  }

  // ─── helpers ───────────────────────────────────────────────────────────────

  int _elapsed(RequestOptions options) {
    final start = _startTimes.remove(_requestKey(options));
    if (start == null) return 0;
    return DateTime.now().difference(start).inMilliseconds;
  }

  static String _formatBytes(int bytes) {
    final kb = bytes / 1024;
    return kb < 1 ? '$bytes B' : '${kb.toStringAsFixed(1)} KB';
  }

  static String _responseSize(Response<dynamic> response) {
    final contentLength = int.tryParse(
      response.headers.value(Headers.contentLengthHeader) ?? '',
    );
    if (contentLength != null && contentLength >= 0) {
      return _formatBytes(contentLength);
    }
    final data = response.data;
    if (data == null) return '0 B';
    try {
      final bytes = utf8.encode(data is String ? data : jsonEncode(data));
      return _formatBytes(bytes.length);
    } on Object catch (_) {
      return '? B';
    }
  }

  void _print(String text) => AppLogger.debug(text);
}
