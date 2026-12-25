import 'dart:developer' as developer;

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// Mencatat kegagalan tanpa isi datanya, dan hanya pada build debug.
///
/// Hanya tipe error yang ditulis. `toString()` milik `DatabaseException` memuat
/// argumen SQL, termasuk judul dan isi catatan.
void logFailure(String operation, Object error) {
  if (kDebugMode) {
    developer.log('$operation gagal: ${error.runtimeType}', name: 'app');
  }
}

/// Ringkasan permintaan tanpa query string, header, atau body.
String describeRequest(RequestOptions options) =>
    '${options.method} ${options.uri.host}${options.uri.path}';

/// Log HTTP yang tidak pernah memuat query string, header, atau body.
class RedactedLogInterceptor extends Interceptor {
  RedactedLogInterceptor(this._write);

  final void Function(String line) _write;

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    _write(
      '${describeRequest(response.requestOptions)} ${response.statusCode}',
    );
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final status = err.response?.statusCode ?? err.type.name;
    _write('${describeRequest(err.requestOptions)} $status');
    handler.next(err);
  }
}
