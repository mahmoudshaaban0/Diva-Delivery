import 'package:limitless_code_template/core/error/exceptions.dart';
import 'package:limitless_code_template/core/networking/network_info.dart';
import 'package:limitless_code_template/features/delivery/data/datasources/delivery_data_source.dart';
import 'package:limitless_code_template/features/delivery/data/models/delivery_response_model.dart';
import 'package:limitless_code_template/features/delivery/data/models/handover_request_model.dart';
import 'package:limitless_code_template/features/delivery/data/models/proof_photo_model.dart';
import 'package:limitless_code_template/features/orders/data/models/order_model.dart';

/// Stand-in used until the delivery endpoints are set (see
/// `DeliveryModule`): every status change, photo upload and handover
/// succeeds after a short delay (offline fails), so Flows 04 and 05 can be
/// tried. Nothing is saved on the server, so the
/// orders list still shows the old status after a reload.
class FakeDeliveryDataSource implements DeliveryDataSource {
  FakeDeliveryDataSource(this.networkInfo);

  final NetworkInfo networkInfo;

  static const _latency = Duration(milliseconds: 900);

  @override
  Never get apiConsumer =>
      throw UnsupportedError('FakeDeliveryDataSource has no ApiConsumer');

  @override
  Future<DeliveryResponseModel> updateStatus({
    required String orderId,
    required OrderStatus status,
  }) async {
    if (!await networkInfo.isConnected) {
      throw const NoInternetConnectionException();
    }
    await Future<void>.delayed(_latency);
    return DeliveryResponseModel(orderId: orderId, status: status);
  }

  @override
  Future<ProofPhotoModel> uploadProofPhoto({
    required String orderId,
    required ProofPhotoKind kind,
    required String imagePath,
    void Function(double progress)? onProgress,
  }) async {
    if (!await networkInfo.isConnected) {
      throw const NoInternetConnectionException();
    }
    for (var step = 1; step <= 10; step++) {
      await Future<void>.delayed(const Duration(milliseconds: 120));
      onProgress?.call(step / 10);
    }
    return ProofPhotoModel(
      id: '${kind.toJson()}-${DateTime.now().millisecondsSinceEpoch}',
    );
  }

  @override
  Future<DeliveryResponseModel> deliver(HandoverRequestModel request) async {
    if (!await networkInfo.isConnected) {
      throw const NoInternetConnectionException();
    }
    await Future<void>.delayed(_latency);
    return DeliveryResponseModel(
      orderId: request.orderId,
      status: OrderStatus.delivered,
    );
  }
}
