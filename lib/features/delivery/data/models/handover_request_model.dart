import 'package:limitless_code_template/features/delivery/data/models/proof_photo_model.dart';
import 'package:limitless_code_template/features/orders/data/models/order_model.dart';

/// What the courier sends to close an order (Figma Flow 05 "تأكيد التسليم").
///
/// NOTE: assumed request until the API contract is shared:
/// ```json
/// {"params": {
///   "order_id": 2,
///   "collection": {"method": "cod", "amount": 300.0, "note": "..."},
///   "photos": {"order": 41, "house": 42}
/// }}
/// ```
/// `collection` is left out when nothing was collected (prepaid orders).
class HandoverRequestModel {
  const HandoverRequestModel({
    required this.orderId,
    required this.photoIds,
    this.collectionMethod,
    this.collectedAmount,
    this.note = '',
  });

  final String orderId;

  /// Null when the order was already paid.
  final PaymentMethod? collectionMethod;

  /// Cash in hand; the order total for a bank transfer.
  final double? collectedAmount;

  /// Why the cash differs from the total (optional).
  final String note;
  final Map<ProofPhotoKind, String> photoIds;

  Map<String, dynamic> toJson() {
    final method = collectionMethod;
    return {
      'order_id': int.tryParse(orderId) ?? orderId,
      if (method != null)
        'collection': {
          'method': method.toJson(),
          'amount': collectedAmount,
          if (note.trim().isNotEmpty) 'note': note.trim(),
        },
      'photos': {
        for (final entry in photoIds.entries)
          entry.key.toJson(): int.tryParse(entry.value) ?? entry.value,
      },
    };
  }
}
