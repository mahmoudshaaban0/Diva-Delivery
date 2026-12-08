import 'package:limitless_code_template/features/orders/data/models/order_model.dart';

/// The order after a status change.
///
/// NOTE: assumed payload until the API contract is shared:
/// `{"result": {"success": true, "order": {"id": 2, "status": "arrived"}}}`.
class DeliveryResponseModel {
  const DeliveryResponseModel({required this.orderId, required this.status});

  DeliveryResponseModel.fromJson(Map<String, dynamic> json)
    : orderId = '${json['id'] ?? ''}',
      status = OrderStatus.fromJson(json['status'] as String?);

  final String orderId;
  final OrderStatus status;
}
