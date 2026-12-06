import 'package:dio/dio.dart';
import 'package:limitless_code_template/core/constants/app_constants.dart';
import 'package:limitless_code_template/core/storage/auth_token_storage.dart';

class AppInterceptors extends Interceptor {
  AppInterceptors(this._tokenStorage);

  final AuthTokenStorage _tokenStorage;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.headers[AppConstants.accept] = AppConstants.applicationJson;
    options.headers[AppConstants.contentType] = AppConstants.applicationJson;
    final token = _tokenStorage.token;
    if (token != null &&
        token.isNotEmpty &&
        !options.headers.containsKey(AppConstants.authorization)) {
      options.headers[AppConstants.authorization] = 'Bearer $token';
    }
    super.onRequest(options, handler);
  }

  @override
  dynamic onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    super.onResponse(response, handler);
  }
}
