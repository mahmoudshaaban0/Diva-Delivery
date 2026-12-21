import 'package:diva_driver/core/cubit/base_state.dart';
import 'package:diva_driver/features/delivery/data/models/failure_reason_model.dart';
import 'package:diva_driver/features/orders/data/models/order_model.dart';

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
    this.reasons = const [],
    this.reasonsStatus = AppStatus.initial,
    this.failurePhotos = const {},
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

  /// "تعذّر التسليم" reasons from the server, loaded when the sheet opens.
  final List<FailureReasonModel> reasons;
  final AppStatus reasonsStatus;

  /// "تعذّر التسليم" photo files by slot (0 = the door or place, required;
  /// 1 = extra, optional).
  final Map<int, String> failurePhotos;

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
    List<FailureReasonModel>? reasons,
    AppStatus? reasonsStatus,
    Map<int, String>? failurePhotos,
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
      reasons: reasons ?? this.reasons,
      reasonsStatus: reasonsStatus ?? this.reasonsStatus,
      failurePhotos: failurePhotos ?? this.failurePhotos,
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
    reasons,
    reasonsStatus,
    failurePhotos,
  ];
}
