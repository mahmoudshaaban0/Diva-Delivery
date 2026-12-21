import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:diva_driver/core/constants/app_constants.dart';
import 'package:diva_driver/core/constants/env.dart';
import 'package:diva_driver/core/error/exceptions.dart';
import 'package:diva_driver/core/networking/api_consumer.dart';
import 'package:diva_driver/core/networking/status_code.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';

/// One instance for the app: the shared [Dio] gets its interceptors
/// (`AppInterceptors`, `PrettyDioLogger` in debug) once, in
/// `CoreInjectableModule.dio`. Adding them here again would run (and log)
/// every request once per data source.
@LazySingleton(as: ApiConsumer)
class DioConsumer implements ApiConsumer {
  DioConsumer({required this.client}) {
    (client.httpClientAdapter as IOHttpClientAdapter).createHttpClient = () {
      final httpClient = HttpClient();

      // Only bypass certificate validation in debug mode
      if (kDebugMode) {
        // In debug mode, bypass certificate validation
        httpClient.badCertificateCallback = (cert, host, port) => true;
      } else {
        // In release mode, verify certificates properly
        // This means use the system’s default certificate validation, so only
        // valid, trusted SSL certificates are accepted.
        httpClient.badCertificateCallback = null;
      }

      return httpClient;
    };

    client.options
      ..baseUrl = Env.baseUrl
      ..responseType = ResponseType.json
      ..followRedirects = false
      ..connectTimeout = const Duration(seconds: 30)
      ..receiveTimeout = const Duration(seconds: 30)
      ..sendTimeout = const Duration(seconds: 30)
      ..validateStatus = (status) {
        return status! < StatusCode.internalServerError;
      };
  }
  final Dio client;

