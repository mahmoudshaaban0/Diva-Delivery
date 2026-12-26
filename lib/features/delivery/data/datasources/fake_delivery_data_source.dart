import 'package:diva_driver/core/error/exceptions.dart';
import 'package:diva_driver/core/networking/network_info.dart';
import 'package:diva_driver/features/delivery/data/datasources/delivery_data_source.dart';
import 'package:diva_driver/features/delivery/data/models/delivery_response_model.dart';
import 'package:diva_driver/features/delivery/data/models/failure_reason_model.dart';
import 'package:diva_driver/features/delivery/data/models/proof_photo_model.dart';
import 'package:diva_driver/features/orders/data/models/order_model.dart';

/// Stand-in used until the delivery endpoints are set (see
/// `DeliveryModule`): every step succeeds after a short delay (offline
/// fails), so Flows 04 and 05 can be tried. Nothing is saved on the
/// server, so the orders list still shows the old status after a reload.
class FakeDeliveryDataSource implements DeliveryDataSource {
  FakeDeliveryDataSource(this.networkInfo);

  final NetworkInfo networkInfo;

  static const _latency = Duration(milliseconds: 900);

  @override
  Never get apiConsumer =>
      throw UnsupportedError('FakeDeliveryDataSource has no ApiConsumer');

  @override
  Never get uploadDataSource =>
      throw UnsupportedError('FakeDeliveryDataSource has no UploadDataSource');

  @override
  Future<List<FailureReasonModel>> getReasons() async {
    if (!await networkInfo.isConnected) {
      throw const NoInternetConnectionException();
    }
    await Future<void>.delayed(_latency);
    return const [
      FailureReasonModel(id: 1, name: 'الجوال مغلق'),
      FailureReasonModel(id: 2, name: 'العميل لم يرد'),
      FailureReasonModel(id: 3, name: 'الرقم غير صحيح'),
      FailureReasonModel(id: 4, name: 'العميل رفض الطلب', isRefusal: true),
    ];
  }

  @override
  Future<DeliveryResponseModel> goToCustomer({
    required String orderId,
    double? latitude,
    double? longitude,
  }) async {
    if (!await networkInfo.isConnected) {
      throw const NoInternetConnectionException();
    }
    await Future<void>.delayed(_latency);
    return DeliveryResponseModel(
      orderId: orderId,
      status: OrderStatus.onTheWay,
    );
  }

  @override
  Future<DeliveryResponseModel> arrived({
    required String orderId,
    double? latitude,
    double? longitude,
  }) async {
    if (!await networkInfo.isConnected) {
      throw const NoInternetConnectionException();
    }
    await Future<void>.delayed(_latency);
    return DeliveryResponseModel(orderId: orderId, status: OrderStatus.arrived);
  }

  @override
  Future<DeliveryResponseModel> reportFailure({
    required String orderId,
    required FailureReasonModel reason,
    List<String> photoPaths = const [],
    double? latitude,
    double? longitude,
  }) async {
    if (!await networkInfo.isConnected) {
      throw const NoInternetConnectionException();
    }
    await Future<void>.delayed(_latency);
    return DeliveryResponseModel(
      orderId: orderId,
      status: reason.isRefusal ? OrderStatus.rejected : OrderStatus.noAnswer,
    );
  }

  @override
  Future<void> collectPayment({
    required String orderId,
    required PaymentMethod method,
    required double amount,
    String? receiptPath,
  }) async {
    if (!await networkInfo.isConnected) {
      throw const NoInternetConnectionException();
    }
    await Future<void>.delayed(_latency);
  }

  @override
  Future<DeliveryResponseModel> delivered({
    required String orderId,
    required Map<ProofPhotoKind, String> photoPaths,
    double? latitude,
    double? longitude,
    void Function(double progress)? onProgress,
  }) async {
    if (!await networkInfo.isConnected) {
      throw const NoInternetConnectionException();
    }
    for (var step = 1; step <= 10; step++) {
      await Future<void>.delayed(const Duration(milliseconds: 120));
      onProgress?.call(step / 10);
    }
    return DeliveryResponseModel(
      orderId: orderId,
      status: OrderStatus.delivered,
    );
  }
}
