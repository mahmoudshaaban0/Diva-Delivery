abstract class ApiConsumer {
  Future<dynamic> get(String path, {Map<String, dynamic>? queryParameters});

  /// [onSendProgress] reports the bytes sent so far and the total (photo
  /// uploads show a percentage).
  Future<dynamic> post(
    String path, {
    Map<String, dynamic>? body,
    Map<String, dynamic>? queryParameters,
    void Function(int sent, int total)? onSendProgress,
  });
  Future<dynamic> put(
    String path, {
    Map<String, dynamic>? body,
    Map<String, dynamic>? queryParameters,
  });

  Future<dynamic> auth(
    String path, {
    Map<String, dynamic>? body,
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
  });

  Future<dynamic> delete(
    String path, {
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
  });

  /// Sends [body] as `multipart/form-data`, with the file at [filePath]
  /// under the form field [fileField].
  Future<dynamic> multipart(
    String path, {
    Map<String, dynamic>? body,
    String? filePath,
    String fileField = 'file',
    Map<String, String>? headers,
    void Function(int sent, int total)? onSendProgress,
  });

  Future<dynamic> patch(
    String path, {
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
  });
}
