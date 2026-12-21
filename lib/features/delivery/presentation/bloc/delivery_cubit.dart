import 'dart:async';

import 'package:diva_driver/core/cubit/base_state.dart';
import 'package:diva_driver/core/error/exceptions.dart';
import 'package:diva_driver/core/formatters/address_formatter.dart';
import 'package:diva_driver/core/formatters/phone_formatter.dart';
import 'package:diva_driver/core/networking/result.dart';
import 'package:diva_driver/core/services/call_service.dart';
import 'package:diva_driver/core/services/directions_service.dart';
import 'package:diva_driver/core/services/image_picker_service.dart';
import 'package:diva_driver/core/services/location_service.dart';
import 'package:diva_driver/core/services/permission_service.dart';
import 'package:diva_driver/core/services/whatsapp_service.dart';
import 'package:diva_driver/features/delivery/data/models/failure_reason_model.dart';
import 'package:diva_driver/features/delivery/data/repositories/delivery_repository.dart';
import 'package:diva_driver/features/delivery/presentation/bloc/delivery_state.dart';
import 'package:diva_driver/features/delivery/presentation/bloc/handover_cubit.dart';
import 'package:diva_driver/features/orders/data/models/order_model.dart';
import 'package:diva_driver/features/orders/data/repositories/orders_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

/// Flow 04: مع الكابتن → في الطريق → تم الوصول → تم التسليم / تعذّر.
/// No location check: the courier sends each step, with his position when
/// it's known.
@injectable
class DeliveryCubit extends Cubit<DeliveryState> {
  DeliveryCubit(
    this._deliveryRepository,
    this._ordersRepository,
    this._locationService,
    this._callService,
    this._whatsAppService,
    this._directionsService,
    this._permissionService,
    this._imagePickerService,
  ) : super(const DeliveryState());

  final DeliveryRepository _deliveryRepository;
  final OrdersRepository _ordersRepository;
  final LocationService _locationService;
  final CallService _callService;
  final WhatsAppService _whatsAppService;
  final DirectionsService _directionsService;
  final PermissionService _permissionService;
  final ImagePickerService _imagePickerService;
  StreamSubscription<MapPoint>? _position;

  /// Shows [order] (the tapped list item) right away, loads the full
  /// details and starts following the courier's position.
  Future<void> start(String id, OrderModel? order) async {
    if (order != null) emit(state.copyWith(order: order));
    _position = _locationService.watchPosition().listen((point) {
      final current = state.order;
      emit(
        state.copyWith(
          courier: point,
          distanceMeters: current != null && current.hasLocation
              ? _locationService.distanceInMeters(
                  fromLatitude: point.latitude,
                  fromLongitude: point.longitude,
                  toLatitude: current.latitude,
                  toLongitude: current.longitude,
                )
              : null,
        ),
      );
    });
    await getDetails(id);
  }

