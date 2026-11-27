import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_bloc_template/base/constants/remote/http_header_constants.dart';
import 'package:flutter_bloc_template/data/data_source/local/app_shared_preferences.dart';
import 'package:injectable/injectable.dart';

@lazySingleton
class RefreshTokenInterceptor extends QueuedInterceptor {
  final AppSharedPreferences sharedPreferences;
  final Dio dio;

  RefreshTokenInterceptor(
    this.sharedPreferences,
    this.dio,
  );

  @override
  void onRequest(
      RequestOptions options, RequestInterceptorHandler handler) async {
    final token = await sharedPreferences.accessToken;
    if (token.isNotEmpty) {
      options.headers[HttpHeaderConstants.authorization] =
          '${HttpHeaderConstants.bearer} $token';
    }
    super.onRequest(options, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (_isUnauthorized(err)) {
      handler.next(err);
      return;
    }
    handler.next(err);
  }

  bool _isUnauthorized(DioException err) {
    return err.response?.statusCode == HttpStatus.unauthorized;
  }
}
