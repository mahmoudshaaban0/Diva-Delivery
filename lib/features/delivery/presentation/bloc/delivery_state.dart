import 'package:limitless_code_template/core/cubit/base_state.dart';
import 'package:limitless_code_template/features/orders/data/models/order_model.dart';

/// A point on the map.
typedef MapPoint = ({double latitude, double longitude});

/// Flow 04 "تنفيذ الطلب". [status] is loading the order details;
/// [updateStatus] is the last status change ([pendingStatus] while it
/// runs).
class DeliveryState extends BaseState<DeliveryState> {
  const DeliveryState({
    super.status,
    super.errorMessage,
    this.order,
    this.updateStatus = AppStatus.initial,
    this.pendingStatus,
    this.courier,
    this.distanceMeters,
    this.arrivedAt,
    this.isOffline = false,
  });

  /// The tapped order first, then the full details. Null until either is
  /// there.
  final OrderModel? order;
  final AppStatus updateStatus;

  /// The status being sent (spinner on its button).
  final OrderStatus? pendingStatus;

  /// The courier's live position; null until located (or when location
  /// is off).
  final MapPoint? courier;

  /// Straight line from [courier] to the customer, when both are known.
  final double? distanceMeters;

  /// When the courier confirmed arrival in this session.
  final DateTime? arrivedAt;

  /// The last failure was a missing connection.
  final bool isOffline;

  bool get isUpdating => updateStatus == AppStatus.loading;

  @override
  DeliveryState copyWith({
    AppStatus? status,
    String? errorMessage,
    OrderModel? order,
    AppStatus? updateStatus,
    OrderStatus? pendingStatus,
    MapPoint? courier,
    double? distanceMeters,
    DateTime? arrivedAt,
    bool? isOffline,
  }) {
    return DeliveryState(
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
      order: order ?? this.order,
      updateStatus: updateStatus ?? this.updateStatus,
      pendingStatus: pendingStatus ?? this.pendingStatus,
      courier: courier ?? this.courier,
      distanceMeters: distanceMeters ?? this.distanceMeters,
      arrivedAt: arrivedAt ?? this.arrivedAt,
      isOffline: isOffline ?? this.isOffline,
    );
  }

  @override
  List<Object?> get props => [
    ...super.props,
    order,
    updateStatus,
    pendingStatus,
    courier,
    distanceMeters,
    arrivedAt,
    isOffline,
  ];
}
