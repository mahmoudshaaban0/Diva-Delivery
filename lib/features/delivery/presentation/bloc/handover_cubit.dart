import 'package:diva_driver/core/cubit/base_state.dart';
import 'package:diva_driver/core/error/exceptions.dart';
import 'package:diva_driver/core/formatters/amount_formatter.dart';
import 'package:diva_driver/core/formatters/phone_formatter.dart';
import 'package:diva_driver/core/networking/result.dart';
import 'package:diva_driver/core/services/call_service.dart';
import 'package:diva_driver/core/services/image_picker_service.dart';
import 'package:diva_driver/core/services/location_service.dart';
import 'package:diva_driver/core/services/permission_service.dart';
import 'package:diva_driver/features/delivery/data/models/proof_photo_model.dart';
import 'package:diva_driver/features/delivery/data/repositories/delivery_repository.dart';
import 'package:diva_driver/features/delivery/presentation/bloc/handover_state.dart';
import 'package:diva_driver/features/orders/data/models/order_model.dart';
import 'package:diva_driver/features/orders/data/models/orders_response_model.dart';
import 'package:diva_driver/features/orders/data/repositories/orders_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

/// What happened when the courier tapped a photo slot.
enum HandoverCapture { captured, cancelled, cameraDenied }

/// Flow 05 "التسليم والتحصيل": collection (unpaid cash on delivery only) →
/// proof photos → confirm → done. The photos stay on the device until the
/// final swipe, which sends the collection (`/collect-payment`) and then
/// the handover with the photos (`/delivered`).
@injectable
class HandoverCubit extends Cubit<HandoverState> {
  HandoverCubit(
    this._deliveryRepository,
    this._ordersRepository,
    this._permissionService,
    this._imagePickerService,
    this._locationService,
    this._callService,
  ) : super(const HandoverState());

  final DeliveryRepository _deliveryRepository;
  final OrdersRepository _ordersRepository;
  final PermissionService _permissionService;
  final ImagePickerService _imagePickerService;
  final LocationService _locationService;
  final CallService _callService;

  /// Starts on the collection step for unpaid cash orders, otherwise on
  /// the photos. Without [order] (opened from a link), loads it first.
  Future<void> start(String id, OrderModel? order) async {
    if (order != null) {
      emit(
        state.copyWith(
          status: AppStatus.success,
          order: order,
          step: order.needsCollection
              ? HandoverStep.method
              : HandoverStep.proof,
          cashText: AmountFormatter.input(order.total),
        ),
      );
      return;
    }
    await getOrder(id);
  }

  Future<void> getOrder(String id) async {
    emit(state.copyWith(status: AppStatus.loading, isOffline: false));
    final result = await _ordersRepository.getOrderDetails(id);
    switch (result) {
      case Success(:final data):
        emit(
          state.copyWith(
            status: AppStatus.success,
            order: data.order,
            step: data.order.needsCollection
                ? HandoverStep.method
                : HandoverStep.proof,
            cashText: AmountFormatter.input(data.order.total),
          ),
        );
      case Error(:final exception):
        emit(
          state.copyWith(
            status: AppStatus.failure,
            isOffline: exception is NoInternetConnectionException,
            errorMessage: exception is ServerException
                ? exception.message
                : exception.toString(),
          ),
        );
    }
  }

  void selectMethod(PaymentMethod method) =>
      emit(state.copyWith(method: method));

  void setCashText(String text) => emit(state.copyWith(cashText: text));

  void setNote(String note) => emit(state.copyWith(note: note));

  /// Moves to [step] (the footer buttons and "تعديل" on the confirm page).
  void goTo(HandoverStep step) => emit(state.copyWith(step: step));

  /// The footer's "متابعة": the page after the current one.
  void next() {
    final following = switch (state.step) {
      HandoverStep.method =>
        state.method == PaymentMethod.bankTransfer
            ? HandoverStep.bank
            : HandoverStep.cash,
      HandoverStep.cash || HandoverStep.bank => HandoverStep.proof,
      HandoverStep.proof => HandoverStep.confirm,
      HandoverStep.confirm || HandoverStep.done => null,
    };
    if (following != null) emit(state.copyWith(step: following));
  }

