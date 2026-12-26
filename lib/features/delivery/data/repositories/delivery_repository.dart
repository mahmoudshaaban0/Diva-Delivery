import 'package:diva_driver/core/error/exceptions.dart';
import 'package:diva_driver/core/networking/result.dart';
import 'package:diva_driver/core/utility/logger.dart';
import 'package:diva_driver/features/delivery/data/datasources/delivery_data_source.dart';
import 'package:diva_driver/features/delivery/data/models/delivery_response_model.dart';
import 'package:diva_driver/features/delivery/data/models/failure_reason_model.dart';
import 'package:diva_driver/features/delivery/data/models/proof_photo_model.dart';
import 'package:diva_driver/features/orders/data/models/order_model.dart';
import 'package:diva_driver/features/orders/data/repositories/orders_repository.dart';
import 'package:injectable/injectable.dart';

/// Every method never throws: [Success] or [Error] with the exception (a
/// [ServerException] subclass). After a step that changes an order, the
/// orders lists are told to reload (`OrdersRepository.changes`).
@lazySingleton
class DeliveryRepository {
  DeliveryRepository(this.deliveryDataSource, this.ordersRepository);
  final DeliveryDataSource deliveryDataSource;
  final OrdersRepository ordersRepository;

  /// The "تعذّر التسليم" reasons.
  Future<Result<List<FailureReasonModel>>> getReasons() async {
    try {
      final data = await deliveryDataSource.getReasons();
      return Success(data);
    } on ServerException catch (e, st) {
      AppLogger.instance.logError('$e\n$st');
      return Error(e);
    } on FormatException catch (e, st) {
      AppLogger.instance.logError('$e\n$st');
      return const Error(
        BadRequestException('Invalid data received from server.'),
      );
    } on Exception catch (e, st) {
      AppLogger.instance.logError('$e\n$st');
      return Error(ServerException(e.toString()));
    }
  }

  /// "ابدأ الملاحة": the order is now on the way.
  Future<Result<DeliveryResponseModel>> goToCustomer({
    required String orderId,
    double? latitude,
    double? longitude,
  }) async {
    try {
      final data = await deliveryDataSource.goToCustomer(
        orderId: orderId,
        latitude: latitude,
        longitude: longitude,
      );
      ordersRepository.notifyChanged();
      return Success(data);
    } on ServerException catch (e, st) {
      AppLogger.instance.logError('$e\n$st');
      return Error(e);
    } on FormatException catch (e, st) {
      AppLogger.instance.logError('$e\n$st');
      return const Error(
        BadRequestException('Invalid data received from server.'),
      );
    } on Exception catch (e, st) {
      AppLogger.instance.logError('$e\n$st');
      return Error(ServerException(e.toString()));
    }
  }

  /// "اسحب لتأكيد الوصول".
  Future<Result<DeliveryResponseModel>> arrived({
    required String orderId,
    double? latitude,
    double? longitude,
  }) async {
    try {
      final data = await deliveryDataSource.arrived(
        orderId: orderId,
        latitude: latitude,
        longitude: longitude,
      );
      ordersRepository.notifyChanged();
      return Success(data);
    } on ServerException catch (e, st) {
      AppLogger.instance.logError('$e\n$st');
      return Error(e);
    } on FormatException catch (e, st) {
      AppLogger.instance.logError('$e\n$st');
      return const Error(
        BadRequestException('Invalid data received from server.'),
      );
    } on Exception catch (e, st) {
      AppLogger.instance.logError('$e\n$st');
      return Error(ServerException(e.toString()));
    }
  }

  /// "تعذّر التسليم" with the picked [reason] (no answer or refused).
  Future<Result<DeliveryResponseModel>> reportFailure({
    required String orderId,
    required FailureReasonModel reason,
    List<String> photoPaths = const [],
    double? latitude,
    double? longitude,
  }) async {
    try {
      final data = await deliveryDataSource.reportFailure(
        orderId: orderId,
        reason: reason,
        photoPaths: photoPaths,
        latitude: latitude,
        longitude: longitude,
      );
      ordersRepository.notifyChanged();
      return Success(data);
    } on ServerException catch (e, st) {
      AppLogger.instance.logError('$e\n$st');
      return Error(e);
    } on FormatException catch (e, st) {
      AppLogger.instance.logError('$e\n$st');
      return const Error(
        BadRequestException('Invalid data received from server.'),
      );
    } on Exception catch (e, st) {
      AppLogger.instance.logError('$e\n$st');
      return Error(ServerException(e.toString()));
    }
  }

  /// Records the collection (cash, or a transfer with its receipt).
  Future<Result<void>> collectPayment({
    required String orderId,
    required PaymentMethod method,
    required double amount,
    String? receiptPath,
  }) async {
    try {
      await deliveryDataSource.collectPayment(
        orderId: orderId,
        method: method,
        amount: amount,
        receiptPath: receiptPath,
      );
      return const Success(null);
    } on ServerException catch (e, st) {
      AppLogger.instance.logError('$e\n$st');
      return Error(e);
    } on FormatException catch (e, st) {
      AppLogger.instance.logError('$e\n$st');
      return const Error(
        BadRequestException('Invalid data received from server.'),
      );
    } on Exception catch (e, st) {
      AppLogger.instance.logError('$e\n$st');
      return Error(ServerException(e.toString()));
    }
  }

  /// Closes the order with its proof photos.
  Future<Result<DeliveryResponseModel>> delivered({
    required String orderId,
    required Map<ProofPhotoKind, String> photoPaths,
    double? latitude,
    double? longitude,
    void Function(double progress)? onProgress,
  }) async {
    try {
      final data = await deliveryDataSource.delivered(
        orderId: orderId,
        photoPaths: photoPaths,
        latitude: latitude,
        longitude: longitude,
        onProgress: onProgress,
      );
      ordersRepository.notifyChanged();
      return Success(data);
    } on ServerException catch (e, st) {
      AppLogger.instance.logError('$e\n$st');
      return Error(e);
    } on FormatException catch (e, st) {
      AppLogger.instance.logError('$e\n$st');
      return const Error(
        BadRequestException('Invalid data received from server.'),
      );
    } on Exception catch (e, st) {
      AppLogger.instance.logError('$e\n$st');
      return Error(ServerException(e.toString()));
    }
  }
}
