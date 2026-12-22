import 'package:diva_driver/core/constants/env.dart';
import 'package:diva_driver/core/error/exceptions.dart';
import 'package:diva_driver/core/networking/api_consumer.dart';
import 'package:diva_driver/core/uploads/attachment_model.dart';

/// Uploads photos and PDFs for every feature (`UPLOAD_ENDPOINT`, bearer
/// token). Each file is sent alone as `multipart/form-data` under the field
/// `file`; the answer's `attachment_id` is what the other routes take in
/// place of the file (profile photo, failure photos, receipt, proof photos).
class UploadDataSource {
  UploadDataSource(this.apiConsumer);
  final ApiConsumer apiConsumer;

  /// Uploads the file at [path]. [onSendProgress] reports the bytes sent.
  ///
  /// The route answers plain JSON (`{"success": true, "attachment_id": …}`);
  /// a JSON-RPC `{"result": {...}}` wrapper is read the same way.
  Future<AttachmentModel> upload(
    String path, {
    void Function(int sent, int total)? onSendProgress,
  }) async {
    final response = await apiConsumer.multipart(
      Env.uploadEndpoint,
      filePath: path,
      onSendProgress: onSendProgress,
    );
    final json = response as Map<String, dynamic>? ?? {};
    final result = json['result'] is Map<String, dynamic>
        ? json['result'] as Map<String, dynamic>
        : json;
    final attachment = AttachmentModel.fromJson(result);
    if (result['success'] != true || attachment.id <= 0) {
      throw BadRequestException(result['error'] as String?);
    }
    return attachment;
  }
}
