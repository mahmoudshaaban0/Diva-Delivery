import 'dart:async';

import 'package:dio/dio.dart';
import 'package:diva_driver/core/constants/app_constants.dart';
import 'package:diva_driver/core/routing/app_router.dart';
import 'package:diva_driver/core/routing/app_routes.dart';
import 'package:diva_driver/core/storage/auth_token_storage.dart';

class AppInterceptors extends Interceptor {
  AppInterceptors(this._tokenStorage);

  final AuthTokenStorage _tokenStorage;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.headers[AppConstants.accept] = AppConstants.applicationJson;
    // Uploads (FormData) keep the multipart content type Dio gives them.
    if (options.data is! FormData) {
      options.headers[AppConstants.contentType] = AppConstants.applicationJson;
    }
    final token = _tokenStorage.token;
    if (token != null &&
        token.isNotEmpty &&
        !options.headers.containsKey(AppConstants.authorization)) {
      options.headers[AppConstants.authorization] = 'Bearer $token';
    }
    super.onRequest(options, handler);
  }

  /// A `token_missing` / `token_invalid` answer while signed in means the
  /// session is gone (revoked, or signed in elsewhere): clear it and go back
  /// to login. `DioConsumer` then fails the call with
  /// `SessionExpiredException`.
  @override
  Future<void> onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) async {
    final data = response.data;
    if (_tokenStorage.isSignedIn &&
        data is Map<String, dynamic> &&
        data['result'] is Map<String, dynamic> &&
        AppConstants.sessionErrorCodes.contains(
          (data['result'] as Map<String, dynamic>)['error'],
        )) {
      await _tokenStorage.clear();
      // Next event-loop turn: the failing call finishes (and its cubit
      // emits) before navigation disposes the screen that made it.
      Timer.run(() => AppRouter.router.goNamed(AppRoutes.login.name));
    }
    handler.next(response);
  }
}
