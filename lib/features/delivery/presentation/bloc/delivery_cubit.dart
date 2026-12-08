import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:limitless_code_template/core/cubit/base_state.dart';
import 'package:limitless_code_template/core/error/exceptions.dart';
import 'package:limitless_code_template/core/formatters/address_formatter.dart';
import 'package:limitless_code_template/core/formatters/phone_formatter.dart';
import 'package:limitless_code_template/core/networking/result.dart';
import 'package:limitless_code_template/core/services/call_service.dart';
import 'package:limitless_code_template/core/services/directions_service.dart';
import 'package:limitless_code_template/core/services/location_service.dart';
import 'package:limitless_code_template/core/services/whatsapp_service.dart';
import 'package:limitless_code_template/features/delivery/data/repositories/delivery_repository.dart';
import 'package:limitless_code_template/features/delivery/presentation/bloc/delivery_state.dart';
import 'package:limitless_code_template/features/orders/data/models/order_model.dart';
import 'package:limitless_code_template/features/orders/data/repositories/orders_repository.dart';

/// Flow 04: مع الكابتن → في الطريق → تم الوصول → تم التسليم / تعذّر.
/// No location check: the courier sends each step himself.
@injectable
class DeliveryCubit extends Cubit<DeliveryState> {
  DeliveryCubit(
    this._deliveryRepository,
    this._ordersRepository,
    this._locationService,
    this._callService,
    this._whatsAppService,
    this._directionsService,
  ) : super(const DeliveryState());

  final DeliveryRepository _deliveryRepository;
  final OrdersRepository _ordersRepository;
  final LocationService _locationService;
  final CallService _callService;
  final WhatsAppService _whatsAppService;
  final DirectionsService _directionsService;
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

  /// Sends one delivery step. Ignored while another one runs.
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
    final result = await _deliveryRepository.updateStatus(
      orderId: order.id,
      status: status,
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
