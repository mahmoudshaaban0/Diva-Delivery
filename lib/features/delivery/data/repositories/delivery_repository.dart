import 'package:injectable/injectable.dart';
import 'package:limitless_code_template/core/error/exceptions.dart';
import 'package:limitless_code_template/core/networking/result.dart';
import 'package:limitless_code_template/core/utility/logger.dart';
import 'package:limitless_code_template/features/delivery/data/datasources/delivery_data_source.dart';
import 'package:limitless_code_template/features/delivery/data/models/delivery_response_model.dart';
import 'package:limitless_code_template/features/delivery/data/models/handover_request_model.dart';
import 'package:limitless_code_template/features/delivery/data/models/proof_photo_model.dart';
import 'package:limitless_code_template/features/orders/data/models/order_model.dart';
import 'package:limitless_code_template/features/orders/data/repositories/orders_repository.dart';

@lazySingleton
class DeliveryRepository {
  DeliveryRepository(this.deliveryDataSource, this.ordersRepository);
  final DeliveryDataSource deliveryDataSource;
  final OrdersRepository ordersRepository;

  /// Never throws: returns [Success] with the new status or [Error] with
  /// the exception (a [ServerException] subclass). On success the orders
  /// lists are told to reload (`OrdersRepository.changes`).
  Future<Result<DeliveryResponseModel>> updateStatus({
    required String orderId,
    required OrderStatus status,
  }) async {
    try {
      final data = await deliveryDataSource.updateStatus(
        orderId: orderId,
        status: status,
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

  /// Never throws: [Success] with the server's photo id, or [Error].
  Future<Result<ProofPhotoModel>> uploadProofPhoto({
    required String orderId,
    required ProofPhotoKind kind,
    required String imagePath,
    void Function(double progress)? onProgress,
  }) async {
    try {
      final data = await deliveryDataSource.uploadProofPhoto(
        orderId: orderId,
        kind: kind,
        imagePath: imagePath,
        onProgress: onProgress,
      );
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

  /// Never throws: closes the order ([Success] with `delivered`) or
  /// returns [Error]. On success the orders lists are told to reload.
  Future<Result<DeliveryResponseModel>> deliver(
    HandoverRequestModel request,
  ) async {
    try {
      final data = await deliveryDataSource.deliver(request);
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
