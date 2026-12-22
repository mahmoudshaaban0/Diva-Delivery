import 'package:equatable/equatable.dart';

/// A file stored on the server by `UPLOAD_ENDPOINT`:
/// `{"success": true, "attachment_id": 318215, "filename": "photo.png",
/// "mimetype": "image/png"}`. Routes that need a photo or PDF take [id],
/// always sent as an int (a `"318215"` string answer is parsed too).
class AttachmentModel extends Equatable {
  const AttachmentModel({
    required this.id,
    this.filename = '',
    this.mimetype = '',
  });

  AttachmentModel.fromJson(Map<String, dynamic> json)
    : id = json['attachment_id'] is num
          ? (json['attachment_id'] as num).toInt()
          : int.tryParse('${json['attachment_id'] ?? ''}') ?? 0,
      filename = json['filename'] as String? ?? '',
      mimetype = json['mimetype'] as String? ?? '';

  final int id;
  final String filename;
  final String mimetype;

  @override
  List<Object?> get props => [id, filename, mimetype];
}
