import 'dart:convert';
import 'dart:io';

import 'package:limitless_code_template/core/constants/env.dart';
import 'package:limitless_code_template/core/error/exceptions.dart';
import 'package:limitless_code_template/core/networking/api_consumer.dart';
import 'package:limitless_code_template/features/delivery/data/models/delivery_response_model.dart';
import 'package:limitless_code_template/features/delivery/data/models/handover_request_model.dart';
import 'package:limitless_code_template/features/delivery/data/models/proof_photo_model.dart';
import 'package:limitless_code_template/features/orders/data/models/order_model.dart';

/// Delivery API (Odoo JSON-RPC, bearer token). Endpoints come from
/// `env/<flavor>.json`.
///
/// NOTE: contract not shared yet. Assumed request
/// `{"params": {"order_id": 2, "status": "arrived"}}`; the reply is read like
/// the other Odoo routes (`result.success`, `result.order`).
class DeliveryDataSource {
  DeliveryDataSource(this.apiConsumer);
  final ApiConsumer apiConsumer;

  /// `ORDER_STATUS_ENDPOINT`. [status] is `on_the_way`, `arrived`,
  /// `delivered`, `no_answer` or `rejected`.
  Future<DeliveryResponseModel> updateStatus({
    required String orderId,
    required OrderStatus status,
  }) async {
    final response = await apiConsumer.post(
      Env.orderStatusEndpoint,
      body: {
        'params': {
          'order_id': int.tryParse(orderId) ?? orderId,
          'status': status.toJson(),
        },
      },
    );
    final json = response as Map<String, dynamic>? ?? {};
    final result = json['result'] as Map<String, dynamic>? ?? {};
    if (result['success'] != true) {
      throw BadRequestException(result['error'] as String?);
    }
    final order = result['order'] as Map<String, dynamic>?;
    return order == null
        ? DeliveryResponseModel(orderId: orderId, status: status)
        : DeliveryResponseModel.fromJson(order);
  }

  /// `PROOF_PHOTO_ENDPOINT`: one proof photo, sent right after it's taken
  /// as `{"params": {"order_id": 2, "type": "house", "photo": "<base64>"}}`
  /// (like the profile photo). [onProgress] goes from 0 to 1.
  Future<ProofPhotoModel> uploadProofPhoto({
    required String orderId,
    required ProofPhotoKind kind,
    required String imagePath,
    void Function(double progress)? onProgress,
  }) async {
    final bytes = await File(imagePath).readAsBytes();
    final response = await apiConsumer.post(
      Env.proofPhotoEndpoint,
      body: {
        'params': {
          'order_id': int.tryParse(orderId) ?? orderId,
          'type': kind.toJson(),
          'photo': base64Encode(bytes),
        },
      },
      onSendProgress: onProgress == null
          ? null
          : (sent, total) {
              if (total > 0) onProgress(sent / total);
            },
    );
    final json = response as Map<String, dynamic>? ?? {};
    final result = json['result'] as Map<String, dynamic>? ?? {};
    if (result['success'] != true) {
      throw BadRequestException(result['error'] as String?);
    }
    return ProofPhotoModel.fromJson(result);
  }

  /// `DELIVER_ORDER_ENDPOINT`: closes the order with the collection and the
  /// proof photo ids (see [HandoverRequestModel]).
  Future<DeliveryResponseModel> deliver(HandoverRequestModel request) async {
    final response = await apiConsumer.post(
      Env.deliverOrderEndpoint,
      body: {'params': request.toJson()},
    );
    final json = response as Map<String, dynamic>? ?? {};
    final result = json['result'] as Map<String, dynamic>? ?? {};
    if (result['success'] != true) {
      throw BadRequestException(result['error'] as String?);
    }
    final order = result['order'] as Map<String, dynamic>?;
    return order == null
        ? DeliveryResponseModel(
            orderId: request.orderId,
            status: OrderStatus.delivered,
          )
        : DeliveryResponseModel.fromJson(order);
  }
}