  /// The page before the current one. Returns false on the first page, so
  /// the screen pops instead.
  bool back() {
    final previous = switch (state.step) {
      HandoverStep.cash || HandoverStep.bank => HandoverStep.method,
      HandoverStep.proof when state.needsCollection =>
        state.isBankTransfer ? HandoverStep.bank : HandoverStep.cash,
      HandoverStep.confirm => HandoverStep.proof,
      HandoverStep.method || HandoverStep.proof || HandoverStep.done => null,
    };
    if (previous == null) return false;
    emit(state.copyWith(step: previous));
    return true;
  }

  /// Opens the rear camera (camera only: proof must be taken on the spot)
  /// and keeps the photo. Taking a photo again replaces it.
  Future<HandoverCapture> capture(ProofPhotoKind kind) async {
    if (!await _permissionService.requestCamera()) {
      return HandoverCapture.cameraDenied;
    }
    final path = await _imagePickerService.pick(
      ImagePickSource.camera,
      rearCamera: true,
    );
    if (path == null || isClosed) return HandoverCapture.cancelled;
    emit(
      state.copyWith(
        photos: {
          ...state.photos,
          kind: ProofPhoto(kind: kind, path: path),
        },
      ),
    );
    return HandoverCapture.captured;
  }

  /// The app's page in the system settings (camera turned off).
  Future<bool> openSettings() => _permissionService.openSettings();

  /// "اسحب لتأكيد التسليم": closes the order with the photos (once, so a
  /// retry skips it), then records the collection (the server only takes
  /// it once the order is delivered), then looks up the next one.
  Future<void> submit() async {
    final order = state.order;
    if (order == null || state.isSubmitting) return;
    emit(state.copyWith(submitStatus: AppStatus.loading, isOffline: false));
    if (!state.isDelivered) {
      final position = await _locationService.currentPosition();
      if (isClosed) return;
      final result = await _deliveryRepository.delivered(
        orderId: order.id,
        photoPaths: {
          for (final kind in state.proofKinds)
            if (state.photos[kind] case final photo?) kind: photo.path,
        },
        latitude: position?.latitude,
        longitude: position?.longitude,
      );
      if (isClosed) return;
      switch (result) {
        case Success(:final data):
          emit(
            state.copyWith(
              isDelivered: true,
              order: order.copyWith(status: data.status),
            ),
          );
        case Error(:final exception):
          emit(
            state.copyWith(
              submitStatus: AppStatus.failure,
              isOffline: exception is NoInternetConnectionException,
              errorMessage: exception is ServerException
                  ? exception.message
                  : exception.toString(),
            ),
          );
          return;
      }
    }
    if (state.needsCollection) {
      final collected = await _deliveryRepository.collectPayment(
        orderId: order.id,
        method: state.method,
        amount: state.collectedAmount ?? order.total,
        receiptPath: state.isBankTransfer
            ? state.photos[ProofPhotoKind.transferReceipt]?.path
            : null,
      );
      if (isClosed) return;
      switch (collected) {
        case Success():
          break;
        case Error(:final exception):
          emit(
            state.copyWith(
              submitStatus: AppStatus.failure,
              isOffline: exception is NoInternetConnectionException,
              errorMessage: exception is ServerException
                  ? exception.message
                  : exception.toString(),
            ),
          );
          return;
      }
    }
    emit(
      state.copyWith(submitStatus: AppStatus.success, step: HandoverStep.done),
    );
    final orders = await _ordersRepository.getOrders(OrdersScope.current);
    if (isClosed) return;
    switch (orders) {
      case Success(:final data):
        final next = data.orders
            .where((item) => item.id != order.id && item.status.isCurrent)
            .firstOrNull;
        if (next != null) emit(state.copyWith(nextOrder: next));
      case Error():
        // No card: "العودة للرئيسية" still works.
        break;
    }
  }

  /// Calls the next order's customer. False when no app could call.
  Future<bool> callCustomer(OrderModel order) =>
      _callService.call(PhoneFormatter.saudiDisplay(order.phone));
}