  Future<void> getDetails(String id) async {
    emit(state.copyWith(status: AppStatus.loading, isOffline: false));
    final result = await _ordersRepository.getOrderDetails(id);
    switch (result) {
      case Success(:final data):
        emit(state.copyWith(status: AppStatus.success, order: data.order));
      case Error(:final exception):
        // With the list item already shown, the screen keeps it.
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

  /// The "تعذّر التسليم" reasons. Loaded once; skipped while loading or
  /// after a success.
  Future<void> loadReasons() async {
    if (state.reasonsStatus == AppStatus.loading ||
        state.reasonsStatus == AppStatus.success) {
      return;
    }
    emit(state.copyWith(reasonsStatus: AppStatus.loading));
    final result = await _deliveryRepository.getReasons();
    switch (result) {
      case Success(:final data):
        emit(state.copyWith(reasonsStatus: AppStatus.success, reasons: data));
      case Error():
        emit(state.copyWith(reasonsStatus: AppStatus.failure));
    }
  }

  /// Sends "ابدأ الملاحة" ([OrderStatus.onTheWay]) or "تم الوصول"
  /// ([OrderStatus.arrived]) with the courier's position. Ignored while
  /// another step runs.
  Future<void> updateStatus(OrderStatus status) async {
    final order = state.order;
    if (order == null || state.isUpdating) return;
    emit(
      state.copyWith(
        updateStatus: AppStatus.loading,
        pendingStatus: status,
        isOffline: false,
      ),
    );
    final position = state.courier ?? await _locationService.currentPosition();
    final result = status == OrderStatus.onTheWay
        ? await _deliveryRepository.goToCustomer(
            orderId: order.id,
            latitude: position?.latitude,
            longitude: position?.longitude,
          )
        : await _deliveryRepository.arrived(
            orderId: order.id,
            latitude: position?.latitude,
            longitude: position?.longitude,
          );
    switch (result) {
      case Success(:final data):
        emit(
          state.copyWith(
            updateStatus: AppStatus.success,
            order: order.copyWith(status: data.status),
            arrivedAt: data.status == OrderStatus.arrived
                ? DateTime.now()
                : null,
          ),
        );
      case Error(:final exception):
        emit(
          state.copyWith(
            updateStatus: AppStatus.failure,
            isOffline: exception is NoInternetConnectionException,
            errorMessage: exception is ServerException
                ? exception.message
                : exception.toString(),
          ),
        );
    }
  }

  /// "تعذّر التسليم" photo for [slot]: opens the rear camera (camera only,
  /// proof must be taken on the spot). Taking it again replaces it.
  Future<HandoverCapture> captureFailurePhoto(int slot) async {
    if (!await _permissionService.requestCamera()) {
      return HandoverCapture.cameraDenied;
    }
    final path = await _imagePickerService.pick(
      ImagePickSource.camera,
      rearCamera: true,
    );
    if (path == null || isClosed) return HandoverCapture.cancelled;
    emit(state.copyWith(failurePhotos: {...state.failurePhotos, slot: path}));
    return HandoverCapture.captured;
  }

  /// The app's page in the system settings (camera turned off).
  Future<bool> openSettings() => _permissionService.openSettings();

  /// "تعذّر التسليم" with the picked [reason] (no answer or refused) and
  /// the photos taken. Ignored while another step runs.
  Future<void> reportFailure(FailureReasonModel reason) async {
    final order = state.order;
    if (order == null || state.isUpdating) return;
    emit(
      state.copyWith(
        updateStatus: AppStatus.loading,
        pendingStatus: reason.isRefusal
            ? OrderStatus.rejected
            : OrderStatus.noAnswer,
        isOffline: false,
      ),
    );
    final position = state.courier ?? await _locationService.currentPosition();
    final result = await _deliveryRepository.reportFailure(
      orderId: order.id,
      reason: reason,
      photoPaths: [
        for (final slot in state.failurePhotos.keys.toList()..sort())
          state.failurePhotos[slot]!,
      ],
      latitude: position?.latitude,
      longitude: position?.longitude,
    );
    switch (result) {
      case Success(:final data):
        emit(
          state.copyWith(
            updateStatus: AppStatus.success,
            order: order.copyWith(status: data.status),
          ),
        );
      case Error(:final exception):
        emit(
          state.copyWith(
            updateStatus: AppStatus.failure,
            isOffline: exception is NoInternetConnectionException,
            errorMessage: exception is ServerException
                ? exception.message
                : exception.toString(),
          ),
        );
    }
  }

  /// Returns false when no app could place the call.
  Future<bool> callCustomer(OrderModel order) =>
      _callService.call(PhoneFormatter.saudiDisplay(order.phone));

  /// WhatsApp chat. Returns false when it couldn't be opened.
  Future<bool> messageCustomer(OrderModel order) =>
      _whatsAppService.chat(order.phone);

  /// The maps app; without coordinates from the server, searches the
  /// address. False when nothing could open it.
  Future<bool> navigateTo(OrderModel order) => order.hasLocation
      ? _directionsService.openDirections(
          latitude: order.latitude,
          longitude: order.longitude,
        )
      : _directionsService.searchPlace(AddressFormatter.compact(order.address));

  @override
  Future<void> close() async {
    await _position?.cancel();
    await super.close();
  }
}
