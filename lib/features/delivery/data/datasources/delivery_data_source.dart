import 'package:diva_driver/core/constants/env.dart';
import 'package:diva_driver/core/error/exceptions.dart';
import 'package:diva_driver/core/networking/api_consumer.dart';
import 'package:diva_driver/core/uploads/upload_data_source.dart';
import 'package:diva_driver/features/delivery/data/models/delivery_response_model.dart';
import 'package:diva_driver/features/delivery/data/models/failure_reason_model.dart';
import 'package:diva_driver/features/delivery/data/models/proof_photo_model.dart';
import 'package:diva_driver/features/orders/data/models/order_model.dart';

/// Delivery API (Odoo JSON-RPC, bearer token). Endpoints come from
/// `env/<flavor>.json`. Photos are uploaded first ([UploadDataSource]) and
/// sent as their `attachment_id`.
///
/// NOTE: only the requests are shared so far. Each reply is read like the
/// other Odoo routes (`result.success`); the new status is set by the app.
/// `geo_information` is left out when the position is unknown.
class DeliveryDataSource {
  DeliveryDataSource(this.apiConsumer, this.uploadDataSource);
  final ApiConsumer apiConsumer;
  final UploadDataSource uploadDataSource;

  /// `ORDER_REASONS_ENDPOINT`: `{"params": {}}` →
  /// `{"result": {"success": true, "reasons": [{"id": 1, "name": "…"}]}}`.
  Future<List<FailureReasonModel>> getReasons() async {
    final response = await apiConsumer.post(
      Env.orderReasonsEndpoint,
      body: {'params': <String, dynamic>{}},
    );
    final json = response as Map<String, dynamic>? ?? {};
    final result = json['result'] as Map<String, dynamic>? ?? {};
    if (result['success'] != true) {
      throw BadRequestException(result['error'] as String?);
    }
    return [
      for (final item in result['reasons'] as List<dynamic>? ?? [])
        if (item is Map<String, dynamic>) FailureReasonModel.fromJson(item),
    ];
  }

  /// `GO_TO_CUSTOMER_ENDPOINT` ("ابدأ الملاحة"):
  /// `{"params": {"order_id": 1, "geo_information": {...}}}`. Like every
  /// delivery route, `geo_information` goes inside `params`.
  Future<DeliveryResponseModel> goToCustomer({
    required String orderId,
    double? latitude,
    double? longitude,
  }) async {
    final response = await apiConsumer.post(
      Env.goToCustomerEndpoint,
      body: {
        'params': {
          'order_id': int.tryParse(orderId) ?? orderId,
          if (latitude != null && longitude != null)
            'geo_information': {'latitude': latitude, 'longitude': longitude},
        },
      },
    );
    final json = response as Map<String, dynamic>? ?? {};
    final result = json['result'] as Map<String, dynamic>? ?? {};
    if (result['success'] != true) {
      throw BadRequestException(result['error'] as String?);
    }
    return DeliveryResponseModel(
      orderId: orderId,
      status: OrderStatus.onTheWay,
    );
  }

  /// `ARRIVED_ENDPOINT` ("اسحب لتأكيد الوصول"): same body as
  /// [goToCustomer].
  Future<DeliveryResponseModel> arrived({
    required String orderId,
    double? latitude,
    double? longitude,
  }) async {
    final response = await apiConsumer.post(
      Env.arrivedEndpoint,
      body: {
        'params': {
          'order_id': int.tryParse(orderId) ?? orderId,
          if (latitude != null && longitude != null)
            'geo_information': {'latitude': latitude, 'longitude': longitude},
        },
      },
    );
    final json = response as Map<String, dynamic>? ?? {};
    final result = json['result'] as Map<String, dynamic>? ?? {};
    if (result['success'] != true) {
      throw BadRequestException(result['error'] as String?);
    }
    return DeliveryResponseModel(orderId: orderId, status: OrderStatus.arrived);
  }