  @override
  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final response = await client.get<dynamic>(
        path,
        queryParameters: queryParameters,
        data: jsonEncode({}), // Send empty JSON body with GET request
      );
      return _handleResponseAsJson(response);
    } on DioException catch (error) {
      _handleDioError(error);
    }
  }

  @override
  Future<dynamic> post(
    String path, {
    Map<String, dynamic>? body,
    Map<String, dynamic>? queryParameters,
    void Function(int sent, int total)? onSendProgress,
  }) async {
    try {
      final response = await client.post<dynamic>(
        path,
        queryParameters: queryParameters,
        data: body,
        onSendProgress: onSendProgress,
      );
      return _handleResponseAsJson(response);
    } on DioException catch (error) {
      _handleDioError(error);
    }
  }

  @override
  Future<dynamic> put(
    String path, {
    Map<String, dynamic>? body,
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final response = await client.put<dynamic>(
        path,
        queryParameters: queryParameters,
        data: body,
      );
      return _handleResponseAsJson(response);
    } on DioException catch (error) {
      _handleDioError(error);
    }
  }

  @override
  Future<dynamic> auth(
    String path, {
    Map<String, dynamic>? body,
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
  }) async {
    try {
      final response = await client.post<dynamic>(
        path,
        queryParameters: queryParameters,
        data: body,
        options: Options(headers: headers),
      );
      return _handleResponseAsJson(response);
    } on DioException catch (error) {
      _handleDioError(error);
    }
  }

  @override
  Future<dynamic> delete(
    String path, {
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
  }) async {
    try {
      final response = await client.delete<dynamic>(
        path,
        queryParameters: queryParameters,
        options: Options(headers: headers),
      );
      return _handleResponseAsJson(response);
    } on DioException catch (error) {
      _handleDioError(error);
    }
  }

  @override
  Future<dynamic> multipart(
    String path, {
    Map<String, dynamic>? body,
    String? filePath,
    String fileField = 'file',
    Map<String, String>? headers,
    void Function(int sent, int total)? onSendProgress,
  }) async {
    try {
      final formData = FormData.fromMap({
        ...?body,
        if (filePath != null)
          fileField: await MultipartFile.fromFile(
            filePath,
            filename: filePath.split('/').last,
          ),
      });
      // Dio sets `multipart/form-data; boundary=...` itself for FormData.
      final response = await client.post<dynamic>(
        path,
        data: formData,
        options: Options(headers: headers),
        onSendProgress: onSendProgress,
      );
      return _handleResponseAsJson(response);
    } on DioException catch (error) {
      _handleDioError(error);
    }
  }

  @override
  Future<dynamic> patch(
    String path, {
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
  }) async {
    try {
      final response = await client.patch<dynamic>(
        path,
        queryParameters: queryParameters,
        options: Options(headers: headers),
      );
      return _handleResponseAsJson(response);
    } on DioException catch (error) {
      _handleDioError(error);
    }
  }

  dynamic _handleResponseAsJson(Response<dynamic> response) {
    // Since responseType is now JSON, response.data should already be decoded
    final responseJson = response.data;

    // Handle cases where response might still be a string (fallback)
    try {
      final parsedData = responseJson is String
          ? jsonDecode(responseJson)
          : responseJson;

      // Odoo JSON-RPC answers HTTP 200 even when the call failed on the
      // server: `{"jsonrpc": "2.0", "error": {"code", "message", "data":
      // {"name", "message"}}}`. Code 100 is an expired/missing session.
      // Business failures (`result.success == false`) are left to the data
      // sources.
      if (parsedData is Map<String, dynamic> &&
          parsedData['error'] is Map<String, dynamic>) {
        final rpcError = parsedData['error'] as Map<String, dynamic>;
        final rpcData = rpcError['data'] as Map<String, dynamic>?;
        final message =
            rpcData?['message'] as String? ?? rpcError['message'] as String?;
        if (rpcError['code'] == 100) throw SessionExpiredException(message);
        throw ServerException(message ?? 'Server error. Please try again.');
      }

      // `{"result": {"success": false, "error": "token_invalid"}}`: the
      // bearer token is missing or revoked. `AppInterceptors` has already
      // cleared the session and gone back to login.
      if (parsedData is Map<String, dynamic> &&
          parsedData['result'] is Map<String, dynamic>) {
        final error = (parsedData['result'] as Map<String, dynamic>)['error'];
        if (AppConstants.sessionErrorCodes.contains(error)) {
          throw const SessionExpiredException();
        }
      }

      // Session expiration is now handled exclusively in AppInterceptors
      // to avoid conflicts
      // This prevents duplicate session handling that could cause
      //false positives
      return parsedData;
    } on ServerException {
      rethrow;
    } catch (e) {
      // If JSON parsing fails and response is a string,
      // throw a more descriptive error
      if (responseJson is String) {
        throw FormatException('Server returned invalid JSON: $responseJson');
      }
      // Re-throw the original error for other cases
      rethrow;
    }
  }

  dynamic _handleDioError(DioException error) {
    // Try to extract backend error message
    final backendMessage = _extractBackendErrorMessage(error);

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        throw FetchDataException(
          backendMessage ?? 'Request timeout. Please try again.',
        );
      case DioExceptionType.badResponse:
        switch (error.response?.statusCode) {
          case StatusCode.badRequest:
            throw BadRequestException(
              backendMessage ?? 'Invalid request. Please check your input.',
            );
          case StatusCode.unauthorized:
          case StatusCode.forbidden:
            throw UnauthorizedException(
              backendMessage ?? 'Authentication required. Please login.',
            );
          case StatusCode.notFound:
            throw NotFoundException(
              backendMessage ?? 'The requested resource was not found.',
            );
          case StatusCode.confilct:
            throw ConflictException(
              backendMessage ?? 'A conflict occurred with the current state.',
            );
          case StatusCode.internalServerError:
            throw InternalServerErrorException(
              backendMessage ?? 'Server error. Please try again later.',
            );
          default:
            // For any other status codes
            throw ServerException(
              backendMessage ?? 'Server error ,(${error.response?.statusCode})',
            );
        }
      case DioExceptionType.cancel:
        throw ServerException(backendMessage ?? 'Request was cancelled.');
      case DioExceptionType.unknown:
        throw NoInternetConnectionException(
          backendMessage ??
              'No internet connection. Please check your network.',
        );
      case DioExceptionType.badCertificate:
        throw BadCertificateException(
          backendMessage ?? 'SSL certificate error. Connection is not secure.',
        );
      case DioExceptionType.connectionError:
        throw NoInternetConnectionException(
          backendMessage ??
              'No internet connection. Please check your network.',
        );
      case DioExceptionType.transformTimeout:
        throw UnimplementedError();
    }
  }

  /// Extract error message from backend response
  /// Tries common message fields and returns null if not found
  String? _extractBackendErrorMessage(DioException error) {
    try {
      final responseData = error.response?.data;

      if (responseData == null) return null;

      // If response is a string, return it directly
      if (responseData is String) {
        return responseData.isNotEmpty ? responseData : null;
      }

      // If response is not a Map, return null
      if (responseData is! Map<String, dynamic>) return null;

      final data = responseData;

      // Try common message fields
      const messageFields = [
        'message',
        'error',
        'detail',
        'description',
        'msg',
      ];

      // Check direct fields
      for (final field in messageFields) {
        if (data.containsKey(field) && data[field] is String) {
          final message = data[field] as String;
          if (message.isNotEmpty) return message;
        }
      }

      // Check for validation errors object (common in Laravel, Django, etc.)
      if (data['errors'] != null) {
        final errors = data['errors'];
        if (errors is Map<String, dynamic> && errors.isNotEmpty) {
          final firstError = errors.values.first;
          if (firstError is String) return firstError;
          if (firstError is List && firstError.isNotEmpty) {
            return firstError.first.toString();
          }
        }
      }

      // Check nested result/data object
      if (data['result'] is Map<String, dynamic>) {
        final result = data['result'] as Map<String, dynamic>;
        for (final field in messageFields) {
          if (result.containsKey(field) && result[field] is String) {
            final message = result[field] as String;
            if (message.isNotEmpty) return message;
          }
        }
      }

      if (data['data'] is Map<String, dynamic>) {
        final dataObj = data['data'] as Map<String, dynamic>;
        for (final field in messageFields) {
          if (dataObj.containsKey(field) && dataObj[field] is String) {
            final message = dataObj[field] as String;
            if (message.isNotEmpty) return message;
          }
        }
      }

      return null;
    } on Exception catch (_) {
      return null;
    }
  }
}
