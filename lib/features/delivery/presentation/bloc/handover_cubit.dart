import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:limitless_code_template/core/cubit/base_state.dart';
import 'package:limitless_code_template/core/error/exceptions.dart';
import 'package:limitless_code_template/core/formatters/amount_formatter.dart';
import 'package:limitless_code_template/core/formatters/phone_formatter.dart';
import 'package:limitless_code_template/core/networking/network_info.dart';
import 'package:limitless_code_template/core/networking/result.dart';
import 'package:limitless_code_template/core/services/call_service.dart';
import 'package:limitless_code_template/core/services/image_picker_service.dart';
import 'package:limitless_code_template/core/services/permission_service.dart';
import 'package:limitless_code_template/features/delivery/data/models/handover_request_model.dart';
import 'package:limitless_code_template/features/delivery/data/models/proof_photo_model.dart';
import 'package:limitless_code_template/features/delivery/data/repositories/delivery_repository.dart';
import 'package:limitless_code_template/features/delivery/presentation/bloc/handover_state.dart';
import 'package:limitless_code_template/features/orders/data/models/order_model.dart';
import 'package:limitless_code_template/features/orders/data/models/orders_response_model.dart';
import 'package:limitless_code_template/features/orders/data/repositories/orders_repository.dart';

/// What happened when the courier tapped a photo slot.
enum HandoverCapture { captured, cancelled, cameraDenied }

/// Flow 05 "التسليم والتحصيل": collection (unpaid cash on delivery only) →
/// proof photos → confirm → done. Each photo uploads as soon as it's
/// taken; failed ones are sent again when the connection comes back and
/// before the handover.
@injectable
class HandoverCubit extends Cubit<HandoverState> {
  HandoverCubit(
    this._deliveryRepository,
    this._ordersRepository,
    this._permissionService,
    this._imagePickerService,
    this._networkInfo,
    this._callService,
  ) : super(const HandoverState());

  final DeliveryRepository _deliveryRepository;
  final OrdersRepository _ordersRepository;
  final PermissionService _permissionService;
  final ImagePickerService _imagePickerService;
  final NetworkInfo _networkInfo;
  final CallService _callService;
  StreamSubscription<void>? _reconnected;

  /// Starts on the collection step for unpaid cash orders, otherwise on
  /// the photos. Without [order] (opened from a link), loads it first.
  Future<void> start(String id, OrderModel? order) async {
    _reconnected = _networkInfo.onReconnected.listen(
      (_) => unawaited(retryFailedUploads()),
    );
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
  /// and starts uploading the photo. Taking a photo again replaces it.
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
    unawaited(uploadPhoto(kind));
    return HandoverCapture.captured;
  }

  /// The app's page in the system settings (camera turned off).
  Future<bool> openSettings() => _permissionService.openSettings();

  /// Uploads the photo of [kind] (again, after a failure). Progress and the
  /// result are dropped when the photo was retaken meanwhile.
  Future<void> uploadPhoto(ProofPhotoKind kind) async {
    final order = state.order;
    final photo = state.photos[kind];
    if (order == null || photo == null) return;
    emit(
      state.copyWith(
        isOffline: false,
        photos: {
          ...state.photos,
          kind: photo.copyWith(
            status: ProofUploadStatus.uploading,
            progress: 0,
          ),
        },
      ),
    );
    final result = await _deliveryRepository.uploadProofPhoto(
      orderId: order.id,
      kind: kind,
      imagePath: photo.path,
      onProgress: (progress) {
        final current = state.photos[kind];
        if (isClosed || current == null || current.path != photo.path) return;
        emit(
          state.copyWith(
            photos: {
              ...state.photos,
              kind: current.copyWith(progress: progress),
            },
          ),
        );
      },
    );
    final current = state.photos[kind];
    if (isClosed || current == null || current.path != photo.path) return;
    switch (result) {
      case Success(:final data):
        emit(
          state.copyWith(
            photos: {
              ...state.photos,
              kind: current.copyWith(
                status: ProofUploadStatus.uploaded,
                progress: 1,
                id: data.id,
              ),
            },
          ),
        );
      case Error(:final exception):
        emit(
          state.copyWith(
            isOffline: exception is NoInternetConnectionException,
            errorMessage: exception is ServerException
                ? exception.message
                : exception.toString(),
            photos: {
              ...state.photos,
              kind: current.copyWith(status: ProofUploadStatus.failed),
            },
          ),
        );
    }
  }

  /// Sends every failed photo again (connection back, or before the
  /// handover).
  Future<void> retryFailedUploads() async {
    final failed = [
      for (final photo in state.photos.values)
        if (photo.status == ProofUploadStatus.failed) photo.kind,
    ];
    await Future.wait([for (final kind in failed) uploadPhoto(kind)]);
  }

  /// "اسحب لتأكيد التسليم": makes sure every photo is uploaded, then
  /// closes the order and looks up the next one.
  Future<void> submit() async {
    final order = state.order;
    if (order == null || state.isSubmitting) return;
    emit(state.copyWith(submitStatus: AppStatus.loading, isOffline: false));
    await retryFailedUploads();
    if (isClosed) return;
    final kinds = state.requiredKinds;
    final missing = kinds.any(
      (kind) => state.photos[kind]?.status != ProofUploadStatus.uploaded,
    );
    if (missing) {
      emit(
        state.copyWith(
          submitStatus: AppStatus.failure,
          isOffline: !await _networkInfo.isConnected,
        ),
      );
      return;
    }
    final result = await _deliveryRepository.deliver(
      HandoverRequestModel(
        orderId: order.id,
        collectionMethod: state.needsCollection ? state.method : null,
        collectedAmount: state.collectedAmount,
        note: state.isBankTransfer ? '' : state.note,
        photoIds: {for (final kind in kinds) kind: state.photos[kind]!.id},
      ),
    );
    if (isClosed) return;
    switch (result) {
      case Success(:final data):
        emit(
          state.copyWith(
            submitStatus: AppStatus.success,
            step: HandoverStep.done,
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

  @override
  Future<void> close() async {
    await _reconnected?.cancel();
    await super.close();
  }
}