  /// `NO_ANSWER_ENDPOINT` or `REFUSED_ENDPOINT` (by
  /// [FailureReasonModel.isRefusal]): `order_id`, `reason_id`,
  /// `geo_information` and `photos` (the uploaded photos' attachment ids).
  Future<DeliveryResponseModel> reportFailure({
    required String orderId,
    required FailureReasonModel reason,
    List<String> photoPaths = const [],
    double? latitude,
    double? longitude,
  }) async {
    final photos = [
      for (final path in photoPaths) (await uploadDataSource.upload(path)).id,
    ];
    final response = await apiConsumer.post(
      reason.isRefusal ? Env.refusedEndpoint : Env.noAnswerEndpoint,
      body: {
        'params': {
          'order_id': int.tryParse(orderId) ?? orderId,
          'reason_id': reason.id,
          if (latitude != null && longitude != null)
            'geo_information': {'latitude': latitude, 'longitude': longitude},
          'photos': photos,
        },
      },
    );
    final json = response as Map<String, dynamic>? ?? {};
    final result = json['result'] as Map<String, dynamic>? ?? {};
    if (result['success'] != true) {
      throw BadRequestException(result['error'] as String?);
    }
    return DeliveryResponseModel(
      orderId: orderId,
      status: reason.isRefusal ? OrderStatus.rejected : OrderStatus.noAnswer,
    );
  }

  /// `COLLECT_PAYMENT_ENDPOINT`: `order_id`, `payment_type` (`cash` or
  /// `bank_transfer`, not the order's `cod`), `amount` (what the courier
  /// collected) and `receipt` (the uploaded
  /// receipt's attachment id, bank transfer only).
  Future<void> collectPayment({
    required String orderId,
    required PaymentMethod method,
    required double amount,
    String? receiptPath,
  }) async {
    final receipt = receiptPath == null
        ? null
        : (await uploadDataSource.upload(receiptPath)).id;
    final response = await apiConsumer.post(
      Env.collectPaymentEndpoint,
      body: {
        'params': {
          'order_id': int.tryParse(orderId) ?? orderId,
          'payment_type': method == PaymentMethod.bankTransfer
              ? 'bank_transfer'
              : 'cash',
          'amount': amount,
          'receipt': ?receipt,
        },
      },
    );
    final json = response as Map<String, dynamic>? ?? {};
    final result = json['result'] as Map<String, dynamic>? ?? {};
    if (result['success'] != true) {
      throw BadRequestException(result['error'] as String?);
    }
  }

  /// `DELIVERED_ENDPOINT`: closes the order with its proof photos, keyed by
  /// [ProofPhotoKind.toJson] (individual: `shipment` + `residence`;
  /// business: `shipment` + `invoice` + `branch`), each value the uploaded
  /// photo's attachment id. [onProgress] goes from 0 to 1 while the photos
  /// are uploaded, one after the other.
  Future<DeliveryResponseModel> delivered({
    required String orderId,
    required Map<ProofPhotoKind, String> photoPaths,
    double? latitude,
    double? longitude,
    void Function(double progress)? onProgress,
  }) async {
    final photos = <String, int>{};
    for (final (index, entry) in photoPaths.entries.indexed) {
      final attachment = await uploadDataSource.upload(
        entry.value,
        onSendProgress: onProgress == null
            ? null
            : (sent, total) {
                if (total > 0) {
                  onProgress((index + sent / total) / photoPaths.length);
                }
              },
      );
      photos[entry.key.toJson()] = attachment.id;
    }
    final response = await apiConsumer.post(
      Env.deliveredEndpoint,
      body: {
        'params': {
          'order_id': int.tryParse(orderId) ?? orderId,
          if (latitude != null && longitude != null)
            'geo_information': {'latitude': latitude, 'longitude': longitude},
          'photos': photos,
        },
      },
    );
    final json = response as Map<String, dynamic>? ?? {};
    final result = json['result'] as Map<String, dynamic>? ?? {};
    if (result['success'] != true) {
      throw BadRequestException(result['error'] as String?);
    }
    return DeliveryResponseModel(
      orderId: orderId,
      status: OrderStatus.delivered,
    );
  }
}
